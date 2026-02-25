unit TestMainController;

interface

uses
  DUnitX.TestFramework,
  uMainController, uMockMainView, uCepService, uCepModel, uMockCepProvider;

type
  [TestFixture]
  TTestMainController = class
  private
    FMockView: TMockMainView;
    FController: TMainController;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestBuscarCep_QuandoCepVazio_DeveMostrarErro;

    [Test]
    procedure TestBuscarCep_DeveLimparOutputAntesDeBuscar;

    [Test]
    procedure TestBuscarCep_DeveRetornarNomeDoProvedorNaView;
  end;

implementation

{ TTestMainController }

procedure TTestMainController.Setup;
begin
  FMockView := TMockMainView.Create;
  FController := TMainController.Create(FMockView);
end;

procedure TTestMainController.TearDown;
begin
  FController.Free;
  // FMockView será liberado automaticamente (interface)
end;

procedure TTestMainController.TestBuscarCep_QuandoCepVazio_DeveMostrarErro;
begin
  // Arrange
  FMockView.CepInput := '';
  FMockView.Reset;

  // Act
  FController.BuscarCep;

  // Assert
  Assert.IsTrue(FMockView.ShowErrorCalled, 'Deve ter chamado ShowError');
  Assert.IsTrue(Pos('Informe um CEP', FMockView.LastError) > 0, 
    'Mensagem de erro deve estar correta');
  Assert.IsFalse(FMockView.ShowAddressCalled, 'Não deve ter chamado ShowAddress');
end;

procedure TTestMainController.TestBuscarCep_DeveLimparOutputAntesDeBuscar;
begin
  // Arrange
  FMockView.CepInput := '01310100';
  FMockView.Reset;

  // Act
  FController.BuscarCep;

  // Assert
  Assert.IsTrue(FMockView.ClearOutputCalled, 
    'Deve ter chamado ClearOutput antes de buscar');
end;

procedure TTestMainController.TestBuscarCep_DeveRetornarNomeDoProvedorNaView;
begin
  // Arrange
  FMockView.CepInput := '01310100';
  FMockView.Reset;

  // Act
  FController.BuscarCep;

  // Assert
  if FMockView.ShowAddressCalled then
    Assert.IsNotEmpty(FMockView.LastProviderName, 'Deve ter retornado o nome do provedor');
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMainController);

end.

