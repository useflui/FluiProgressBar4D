program DemoProgressBar;

uses
  Vcl.Forms,
  UFormDemo in 'UFormDemo.pas' {FormDemo};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'FluiProgressBar4D - Demonstração Interativa';
  Application.CreateForm(TFormDemo, FormDemo);
  Application.Run;
end.
