program ProjectTeste;

{$IFNDEF TESTINSIGHT}
{$APPTYPE CONSOLE}
{$ENDIF}
{$STRONGLINKTYPES ON}
uses
  System.SysUtils,
  {$IFDEF TESTINSIGHT}
  TestInsight.DUnitX,
  {$ELSE}
  DUnitX.Loggers.Console,
  DUnitX.Loggers.Xml.NUnit,
  {$ENDIF }
  DUnitX.TestFramework,
  TestCepService in 'TestCepService.pas',
  TestMainController in 'TestMainController.pas',
  uCepService in 'uCepService.pas',
  uCepModel in 'uCepModel.pas',
  uMainController in 'uMainController.pas',
  uMainViewIntf in 'uMainViewIntf.pas',
  uMockMainView in 'uMockMainView.pas',
  uMockCepProvider in 'uMockCepProvider.pas';

{ keep comment here to protect the following conditional from being removed by the IDE when adding a unit }
{$IFNDEF TESTINSIGHT}
var
  runner: ITestRunner;
  results: IRunResults;
  logger: ITestLogger;
  nunitLogger : ITestLogger;
{$ENDIF}
begin
{$IFDEF TESTINSIGHT}
  TestInsight.DUnitX.RunRegisteredTests;
{$ELSE}
  try

    TDUnitX.CheckCommandLine;

    runner := TDUnitX.CreateRunner;

    runner.UseRTTI := True;

    runner.FailsOnNoAsserts := False;


    if TDUnitX.Options.ConsoleMode <> TDunitXConsoleMode.Off then
    begin
      logger := TDUnitXConsoleLogger.Create(TDUnitX.Options.ConsoleMode = TDunitXConsoleMode.Quiet);
      runner.AddLogger(logger);
    end;

    nunitLogger := TDUnitXXMLNUnitFileLogger.Create(TDUnitX.Options.XMLOutputFile);
    runner.AddLogger(nunitLogger);


    results := runner.Execute;
    if not results.AllPassed then
      System.ExitCode := EXIT_ERRORS;

    {$IFNDEF CI}

    Writeln('');
    Writeln('========================================');
    if results.AllPassed then
      Writeln('  SUCESSO: Todos os testes passaram!')
    else
      Writeln('  ATENCAO: Alguns testes falharam!');
    Writeln('========================================');
    Writeln('');
    Write('Pressione <Enter> para sair...');
    System.Readln;
    {$ENDIF}
  except
    on E: Exception do
    begin
      System.Writeln(E.ClassName, ': ', E.Message);
      Writeln('');
      Write('Pressione <Enter> para sair...');
      System.Readln;
    end;
  end;
{$ENDIF}
end.
