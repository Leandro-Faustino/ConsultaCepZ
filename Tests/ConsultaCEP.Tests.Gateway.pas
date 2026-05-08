unit ConsultaCEP.Tests.Gateway;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TConsultaCEPGatewayTests = class
  public
    [Test]
    procedure Placeholder_Adapters_Compilam;
  end;

implementation

uses
  ConsultaCEP.Interfaces,
  ConsultaCEP.Gateway.ViaCEP,
  ConsultaCEP.Gateway.BrasilAPI;

procedure TConsultaCEPGatewayTests.Placeholder_Adapters_Compilam;
var
  LViaCEP: IGatewayEndereco;
  LBrasilAPI: IGatewayEndereco;
begin
  LViaCEP := TViaCEPAdapter.Create;
  LBrasilAPI := TBrasilAPIAdapter.Create;
  Assert.AreEqual('ViaCEP', LViaCEP.Nome);
  Assert.AreEqual('BrasilAPI', LBrasilAPI.Nome);
end;

initialization
  TDUnitX.RegisterTestFixture(TConsultaCEPGatewayTests);

end.
