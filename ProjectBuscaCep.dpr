program ProjectBuscaCep;

uses
  Vcl.Forms,
  Uprincipal in 'Uprincipal.pas' {Form1},
  uCepModel in 'uCepModel.pas',
  uCepService in 'uCepService.pas',
  uMainViewIntf in 'uMainViewIntf.pas',
  uMainController in 'uMainController.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
