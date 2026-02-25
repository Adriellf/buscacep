unit uCepService;

interface

uses
  System.SysUtils, System.Classes, System.Net.HttpClient, System.Net.URLClient,
  System.JSON, System.Generics.Collections, System.Character,
  uCepModel;

type
  ICepProvider = interface
    ['{C79B5C4C-7027-4D0B-9E12-8E7E5C1D2B34}']
    function TryGetAddress(const ACep: string; out AAddress: TCepAddress): Boolean;
    function Name: string;
  end;


  TCepService = class
  private
    FProviders: TList<ICepProvider>;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AddProvider(const AProvider: ICepProvider);
    function GetAddress(const ACep: string; out AAddress: TCepAddress; out AProviderName: string): Boolean;
  end;


  TViaCepProvider = class(TInterfacedObject, ICepProvider)
  public
    function TryGetAddress(const ACep: string; out AAddress: TCepAddress): Boolean;
    function Name: string;
  end;

  TApiCepProvider = class(TInterfacedObject, ICepProvider)
  public
    function TryGetAddress(const ACep: string; out AAddress: TCepAddress): Boolean;
    function Name: string;
  end;

  TAwesomeCepProvider = class(TInterfacedObject, ICepProvider)
  public
    function TryGetAddress(const ACep: string; out AAddress: TCepAddress): Boolean;
    function Name: string;
  end;

implementation

function OnlyDigits(const S: string): string;
var
  C: Char;
begin
  Result := '';
  for C in S do
    if C.IsDigit then
      Result := Result + C;
end;

function CreateHttpClient: THTTPClient;
begin
  Result := THTTPClient.Create;
  Result.ConnectionTimeout := 3000;
  Result.ResponseTimeout   := 3000;
end;



constructor TCepService.Create;
begin
  inherited;
  FProviders := TList<ICepProvider>.Create;
end;

destructor TCepService.Destroy;
begin
  FProviders.Free;
  inherited;
end;

procedure TCepService.AddProvider(const AProvider: ICepProvider);
begin
  FProviders.Add(AProvider);
end;

function TCepService.GetAddress(const ACep: string; out AAddress: TCepAddress;
  out AProviderName: string): Boolean;
var
  Provider: ICepProvider;
begin
  Result := False;
  AProviderName := '';
  for Provider in FProviders do
    if Provider.TryGetAddress(ACep, AAddress) then
    begin
      Result := True;
      AProviderName := Provider.Name;
      Exit;
    end;
end;



function TViaCepProvider.Name: string;
begin
  Result := 'ViaCEP';
end;

function TViaCepProvider.TryGetAddress(const ACep: string; out AAddress: TCepAddress): Boolean;
var
  Client: THTTPClient;
  Resp: IHTTPResponse;
  Json: TJSONObject;
  CepDigits: string;
  Erro: Boolean;
begin
  Result := False;
  FillChar(AAddress, SizeOf(AAddress), 0);

  CepDigits := OnlyDigits(ACep);
  if Length(CepDigits) <> 8 then
    Exit;

  Client := CreateHttpClient;
  try
    Resp := Client.Get(Format('https://viacep.com.br/ws/%s/json/', [CepDigits]));
    if Resp.StatusCode <> 200 then
      Exit;

    Json := TJSONObject(TJSONObject.ParseJSONValue(Resp.ContentAsString));
    try
      if Json = nil then
        Exit;

      if Json.TryGetValue<Boolean>('erro', Erro) and Erro then
        Exit;

      AAddress.Cep        := Json.GetValue<string>('cep');
      AAddress.Logradouro := Json.GetValue<string>('logradouro');
      AAddress.Bairro     := Json.GetValue<string>('bairro');
      AAddress.Cidade     := Json.GetValue<string>('localidade');
      AAddress.UF         := Json.GetValue<string>('uf');

      Result := True;
    finally
      Json.Free;
    end;
  except
    Result := False;
  end;
end;


function TApiCepProvider.Name: string;
begin
  Result := 'ApiCEP';
end;

function TApiCepProvider.TryGetAddress(const ACep: string; out AAddress: TCepAddress): Boolean;
var
  Client: THTTPClient;
  Resp: IHTTPResponse;
  Json: TJSONObject;
  CepDigits, CepMask: string;
  Status: Integer;
  Ok: Boolean;
begin
  Result := False;
  FillChar(AAddress, SizeOf(AAddress), 0);

  CepDigits := OnlyDigits(ACep);
  if Length(CepDigits) <> 8 then
    Exit;

  CepMask := Copy(CepDigits, 1, 5) + '-' + Copy(CepDigits, 6, 3);

  Client := CreateHttpClient;
  try
    Resp := Client.Get('https://ws.apicep.com/cep.json?code=' + CepMask);
    if Resp.StatusCode <> 200 then
      Exit;

    Json := TJSONObject(TJSONObject.ParseJSONValue(Resp.ContentAsString));
    try
      if Json = nil then
        Exit;

      if (not Json.TryGetValue<Integer>('status', Status)) or
         (not Json.TryGetValue<Boolean>('ok', Ok)) or
         (Status <> 200) or (not Ok) then
        Exit;

      AAddress.Cep        := Json.GetValue<string>('code');
      AAddress.Logradouro := Json.GetValue<string>('address');
      AAddress.Bairro     := Json.GetValue<string>('district');
      AAddress.Cidade     := Json.GetValue<string>('city');
      AAddress.UF         := Json.GetValue<string>('state');

      Result := True;
    finally
      Json.Free;
    end;
  except
    Result := False;
  end;
end;

{ TAwesomeCepProvider }

function TAwesomeCepProvider.Name: string;
begin
  Result := 'AwesomeAPI';
end;

function TAwesomeCepProvider.TryGetAddress(const ACep: string; out AAddress: TCepAddress): Boolean;
var
  Client: THTTPClient;
  Resp: IHTTPResponse;
  Json: TJSONObject;
  CepDigits: string;
begin
  Result := False;
  FillChar(AAddress, SizeOf(AAddress), 0);

  CepDigits := OnlyDigits(ACep);
  if Length(CepDigits) <> 8 then
    Exit;

  Client := CreateHttpClient;
  try
    Resp := Client.Get('https://cep.awesomeapi.com.br/json/' + CepDigits);
    if Resp.StatusCode <> 200 then
      Exit;

    Json := TJSONObject(TJSONObject.ParseJSONValue(Resp.ContentAsString));
    try
      if Json = nil then
        Exit;

      AAddress.Cep        := Json.GetValue<string>('cep');
      AAddress.Logradouro := Json.GetValue<string>('address');
      AAddress.Bairro     := Json.GetValue<string>('district');
      AAddress.Cidade     := Json.GetValue<string>('city');
      AAddress.UF         := Json.GetValue<string>('state');

      Result := True;
    finally
      Json.Free;
    end;
  except
    Result := False;
  end;
end;

end.
