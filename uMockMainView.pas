unit uMockMainView;

interface

uses
  uMainViewIntf, uCepModel;

type
  // Mock da View para testes unitários
  TMockMainView = class(TInterfacedObject, IMainView)
  private
    FCepInput: string;
    FLastAddress: TCepAddress;
    FLastProviderName: string;
    FLastError: string;
    FClearOutputCalled: Boolean;
    FShowAddressCalled: Boolean;
    FShowErrorCalled: Boolean;
  public
    // IMainView
    function GetCepInput: string;
    procedure ShowAddress(const AAddress: TCepAddress; const AProviderName: string);
    procedure ShowError(const AMessage: string);
    procedure ClearOutput;

    // Propriedades para verificação nos testes
    property CepInput: string read FCepInput write FCepInput;
    property LastAddress: TCepAddress read FLastAddress;
    property LastProviderName: string read FLastProviderName;
    property LastError: string read FLastError;
    property ClearOutputCalled: Boolean read FClearOutputCalled;
    property ShowAddressCalled: Boolean read FShowAddressCalled;
    property ShowErrorCalled: Boolean read FShowErrorCalled;

    // Helper para resetar o mock
    procedure Reset;
  end;

implementation

{ TMockMainView }

function TMockMainView.GetCepInput: string;
begin
  Result := FCepInput;
end;

procedure TMockMainView.ShowAddress(const AAddress: TCepAddress; const AProviderName: string);
begin
  FLastAddress := AAddress;
  FLastProviderName := AProviderName;
  FShowAddressCalled := True;
end;

procedure TMockMainView.ShowError(const AMessage: string);
begin
  FLastError := AMessage;
  FShowErrorCalled := True;
end;

procedure TMockMainView.ClearOutput;
begin
  FClearOutputCalled := True;
end;

procedure TMockMainView.Reset;
begin
  FCepInput := '';
  FillChar(FLastAddress, SizeOf(FLastAddress), 0);
  FLastProviderName := '';
  FLastError := '';
  FClearOutputCalled := False;
  FShowAddressCalled := False;
  FShowErrorCalled := False;
end;

end.

