unit Uprincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs,uMainViewIntf, uCepModel, uMainController,
  Vcl.StdCtrls, Vcl.Mask;
type
  TForm1 = class(TForm, IMainView)
    edtCep: TMaskEdit;
    BtnBuscar: TButton;
    memResultado: TMemo;
    procedure BtnBuscarClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);

  private
    FController: TMainController;
    function GetCepInput: string;
    procedure ShowAddress(const AAddress: TCepAddress; const AProviderName: string);
    procedure ShowError(const AMessage: string);
    procedure ClearOutput;
  public

  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

{ TForm1 }
procedure TForm1.FormCreate(Sender: TObject);
begin
  FController := TMainController.Create(Self as IMainView);
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  FController.Free;
end;

procedure TForm1.btnBuscarClick(Sender: TObject);
begin
  FController.BuscarCep;
end;

function TForm1.GetCepInput: string;
begin
  Result := edtCep.Text;
end;

procedure TForm1.ShowAddress(const AAddress: TCepAddress; const AProviderName: string);
begin
  memResultado.Lines.Clear;
  memResultado.Lines.Add('Provedor: '    + AProviderName);
  memResultado.Lines.Add('CEP: '         + AAddress.Cep);
  memResultado.Lines.Add('Logradouro: '  + AAddress.Logradouro);
  memResultado.Lines.Add('Bairro: '      + AAddress.Bairro);
  memResultado.Lines.Add('Cidade: '      + AAddress.Cidade);
  memResultado.Lines.Add('UF: '          + AAddress.UF);
end;

procedure TForm1.ShowError(const AMessage: string);
begin
  MessageDlg(AMessage, mtError, [mbOK], 0);
end;


procedure TForm1.ClearOutput;
begin
  memResultado.Clear;
end;


end.
