unit ConsultaCEP.Service;

interface

uses
  ConsultaCEP.DTO,
  ConsultaCEP.Interfaces;

type
  TConsultaCEPService = class(TInterfacedObject, IConsultaCEPService)
  private
    FGateway: IGatewayEndereco;
    FRepositorio: IRepositorioConsulta;
    class function ValidarFormato(const ACEP: string): Boolean; static;
  public
    constructor Create(const AGateway: IGatewayEndereco;
      const ARepositorio: IRepositorioConsulta);
    function ConsultarCEP(const ACEP: string): TDadosEnderecoDTO;
    function ObterHistorico: TArray<TConsultaCEPRecord>;
  end;

implementation

uses
  System.SysUtils,
  System.RegularExpressions;

constructor TConsultaCEPService.Create(const AGateway: IGatewayEndereco;
  const ARepositorio: IRepositorioConsulta);
begin
  inherited Create;
  if not Assigned(AGateway) then
    raise EArgumentNilException.Create('AGateway nao pode ser nil');
  if not Assigned(ARepositorio) then
    raise EArgumentNilException.Create('ARepositorio nao pode ser nil');

  FGateway := AGateway;
  FRepositorio := ARepositorio;
end;

class function TConsultaCEPService.ValidarFormato(const ACEP: string): Boolean;
begin
  Result := TRegEx.IsMatch(ACEP, '^\d{8}$');
end;

function TConsultaCEPService.ConsultarCEP(
  const ACEP: string): TDadosEnderecoDTO;
var
  LCEP: string;
  LConsulta: TConsultaCEPRecord;
begin
  LCEP := Trim(ACEP);
  if not ValidarFormato(LCEP) then
    raise EArgumentException.Create('CEP invalido: informe 8 digitos numericos');

  try
    Result := FGateway.BuscarEndereco(LCEP);
  except
    on E: Exception do
    begin
      Result := Default(TDadosEnderecoDTO);
      Result.CEP := LCEP;
      Result.Encontrado := False;
      Result.Resultado := rcErroAPI;
      Result.MensagemErro := E.Message;
    end;
  end;

  LConsulta := TConsultaCEPRecord.FromDTO(Result, FGateway.Nome);
  FRepositorio.Salvar(LConsulta);
end;

function TConsultaCEPService.ObterHistorico: TArray<TConsultaCEPRecord>;
begin
  Result := FRepositorio.ListarTodos;
end;

end.
