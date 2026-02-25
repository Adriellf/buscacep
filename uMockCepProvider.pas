unit uMockCepProvider;

interface

uses
  uCepService, uCepModel;

type
  // Mock de provedor de CEP para testes
  TMockCepProvider = class(TInterfacedObject, ICepProvider)
  private
    FProviderName: string;
    FShouldSucceed: Boolean;
    FReturnAddress: TCepAddress;
    FLastCepRequested: string;
  public
    constructor Create(const AProviderName: string; AShouldSucceed: Boolean = True);
    
    // ICepProvider
    function TryGetAddress(const ACep: string; out AAddress: TCepAddress): Boolean;
    function Name: string;

    // Propriedades para configuração e verificação
    property ShouldSucceed: Boolean read FShouldSucceed write FShouldSucceed;
    property ReturnAddress: TCepAddress read FReturnAddress write FReturnAddress;
    property LastCepRequested: string read FLastCepRequested;
  end;

implementation

{ TMockCepProvider }

constructor TMockCepProvider.Create(const AProviderName: string; AShouldSucceed: Boolean);
begin
  inherited Create;
  FProviderName := AProviderName;
  FShouldSucceed := AShouldSucceed;
  FillChar(FReturnAddress, SizeOf(FReturnAddress), 0);
end;

function TMockCepProvider.Name: string;
begin
  Result := FProviderName;
end;

function TMockCepProvider.TryGetAddress(const ACep: string; out AAddress: TCepAddress): Boolean;
begin
  FLastCepRequested := ACep;
  
  if FShouldSucceed then
  begin
    AAddress := FReturnAddress;
    Result := True;
  end
  else
  begin
    FillChar(AAddress, SizeOf(AAddress), 0);
    Result := False;
  end;
end;

end.

