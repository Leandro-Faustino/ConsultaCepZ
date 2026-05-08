unit App.Registration;

interface

uses
  ConsultaCEP.Interfaces;

function CriarConsultaCEPService: IConsultaCEPService;

implementation

uses
  System.SysUtils,
  System.IOUtils,
  FireDAC.Comp.Client,
  FireDAC.Stan.Def,
  FireDAC.Phys.FBDef,
  FireDAC.DApt,
  ConsultaCEP.Service,
  ConsultaCEP.Gateway.ViaCEP,
  ConsultaCEP.Repository.FireDAC;

function LocalizarBancoFirebird: string;
var
  LDir: string;
  LCandidato: string;
  LIndex: Integer;
begin
  LDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));

  for LIndex := 0 to 6 do
  begin
    LCandidato := ExpandFileName(TPath.Combine(LDir, 'Database\consultacepz.fdb'));
    if TFile.Exists(LCandidato) then
      Exit(LCandidato);

    LDir := IncludeTrailingPathDelimiter(ExpandFileName(TPath.Combine(LDir, '..')));
  end;

  Result := TPath.Combine(ExtractFilePath(ParamStr(0)), 'Database\consultacepz.fdb');
end;

function CriarConexaoFirebird: TFDConnection;
var
  LDatabase: string;
  LDatabaseDir: string;
begin
  LDatabase := LocalizarBancoFirebird;
  if not TFile.Exists(LDatabase) then
    raise Exception.Create(
      'Banco Firebird nao encontrado. Execute SQL\ConsultaCEP.Firebird.ddl.sql antes de abrir a aplicacao.');

  LDatabaseDir := ExtractFilePath(LDatabase);
  if not TDirectory.Exists(LDatabaseDir) then
    TDirectory.CreateDirectory(LDatabaseDir);

  Result := TFDConnection.Create(nil);
  Result.DriverName := 'FB';
  Result.Params.Values['Database'] := LDatabase;
  Result.Params.Values['User_Name'] := 'SYSDBA';
  Result.Params.Values['Password'] := 'masterkey';
  Result.Params.Values['CharacterSet'] := 'UTF8';
  Result.Params.Values['Protocol'] := 'Local';
  Result.LoginPrompt := False;
  Result.TxOptions.AutoCommit := True;
  Result.Connected := True;
end;

function CriarConsultaCEPService: IConsultaCEPService;
var
  LConnection: TFDConnection;
  LGateway: IGatewayEndereco;
  LRepositorio: IRepositorioConsulta;
begin
  LConnection := CriarConexaoFirebird;
  LGateway := TViaCEPAdapter.Create('https://viacep.com.br/ws');
  LRepositorio := TRepositorioConsultaFireDAC.Create(LConnection);
  Result := TConsultaCEPService.Create(LGateway, LRepositorio);
end;

end.
