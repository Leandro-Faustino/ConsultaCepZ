program ConsultaCEP.Tests;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  DUnitX.Loggers.Console,
  DUnitX.TestFramework,
  DUnitX.TestRunner,
  ConsultaCEP.DTO in '..\Source\Domain\ConsultaCEP.DTO.pas',
  ConsultaCEP.Interfaces in '..\Source\Domain\ConsultaCEP.Interfaces.pas',
  ConsultaCEP.Service in '..\Source\Service\ConsultaCEP.Service.pas',
  ConsultaCEP.Gateway.ViaCEP in '..\Source\Integration\ConsultaCEP.Gateway.ViaCEP.pas',
  ConsultaCEP.Gateway.BrasilAPI in '..\Source\Integration\ConsultaCEP.Gateway.BrasilAPI.pas',
  ConsultaCEP.Repository.FireDAC in '..\Source\Persistence\ConsultaCEP.Repository.FireDAC.pas',
  ConsultaCEP.Tests.Service in 'ConsultaCEP.Tests.Service.pas',
  ConsultaCEP.Tests.Gateway in 'ConsultaCEP.Tests.Gateway.pas',
  ConsultaCEP.Tests.Repository in 'ConsultaCEP.Tests.Repository.pas';

var
  LRunner: ITestRunner;
  LResults: IRunResults;
begin
  TDUnitX.CheckCommandLine;
  LRunner := TDUnitX.CreateRunner;
  LRunner.UseRTTI := True;
  LRunner.AddLogger(TDUnitXConsoleLogger.Create(True));
  LResults := LRunner.Execute;
  if not LResults.AllPassed then
    System.ExitCode := 1;

  Writeln;
  Writeln('Pressione ENTER para fechar...');
  Readln;
end.
