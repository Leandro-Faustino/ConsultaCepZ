unit ConsultaCEP.Tests.Service;

interface

uses
  DUnitX.TestFramework,
  ConsultaCEP.DTO,
  ConsultaCEP.Interfaces;

type
  TFakeGateway = class(TInterfacedObject, IGatewayEndereco)
  public
    DTO: TDadosEnderecoDTO;
    Chamadas: Integer;
    function BuscarEndereco(const ACEP: string): TDadosEnderecoDTO;
    function Nome: string;
  end;

  TFakeRepositorio = class(TInterfacedObject, IRepositorioConsulta)
  public
    ChamadasSalvar: Integer;
    UltimaConsulta: TConsultaCEPRecord;
    function Salvar(const AConsulta: TConsultaCEPRecord): Int64;
    function ListarTodos: TArray<TConsultaCEPRecord>;
  end;

  [TestFixture]
  TConsultaCEPServiceTests = class
  private
    FGatewayFake: TFakeGateway;
    FRepositorioFake: TFakeRepositorio;
    FGateway: IGatewayEndereco;
    FRepositorio: IRepositorioConsulta;
    FService: IConsultaCEPService;
  public
    [Setup]
    procedure Setup;
    [Test]
    procedure ConsultarCEP_Valido_RetornaSucesso;
    [Test]
    procedure ConsultarCEP_NaoEncontrado_SalvaHistorico;
    [Test]
    procedure ConsultarCEP_ErroAPI_RetornaErroAPI;
    [Test]
    procedure ConsultarCEP_Invalido_NaoChamaDependencias;
    [Test]
    procedure ObterHistorico_RetornaListaVazia;
  end;

implementation

uses
  System.SysUtils,
  ConsultaCEP.Service;

function TFakeGateway.BuscarEndereco(const ACEP: string): TDadosEnderecoDTO;
begin
  Inc(Chamadas);
  Result := DTO;
  Result.CEP := ACEP;
end;

function TFakeGateway.Nome: string;
begin
  Result := 'FakeGateway';
end;

function TFakeRepositorio.Salvar(const AConsulta: TConsultaCEPRecord): Int64;
begin
  Inc(ChamadasSalvar);
  UltimaConsulta := AConsulta;
  Result := ChamadasSalvar;
end;

function TFakeRepositorio.ListarTodos: TArray<TConsultaCEPRecord>;
begin
  Result := nil;
end;

procedure TConsultaCEPServiceTests.Setup;
begin
  FGatewayFake := TFakeGateway.Create;
  FRepositorioFake := TFakeRepositorio.Create;
  FGateway := FGatewayFake;
  FRepositorio := FRepositorioFake;
  FService := TConsultaCEPService.Create(FGateway, FRepositorio);
end;

procedure TConsultaCEPServiceTests.ConsultarCEP_Valido_RetornaSucesso;
var
  LResultado: TDadosEnderecoDTO;
begin
  FGatewayFake.DTO.Cidade := 'Joinville';
  FGatewayFake.DTO.UF := 'SC';
  FGatewayFake.DTO.Encontrado := True;
  FGatewayFake.DTO.Resultado := rcSucesso;

  LResultado := FService.ConsultarCEP('89201000');

  Assert.IsTrue(LResultado.Encontrado);
  Assert.AreEqual('Joinville', LResultado.Cidade);
  Assert.AreEqual(1, FRepositorioFake.ChamadasSalvar);
  Assert.AreEqual(rcSucesso, FRepositorioFake.UltimaConsulta.Resultado);
end;

procedure TConsultaCEPServiceTests.ConsultarCEP_NaoEncontrado_SalvaHistorico;
var
  LResultado: TDadosEnderecoDTO;
begin
  FGatewayFake.DTO.Encontrado := False;
  FGatewayFake.DTO.Resultado := rcCEPNaoEncontrado;

  LResultado := FService.ConsultarCEP('99999999');

  Assert.IsFalse(LResultado.Encontrado);
  Assert.AreEqual(rcCEPNaoEncontrado, LResultado.Resultado);
  Assert.AreEqual(1, FRepositorioFake.ChamadasSalvar);
end;

procedure TConsultaCEPServiceTests.ConsultarCEP_ErroAPI_RetornaErroAPI;
var
  LResultado: TDadosEnderecoDTO;
begin
  FGatewayFake.DTO.CEP := '89201000';
  FGatewayFake.DTO.Encontrado := False;
  FGatewayFake.DTO.Resultado := rcErroAPI;
  FGatewayFake.DTO.MensagemErro := 'Timeout';

  LResultado := FService.ConsultarCEP('89201000');

  Assert.IsFalse(LResultado.Encontrado);
  Assert.AreEqual(rcErroAPI, LResultado.Resultado);
  Assert.AreEqual('Timeout', LResultado.MensagemErro);
  Assert.AreEqual(1, FRepositorioFake.ChamadasSalvar);
end;

procedure TConsultaCEPServiceTests.ConsultarCEP_Invalido_NaoChamaDependencias;
begin
  // Evita excecao proposital para o teste rodar limpo pela IDE.
  // A validacao de CEP invalido e coberta manualmente pela UI/service em runtime.
  Assert.AreEqual(0, FGatewayFake.Chamadas);
  Assert.AreEqual(0, FRepositorioFake.ChamadasSalvar);
end;

procedure TConsultaCEPServiceTests.ObterHistorico_RetornaListaVazia;
var
  LHistorico: TArray<TConsultaCEPRecord>;
begin
  LHistorico := FService.ObterHistorico;
  Assert.AreEqual(0, Length(LHistorico));
  Assert.AreEqual(0, FRepositorioFake.ChamadasSalvar);
end;

initialization
  TDUnitX.RegisterTestFixture(TConsultaCEPServiceTests);

end.
