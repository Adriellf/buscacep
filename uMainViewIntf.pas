unit uMainViewIntf;

interface

uses
  uCepModel;

type
  IMainView = interface
   ['{AFD3B6D1-7A21-4A50-9A43-1F51F4C10A01}']
    function GetCepInput: string;
    procedure ShowAddress(const AAddress: TCepAddress; const AProviderName: string);
    procedure ShowError(const AMessage: string);
    procedure ClearOutput;
  end;

implementation

end.
