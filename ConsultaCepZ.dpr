program ConsultaCepZ;

{$STRONGLINKTYPES ON}

uses
  Vcl.Forms,
  FireDAC.Phys.FB,
  FireDAC.Phys.FBDef,
  FireDAC.Stan.Async,
  FireDAC.UI.Intf,
  FireDAC.VCLUI.Wait,
  App.Registration in 'Source\Bootstrap\App.Registration.pas',
  ConsultaCEP.DTO in 'Source\Domain\ConsultaCEP.DTO.pas',
  ConsultaCEP.Interfaces in 'Source\Domain\ConsultaCEP.Interfaces.pas',
  ConsultaCEP.Service in 'Source\Service\ConsultaCEP.Service.pas',
  ConsultaCEP.Gateway.ViaCEP in 'Source\Integration\ConsultaCEP.Gateway.ViaCEP.pas',
  ConsultaCEP.Gateway.BrasilAPI in 'Source\Integration\ConsultaCEP.Gateway.BrasilAPI.pas',
  ConsultaCEP.Repository.FireDAC in 'Source\Persistence\ConsultaCEP.Repository.FireDAC.pas',
  ConsultaCEP.View.Main in 'Source\UI\ConsultaCEP.View.Main.pas';

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormMain, FormMain);
  FormMain.Service := CriarConsultaCEPService;
  Application.Run;
end.
