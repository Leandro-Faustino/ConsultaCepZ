unit ConsultaCEP.Repository.FireDAC;

interface

uses
  ConsultaCEP.DTO,
  ConsultaCEP.Interfaces,
  FireDAC.Comp.Client;

type
  TRepositorioConsultaFireDAC = class(TInterfacedObject, IRepositorioConsulta)
  private
    FConnection: TFDConnection;
  public
    constructor Create(const AConnection: TFDConnection);
    destructor Destroy; override;
    function Salvar(const AConsulta: TConsultaCEPRecord): Int64;
    function ListarTodos: TArray<TConsultaCEPRecord>;
  end;

implementation

uses
  System.SysUtils,
  FireDAC.Stan.Param;

constructor TRepositorioConsultaFireDAC.Create(const AConnection: TFDConnection);
begin
  inherited Create;
  if AConnection = nil then
    raise EArgumentNilException.Create('AConnection nao pode ser nil');
  FConnection := AConnection;
end;

destructor TRepositorioConsultaFireDAC.Destroy;
begin
  FConnection.Free;
  inherited;
end;

function TRepositorioConsultaFireDAC.Salvar(
  const AConsulta: TConsultaCEPRecord): Int64;
var
  LQry: TFDQuery;
begin
  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := FConnection;
    LQry.SQL.Text :=
      'EXECUTE PROCEDURE SP_SALVAR_CONSULTA(' +
      ':CEP, :RESULTADO, :LOGRADOURO, :BAIRRO, :CIDADE, :UF, :COMPLEMENTO, :GATEWAY)';

    LQry.ParamByName('CEP').AsString := AConsulta.CEP;
    LQry.ParamByName('RESULTADO').AsString := AConsulta.Resultado.ToString;
    LQry.ParamByName('LOGRADOURO').AsString := AConsulta.Logradouro;
    LQry.ParamByName('BAIRRO').AsString := AConsulta.Bairro;
    LQry.ParamByName('CIDADE').AsString := AConsulta.Cidade;
    LQry.ParamByName('UF').AsString := AConsulta.UF;
    LQry.ParamByName('COMPLEMENTO').AsString := AConsulta.Complemento;
    LQry.ParamByName('GATEWAY').AsString := AConsulta.GatewayUsado;

    LQry.Open;
    Result := LQry.FieldByName('P_ID').AsLargeInt;
  finally
    LQry.Free;
  end;
end;

function TRepositorioConsultaFireDAC.ListarTodos: TArray<TConsultaCEPRecord>;
var
  LQry: TFDQuery;
  LLista: TArray<TConsultaCEPRecord>;
  LIndex: Integer;
begin
  LQry := TFDQuery.Create(nil);
  try
    LQry.Connection := FConnection;
    LQry.SQL.Text :=
      'SELECT ID, CEP, DATA_HORA, RESULTADO, LOGRADOURO, BAIRRO, CIDADE, UF, ' +
      'COMPLEMENTO, GATEWAY_USADO FROM CONSULTA_CEP ' +
      'ORDER BY DATA_HORA DESC';
    LQry.Open;
    LQry.FetchAll;

    SetLength(LLista, LQry.RecordCount);
    LIndex := 0;
    while not LQry.Eof do
    begin
      LLista[LIndex].ID := LQry.FieldByName('ID').AsLargeInt;
      LLista[LIndex].CEP := Trim(LQry.FieldByName('CEP').AsString);
      LLista[LIndex].DataHora := LQry.FieldByName('DATA_HORA').AsDateTime;
      LLista[LIndex].Resultado := TResultadoConsulta.FromString(
        LQry.FieldByName('RESULTADO').AsString);
      LLista[LIndex].Logradouro := LQry.FieldByName('LOGRADOURO').AsString;
      LLista[LIndex].Bairro := LQry.FieldByName('BAIRRO').AsString;
      LLista[LIndex].Cidade := LQry.FieldByName('CIDADE').AsString;
      LLista[LIndex].UF := Trim(LQry.FieldByName('UF').AsString);
      LLista[LIndex].Complemento := LQry.FieldByName('COMPLEMENTO').AsString;
      LLista[LIndex].GatewayUsado := LQry.FieldByName('GATEWAY_USADO').AsString;
      Inc(LIndex);
      LQry.Next;
    end;

    Result := LLista;
  finally
    LQry.Free;
  end;
end;

end.
