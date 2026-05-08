unit ConsultaCEP.DTO;

interface

uses
  System.SysUtils;

type
  TResultadoConsulta = (rcSucesso, rcCEPNaoEncontrado, rcErroAPI);

  TResultadoConsultaHelper = record helper for TResultadoConsulta
    function ToString: string;
    class function FromString(const AValue: string): TResultadoConsulta; static;
  end;

  TDadosEnderecoDTO = record
    CEP: string;
    Logradouro: string;
    Bairro: string;
    Cidade: string;
    UF: string;
    Complemento: string;
    Encontrado: Boolean;
    Resultado: TResultadoConsulta;
    MensagemErro: string;
  end;

  TConsultaCEPRecord = record
    ID: Int64;
    CEP: string;
    DataHora: TDateTime;
    Resultado: TResultadoConsulta;
    Logradouro: string;
    Bairro: string;
    Cidade: string;
    UF: string;
    Complemento: string;
    GatewayUsado: string;
    class function FromDTO(const ADTO: TDadosEnderecoDTO;
      const AGateway: string): TConsultaCEPRecord; static;
  end;

implementation

function TResultadoConsultaHelper.ToString: string;
begin
  case Self of
    rcSucesso:
      Result := 'SUCESSO';
    rcCEPNaoEncontrado:
      Result := 'CEP_NAO_ENCONTRADO';
    rcErroAPI:
      Result := 'ERRO_API';
  else
    Result := 'ERRO_API';
  end;
end;

class function TResultadoConsultaHelper.FromString(
  const AValue: string): TResultadoConsulta;
var
  LValue: string;
begin
  LValue := UpperCase(Trim(AValue));
  if LValue = 'SUCESSO' then
    Exit(rcSucesso);
  if LValue = 'CEP_NAO_ENCONTRADO' then
    Exit(rcCEPNaoEncontrado);
  if LValue = 'ERRO_API' then
    Exit(rcErroAPI);

  raise EArgumentException.CreateFmt(
    'Valor de resultado desconhecido: "%s"', [AValue]);
end;

class function TConsultaCEPRecord.FromDTO(const ADTO: TDadosEnderecoDTO;
  const AGateway: string): TConsultaCEPRecord;
begin
  Result := Default(TConsultaCEPRecord);
  Result.ID := 0;
  Result.CEP := ADTO.CEP;
  Result.DataHora := Now;
  Result.Resultado := ADTO.Resultado;
  Result.Logradouro := ADTO.Logradouro;
  Result.Bairro := ADTO.Bairro;
  Result.Cidade := ADTO.Cidade;
  Result.UF := ADTO.UF;
  Result.Complemento := ADTO.Complemento;
  Result.GatewayUsado := AGateway;
end;

end.
