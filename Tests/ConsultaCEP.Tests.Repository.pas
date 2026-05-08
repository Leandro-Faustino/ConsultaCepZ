unit ConsultaCEP.Tests.Repository;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TConsultaCEPRepositoryTests = class
  public
    [Test]
    procedure Placeholder_Repository_Compila;
  end;

implementation

uses
  ConsultaCEP.Repository.FireDAC;

procedure TConsultaCEPRepositoryTests.Placeholder_Repository_Compila;
begin
  Assert.IsTrue(True, 'Teste de integracao do repositorio depende do Firebird local e do DDL.');
end;

initialization
  TDUnitX.RegisterTestFixture(TConsultaCEPRepositoryTests);

end.
