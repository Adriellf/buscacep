unit uMainController;

interface

uses
  System.SysUtils,
  uMainViewIntf, uCepModel, uCepService;

type
  TMainController = class
  private
    FView: IMainView;
    FCepService: TCepService;
    procedure ConfigureProviders;
  public
    constructor Create(const AView: IMainView);
    destructor Destroy; override;

    procedure BuscarCep;
  end;

implementation



constructor TMainController.Create(const AView: IMainView);
begin
  inherited Create;
  FView := AView;
  FCepService := TCepService.Create;
  ConfigureProviders;
end;

destructor TMainController.Destroy;
begin
  FCepService.Free;
  inherited;
end;

procedure TMainController.ConfigureProviders;
begin
  FCepService.AddProvider(TViaCepProvider.Create);
  FCepService.AddProvider(TApiCepProvider.Create);
  FCepService.AddProvider(TAwesomeCepProvider.Create);
end;

procedure TMainController.BuscarCep;
var
  Cep: string;
  Addr: TCepAddress;
  ProviderName: string;
begin
  FView.ClearOutput;
  Cep := FView.GetCepInput;

  if Cep.Trim = '' then
  begin
    FView.ShowError('Informe um CEP.');
    Exit;
  end;

  if FCepService.GetAddress(Cep, Addr, ProviderName) then
    FView.ShowAddress(Addr, ProviderName)
  else
    FView.ShowError('Nenhum serviço conseguiu localizar o CEP informado.');
end;

end.
