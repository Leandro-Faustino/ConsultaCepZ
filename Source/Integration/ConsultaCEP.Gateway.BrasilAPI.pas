unit ConsultaCEP.Gateway.BrasilAPI;

interface

uses
  System.JSON,
  ConsultaCEP.DTO,
  ConsultaCEP.Interfaces;

type
  TBrasilAPIAdapter = class(TInterfacedObject, IGatewayEndereco)
  private
    FURLBase: string;
    class function JsonString(const AJson: TJSONObject; const AName: string): string; static;
  public
    constructor Create(const AURLBase: string = 'https://brasilapi.com.br/api/cep/v1');
    function BuscarEndereco(const ACEP: string): TDadosEnderecoDTO;
    function Nome: string;
  end;

implementation

uses
  System.SysUtils,
  System.Net.HttpClient,
  System.Net.URLClient;

constructor TBrasilAPIAdapter.Create(const AURLBase: string);
begin
  inherited Create;
  FURLBase := AURLBase;
  while (FURLBase <> '') and (FURLBase[Length(FURLBase)] = '/') do
    Delete(FURLBase, Length(FURLBase), 1);
end;

class function TBrasilAPIAdapter.JsonString(const AJson: TJSONObject;
  const AName: string): string;
var
  LValue: TJSONValue;
begin
  Result := '';
  LValue := AJson.GetValue(AName);
  if Assigned(LValue) then
    Result := LValue.Value;
end;

function TBrasilAPIAdapter.BuscarEndereco(
  const ACEP: string): TDadosEnderecoDTO;
var
  LHttp: THTTPClient;
  LResponse: IHTTPResponse;
  LJsonValue: TJSONValue;
  LJsonObj: TJSONObject;
begin
  Result := Default(TDadosEnderecoDTO);
  Result.CEP := ACEP;

  LHttp := THTTPClient.Create;
  try
    LHttp.ConnectionTimeout := 5000;
    LHttp.ResponseTimeout := 5000;

    LResponse := LHttp.Get(FURLBase + '/' + ACEP);
    if LResponse.StatusCode = 404 then
    begin
      Result.Encontrado := False;
      Result.Resultado := rcCEPNaoEncontrado;
      Exit;
    end;

    if LResponse.StatusCode <> 200 then
    begin
      Result.Encontrado := False;
      Result.Resultado := rcErroAPI;
      Result.MensagemErro := Format('HTTP %d', [LResponse.StatusCode]);
      Exit;
    end;

    LJsonValue := TJSONObject.ParseJSONValue(LResponse.ContentAsString);
    try
      if not (LJsonValue is TJSONObject) then
        raise EConvertError.Create('Resposta JSON invalida');

      LJsonObj := TJSONObject(LJsonValue);
      Result.Logradouro := JsonString(LJsonObj, 'street');
      Result.Bairro := JsonString(LJsonObj, 'neighborhood');
      Result.Cidade := JsonString(LJsonObj, 'city');
      Result.UF := JsonString(LJsonObj, 'state');
      Result.Complemento := '';
      Result.Encontrado := True;
      Result.Resultado := rcSucesso;
    finally
      LJsonValue.Free;
    end;
  finally
    LHttp.Free;
  end;
end;

function TBrasilAPIAdapter.Nome: string;
begin
  Result := 'BrasilAPI';
end;

end.
