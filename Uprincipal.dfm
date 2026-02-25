object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'BuscaCep'
  ClientHeight = 335
  ClientWidth = 441
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object edtCep: TMaskEdit
    Left = 80
    Top = 72
    Width = 120
    Height = 23
    EditMask = '00000\-999;1;_'
    MaxLength = 9
    TabOrder = 0
    Text = '     -   '
  end
  object BtnBuscar: TButton
    Left = 224
    Top = 71
    Width = 75
    Height = 25
    Caption = 'Buscar'
    TabOrder = 1
    OnClick = BtnBuscarClick
  end
  object memResultado: TMemo
    Left = 80
    Top = 128
    Width = 305
    Height = 177
    ReadOnly = True
    TabOrder = 2
  end
end
