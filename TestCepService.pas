unit TestCepService;

interface

uses
  DUnitX.TestFramework,
  uCepService, uCepModel, uMockCepProvider;

type
  [TestFixture]
  TTestCepService = class
  private
    FCepService: TCepService;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestGetAddress_QuandoPrimeiroProvedorFunciona_DeveRetornarSucesso;

    [Test]
    procedure TestGetAddress_QuandoPrimeiroProvedorFalha_DeveTentarSegundo;

    [Test]
    procedure TestGetAddress_QuandoTodosFalham_DeveRetornarFalso;

    [Test]
    procedure TestGetAddress_DeveRetornarNomeDoProvedorQueFuncionou;

    [Test]
    procedure TestGetAddress_QuandoPrimeiroFalhaESegundoFunciona_DeveRetornarSegundoProvedor;
  end;

implementation

{ TTestCepService }

procedure TTestCepService.Setup;
begin
  FCepService := TCepService.Create;
end;

procedure TTestCepService.TearDown;
begin
  FCepService.Free;
end;

procedure TTestCepService.TestGetAddress_QuandoPrimeiroProvedorFunciona_DeveRetornarSucesso;
var
  MockProvider1, MockProvider2: TMockCepProvider;
  Address: TCepAddress;
  ProviderName: string;
  ExpectedAddress: TCepAddress;
begin
  // Arrange
  ExpectedAddress.Cep := '01310-100';
  ExpectedAddress.Logradouro := 'Avenida Paulista';
  ExpectedAddress.Bairro := 'Bela Vista';
  ExpectedAddress.Cidade := 'São Paulo';
  ExpectedAddress.UF := 'SP';

  MockProvider1 := TMockCepProvider.Create('Provider1', True);
  MockProvider1.ReturnAddress := ExpectedAddress;

  MockProvider2 := TMockCepProvider.Create('Provider2', True);

  FCepService.AddProvider(MockProvider1);
  FCepService.AddProvider(MockProvider2);

  // Act
  var Result := FCepService.GetAddress('01310100', Address, ProviderName);

  // Assert
  Assert.IsTrue(Result, 'Deve retornar True quando o primeiro provedor funciona');
  Assert.AreEqual('Provider1', ProviderName, 'Deve retornar o nome do primeiro provedor');
  Assert.AreEqual(ExpectedAddress.Cep, Address.Cep, 'CEP deve ser igual');
  Assert.AreEqual(ExpectedAddress.Logradouro, Address.Logradouro, 'Logradouro deve ser igual');
  Assert.AreEqual(ExpectedAddress.Cidade, Address.Cidade, 'Cidade deve ser igual');
  Assert.AreEqual('01310100', MockProvider1.LastCepRequested, 'Primeiro provedor deve ter sido chamado');
end;

procedure TTestCepService.TestGetAddress_QuandoPrimeiroProvedorFalha_DeveTentarSegundo;
var
  MockProvider1, MockProvider2: TMockCepProvider;
  Address: TCepAddress;
  ProviderName: string;
  ExpectedAddress: TCepAddress;
begin
  // Arrange
  ExpectedAddress.Cep := '01310-100';
  ExpectedAddress.Logradouro := 'Avenida Paulista';
  ExpectedAddress.Bairro := 'Bela Vista';
  ExpectedAddress.Cidade := 'São Paulo';
  ExpectedAddress.UF := 'SP';

  MockProvider1 := TMockCepProvider.Create('Provider1', False); // Falha
  MockProvider2 := TMockCepProvider.Create('Provider2', True);  // Sucesso
  MockProvider2.ReturnAddress := ExpectedAddress;

  FCepService.AddProvider(MockProvider1);
  FCepService.AddProvider(MockProvider2);

  // Act
  var Result := FCepService.GetAddress('01310100', Address, ProviderName);

  // Assert
  Assert.IsTrue(Result, 'Deve retornar True quando o segundo provedor funciona');
  Assert.AreEqual('Provider2', ProviderName, 'Deve retornar o nome do segundo provedor');
  Assert.AreEqual(ExpectedAddress.Cep, Address.Cep, 'CEP deve ser igual');
  Assert.AreEqual('01310100', MockProvider1.LastCepRequested, 'Primeiro provedor deve ter sido chamado');
  Assert.AreEqual('01310100', MockProvider2.LastCepRequested, 'Segundo provedor deve ter sido chamado');
end;

procedure TTestCepService.TestGetAddress_QuandoTodosFalham_DeveRetornarFalso;
var
  MockProvider1, MockProvider2, MockProvider3: TMockCepProvider;
  Address: TCepAddress;
  ProviderName: string;
begin
  // Arrange
  MockProvider1 := TMockCepProvider.Create('Provider1', False);
  MockProvider2 := TMockCepProvider.Create('Provider2', False);
  MockProvider3 := TMockCepProvider.Create('Provider3', False);

  FCepService.AddProvider(MockProvider1);
  FCepService.AddProvider(MockProvider2);
  FCepService.AddProvider(MockProvider3);

  // Act
  var Result := FCepService.GetAddress('01310100', Address, ProviderName);

  // Assert
  Assert.IsFalse(Result, 'Deve retornar False quando todos os provedores falham');
  Assert.AreEqual('', ProviderName, 'Nome do provedor deve estar vazio');
  Assert.AreEqual('01310100', MockProvider1.LastCepRequested, 'Todos os provedores devem ter sido chamados');
  Assert.AreEqual('01310100', MockProvider2.LastCepRequested, 'Todos os provedores devem ter sido chamados');
  Assert.AreEqual('01310100', MockProvider3.LastCepRequested, 'Todos os provedores devem ter sido chamados');
end;

procedure TTestCepService.TestGetAddress_DeveRetornarNomeDoProvedorQueFuncionou;
var
  MockProvider: TMockCepProvider;
  Address: TCepAddress;
  ProviderName: string;
begin
  // Arrange
  MockProvider := TMockCepProvider.Create('MeuProvedor', True);
  FCepService.AddProvider(MockProvider);

  // Act
  FCepService.GetAddress('01310100', Address, ProviderName);

  // Assert
  Assert.AreEqual('MeuProvedor', ProviderName, 'Deve retornar o nome correto do provedor');
end;

procedure TTestCepService.TestGetAddress_QuandoPrimeiroFalhaESegundoFunciona_DeveRetornarSegundoProvedor;
var
  MockProvider1, MockProvider2: TMockCepProvider;
  Address: TCepAddress;
  ProviderName: string;
  ExpectedAddress: TCepAddress;
begin
  // Arrange
  ExpectedAddress.Cep := '01310-100';
  ExpectedAddress.Logradouro := 'Avenida Paulista';
  ExpectedAddress.Bairro := 'Bela Vista';
  ExpectedAddress.Cidade := 'São Paulo';
  ExpectedAddress.UF := 'SP';

  MockProvider1 := TMockCepProvider.Create('Provider1', False);
  MockProvider2 := TMockCepProvider.Create('Provider2', True);
  MockProvider2.ReturnAddress := ExpectedAddress;

  FCepService.AddProvider(MockProvider1);
  FCepService.AddProvider(MockProvider2);

  // Act
  var Result := FCepService.GetAddress('01310100', Address, ProviderName);

  // Assert
  Assert.IsTrue(Result);
  Assert.AreEqual('Provider2', ProviderName);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestCepService);

end.

