unit ConsultaCEP.Gateway.ViaCEP;

interface

uses
  System.JSON,
  ConsultaCEP.DTO,
  ConsultaCEP.Interfaces;

type
  TViaCEPAdapter = class(TInterfacedObject, IGatewayEndereco)
  private
    FURLBase: string;
    class function JsonString(const AJson: TJSONObject; const AName: string): string; static;
  public
    constructor Create(const AURLBase: string = 'https://viacep.com.br/ws');
    function BuscarEndereco(const ACEP: string): TDadosEnderecoDTO;
    function Nome: string;
  end;

implementation

uses
  System.SysUtils,
  System.Net.HttpClient,
  System.Net.URLClient;

constructor TViaCEPAdapter.Create(const AURLBase: string);
begin
  inherited Create;
  FURLBase := AURLBase;
  while (FURLBase <> '') and (FURLBase[Length(FURLBase)] = '/') do
    Delete(FURLBase, Length(FURLBase), 1);
end;

class function TViaCEPAdapter.JsonString(const AJson: TJSONObject;
  const AName: string): string;
var
  LValue: TJSONValue;
begin
  Result := '';
  LValue := AJson.GetValue(AName);
  if Assigned(LValue) then
    Result := LValue.Value;
end;

function TViaCEPAdapter.BuscarEndereco(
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

    LResponse := LHttp.Get(FURLBase + '/' + ACEP + '/json/');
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
      if Assigned(LJsonObj.GetValue('erro')) then
      begin
        Result.Encontrado := False;
        Result.Resultado := rcCEPNaoEncontrado;
        Exit;
      end;

      Result.Logradouro := JsonString(LJsonObj, 'logradouro');
      Result.Bairro := JsonString(LJsonObj, 'bairro');
      Result.Cidade := JsonString(LJsonObj, 'localidade');
      Result.UF := JsonString(LJsonObj, 'uf');
      Result.Complemento := JsonString(LJsonObj, 'complemento');
      Result.Encontrado := True;
      Result.Resultado := rcSucesso;
    finally
      LJsonValue.Free;
    end;
  finally
    LHttp.Free;
  end;
end;

function TViaCEPAdapter.Nome: string;
begin
  Result := 'ViaCEP';
end;

end.
