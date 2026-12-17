unit UFormDemo;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.ComCtrls,
  Vcl.Imaging.pngimage,
  FluiProgressBar4D;

type
  TFormDemo = class(TForm)
    imgFlui: TImage;
    lbTitleSettings: TLabel;
    pnlPreviewContainer: TPanel;
    pnlHeroCard: TPanel;
    lbPreviewTitle: TLabel;
    lbPreviewHint: TLabel;
    lbEventStatus: TLabel;
    pnlLinearCard: TPanel;
    lbLinearCardTitle: TLabel;
    pnlDashboardCard: TPanel;
    lbDashboardCardTitle: TLabel;
    ScrollBox1: TScrollBox;
    gbBasic: TGroupBox;
    lbStyle: TLabel;
    lbPosition: TLabel;
    lbThickness: TLabel;
    lbRounding: TLabel;
    lbStepCount: TLabel;
    cbbStyle: TComboBox;
    btnSimulateUpload: TButton;
    tbarPosition: TTrackBar;
    tbarThickness: TTrackBar;
    tbarRounding: TTrackBar;
    tbarStepCount: TTrackBar;
    gbEffects: TGroupBox;
    chkIndeterminate: TCheckBox;
    chkAnimateValue: TCheckBox;
    chkStriped: TCheckBox;
    chkAnimatedStripes: TCheckBox;
    chkShowShimmer: TCheckBox;
    chkUseGradient: TCheckBox;
    chkAutoThreshold: TCheckBox;
    chkShowNeedle: TCheckBox;
    gbLabels: TGroupBox;
    lbLabelPos: TLabel;
    lbTitleProp: TLabel;
    lbStatusProp: TLabel;
    chkShowPercentage: TCheckBox;
    cbbLabelPos: TComboBox;
    edtTitle: TEdit;
    edtStatusText: TEdit;
    gbColors: TGroupBox;
    lbTrackColor: TLabel;
    lbFillColor: TLabel;
    lbFillColorEnd: TLabel;
    cbTrackColor: TColorBox;
    cbFillColor: TColorBox;
    cbFillColorEnd: TColorBox;
    btnSampleUptime: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure cbbStyleChange(Sender: TObject);
    procedure tbarPositionChange(Sender: TObject);
    procedure LiveConfigChange(Sender: TObject);
    procedure ColorConfigChange(Sender: TObject);
    procedure btnSimulateUploadClick(Sender: TObject);
    procedure btnSampleUptimeClick(Sender: TObject);
  private
    FLoadedFontPath: string;
    FUpdatingUI: Boolean;
    FPreviewBar: TFluiProgressBar;
    FUploadShowcaseBar: TFluiProgressBar;
    FUptimeShowcaseBar: TFluiProgressBar;
    FSimTimer: TTimer;
    FSimulating: Boolean;
    procedure RegisterGoogleSansFont;
    procedure UnregisterGoogleSansFont;
    procedure LoadFluiLogo;
    procedure AddDivider(AParent: TWinControl; ATop, AWidth: Integer);
    procedure BuildHeroPreview;
    procedure BuildLinearShowcase;
    procedure BuildDashboardShowcase;
    procedure SyncControlsFromPreview;
    procedure StopSimulation;
    procedure SimTimerTick(Sender: TObject);
    procedure HandlePreviewChange(Sender: TObject);
    procedure HandlePreviewComplete(Sender: TObject);
    procedure HandleSegmentHover(Sender: TObject; Index: Integer;
      const StatusLabel: string);
  end;

var
  FormDemo: TFormDemo;

implementation

{$R *.dfm}

const
  FLUI_FR_PRIVATE = $10;

procedure TFormDemo.RegisterGoogleSansFont;
var
  LBaseDir: string;
  LCandidates: array[0..3] of string;
  I: Integer;
begin
  FLoadedFontPath := '';
  LBaseDir := ExtractFilePath(ParamStr(0));
  LCandidates[0] := LBaseDir + 'fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[1] := LBaseDir + '..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[2] := LBaseDir + '..\..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[3] := LBaseDir + '..\..\..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';

  for I := Low(LCandidates) to High(LCandidates) do
  begin
    if FileExists(LCandidates[I]) then
    begin
      if AddFontResourceEx(PChar(LCandidates[I]), FLUI_FR_PRIVATE, nil) > 0 then
      begin
        FLoadedFontPath := LCandidates[I];
        Font.Name := 'Google Sans';
        lbTitleSettings.Font.Name := 'Google Sans';
      end;
      Break;
    end;
  end;
end;

procedure TFormDemo.UnregisterGoogleSansFont;
begin
  if FLoadedFontPath <> '' then
  begin
    RemoveFontResourceEx(PChar(FLoadedFontPath), FLUI_FR_PRIVATE, nil);
    FLoadedFontPath := '';
  end;
end;

procedure TFormDemo.LoadFluiLogo;
var
  LStream: TResourceStream;
  LPng: TPngImage;
  LBaseDir: string;
  LCandidates: array[0..3] of string;
  I: Integer;
begin
  if FindResource(HInstance, 'FLUI_LOGO', RT_RCDATA) <> 0 then
  begin
    LStream := TResourceStream.Create(HInstance, 'FLUI_LOGO', RT_RCDATA);
    try
      LPng := TPngImage.Create;
      try
        LPng.LoadFromStream(LStream);
        imgFlui.Picture.Assign(LPng);
        Exit;
      finally
        LPng.Free;
      end;
    finally
      LStream.Free;
    end;
  end;

  LBaseDir := ExtractFilePath(ParamStr(0));
  LCandidates[0] := LBaseDir + 'assets\FLUI-logo.png';
  LCandidates[1] := LBaseDir + '..\assets\FLUI-logo.png';
  LCandidates[2] := LBaseDir + '..\..\assets\FLUI-logo.png';
  LCandidates[3] := LBaseDir + '..\..\..\assets\FLUI-logo.png';

  for I := Low(LCandidates) to High(LCandidates) do
  begin
    if FileExists(LCandidates[I]) then
    begin
      imgFlui.Picture.LoadFromFile(LCandidates[I]);
      Exit;
    end;
  end;
end;

procedure TFormDemo.AddDivider(AParent: TWinControl; ATop, AWidth: Integer);
var
  LShape: TShape;
begin
  LShape := TShape.Create(Self);
  LShape.Parent := AParent;
  LShape.Left := 18;
  LShape.Top := ATop;
  LShape.Width := AWidth;
  LShape.Height := 1;
  LShape.Brush.Color := FLUI_ZINC_100;
  LShape.Pen.Color := FLUI_ZINC_100;
end;

procedure TFormDemo.FormCreate(Sender: TObject);
begin
  RegisterGoogleSansFont;
  LoadFluiLogo;

  FSimulating := False;
  FSimTimer := TTimer.Create(Self);
  FSimTimer.Enabled := False;
  FSimTimer.Interval := 140;
  FSimTimer.OnTimer := SimTimerTick;

  FUpdatingUI := True;
  try
    BuildHeroPreview;
    BuildLinearShowcase;
    BuildDashboardShowcase;
    SyncControlsFromPreview;
  finally
    FUpdatingUI := False;
  end;
end;

procedure TFormDemo.FormDestroy(Sender: TObject);
begin
  StopSimulation;
  UnregisterGoogleSansFont;
end;

procedure TFormDemo.BuildHeroPreview;
var
  LStage: TPanel;
begin
  LStage := TPanel.Create(Self);
  LStage.Parent := pnlHeroCard;
  LStage.SetBounds(18, 56, 484, 144);
  LStage.BevelOuter := bvNone;
  LStage.Color := FLUI_ZINC_50;
  LStage.ParentBackground := False;
  LStage.DoubleBuffered := True;

  FPreviewBar := TFluiProgressBar.Create(Self);
  FPreviewBar.Parent := LStage;
  FPreviewBar.SetBounds(14, 10, 456, 124);
  FPreviewBar.Color := FLUI_ZINC_50;
  FPreviewBar.Font.Name := 'Google Sans';
  FPreviewBar.Font.Size := 9;
  FPreviewBar.Font.Style := [fsBold];
  FPreviewBar.SubtitleFont.Name := 'Google Sans';
  FPreviewBar.SubtitleFont.Size := 8;
  FPreviewBar.ValueFont.Name := 'Google Sans';
  FPreviewBar.ValueFont.Size := 16;
  FPreviewBar.ValueFont.Style := [fsBold];

  FPreviewBar.Style := psLinear;
  FPreviewBar.Min := 0;
  FPreviewBar.Max := 100;
  FPreviewBar.Position := 65;
  FPreviewBar.BarHeight := 12;
  FPreviewBar.StrokeWidth := 12;
  FPreviewBar.Rounding := 12;
  FPreviewBar.StepCount := 5;
  FPreviewBar.UseGradient := True;
  FPreviewBar.ShowShimmer := True;
  FPreviewBar.FillColor := FLUI_BLUE_600;
  FPreviewBar.FillColorEnd := FLUI_VIOLET;
  FPreviewBar.TrackColor := FLUI_ZINC_200;
  FPreviewBar.Title := 'Sincronização de Arquivos na Nuvem';
  FPreviewBar.StatusText := '42,5 MB de 65,0 MB transferidos';
  FPreviewBar.ShowPercentage := True;
  FPreviewBar.LabelPosition := plpTop;
  FPreviewBar.GenerateSampleUptime(30);
  FPreviewBar.OnChange := HandlePreviewChange;
  FPreviewBar.OnComplete := HandlePreviewComplete;
  FPreviewBar.OnSegmentHover := HandleSegmentHover;
end;

procedure TFormDemo.BuildLinearShowcase;
var
  LBar: TFluiProgressBar;
begin
  // 1. File Upload com Shimmer e Gradiente
  LBar := TFluiProgressBar.Create(Self);
  LBar.Parent := pnlLinearCard;
  LBar.SetBounds(18, 38, 484, 52);
  LBar.Color := clWhite;
  LBar.Style := psLinear;
  LBar.BarHeight := 10;
  LBar.Rounding := 10;
  LBar.UseGradient := True;
  LBar.ShowShimmer := True;
  LBar.FillColor := FLUI_BLUE_600;
  LBar.FillColorEnd := FLUI_CYAN;
  LBar.Title := 'Enviando relatorio_financeiro_2026.pdf';
  LBar.StatusText := '48,6 MB de 64,0 MB • 12 segundos restantes';
  LBar.Position := 76;
  FUploadShowcaseBar := LBar;

  // 2. Processamento com Listras Animadas
  LBar := TFluiProgressBar.Create(Self);
  LBar.Parent := pnlLinearCard;
  LBar.SetBounds(18, 94, 484, 42);
  LBar.Color := clWhite;
  LBar.Style := psLinear;
  LBar.BarHeight := 12;
  LBar.Rounding := 8;
  LBar.Striped := True;
  LBar.AnimatedStripes := True;
  LBar.FillColor := FLUI_EMERALD;
  LBar.LabelPosition := plpRight;
  LBar.Title := 'Indexação de registros em lote';
  LBar.Position := 62;

  // 3. Stepper de Onboarding (Etapas)
  LBar := TFluiProgressBar.Create(Self);
  LBar.Parent := pnlLinearCard;
  LBar.SetBounds(18, 142, 484, 52);
  LBar.Color := clWhite;
  LBar.Style := psSteps;
  LBar.StepCount := 5;
  LBar.StepGap := 6;
  LBar.BarHeight := 9;
  LBar.Rounding := 9;
  LBar.FillColor := FLUI_VIOLET;
  LBar.Title := 'Onboarding da Conta Corporativa';
  LBar.StatusText := 'Etapa atual: Integração com chaves de API';
  LBar.Position := 60;
  LBar.OnSegmentHover := HandleSegmentHover;

  // 4. Loader Indeterminado
  LBar := TFluiProgressBar.Create(Self);
  LBar.Parent := pnlLinearCard;
  LBar.SetBounds(18, 198, 484, 40);
  LBar.Color := clWhite;
  LBar.Style := psLinear;
  LBar.BarHeight := 8;
  LBar.Rounding := 8;
  LBar.Indeterminate := True;
  LBar.UseGradient := True;
  LBar.FillColor := FLUI_BLUE_600;
  LBar.FillColorEnd := FLUI_VIOLET;
  LBar.Title := 'Verificando credenciais no servidor seguro...';
  LBar.ShowPercentage := False;
end;

procedure TFormDemo.BuildDashboardShowcase;
var
  LBar: TFluiProgressBar;
begin
  // 1. Anel Circular — Armazenamento
  LBar := TFluiProgressBar.Create(Self);
  LBar.Parent := pnlDashboardCard;
  LBar.SetBounds(18, 36, 154, 114);
  LBar.Color := clWhite;
  LBar.Style := psCircular;
  LBar.StrokeWidth := 11;
  LBar.UseGradient := True;
  LBar.FillColor := FLUI_BLUE_600;
  LBar.FillColorEnd := FLUI_VIOLET;
  LBar.Title := 'Armazenamento';
  LBar.StatusText := '78 / 100 GB';
  LBar.Position := 78;

  // 2. Semicírculo — Carga do Servidor
  LBar := TFluiProgressBar.Create(Self);
  LBar.Parent := pnlDashboardCard;
  LBar.SetBounds(182, 36, 156, 114);
  LBar.Color := clWhite;
  LBar.Style := psSemiCircle;
  LBar.StrokeWidth := 11;
  LBar.AutoThresholdColors := True;
  LBar.Title := 'Carga do Servidor';
  LBar.StatusText := 'Moderada';
  LBar.Position := 64;

  // 3. Medidor 270° — Uso de CPU com Ponteiro
  LBar := TFluiProgressBar.Create(Self);
  LBar.Parent := pnlDashboardCard;
  LBar.SetBounds(348, 36, 154, 114);
  LBar.Color := clWhite;
  LBar.Style := psArcGauge;
  LBar.StrokeWidth := 10;
  LBar.AutoThresholdColors := True;
  LBar.ShowNeedle := True;
  LBar.ShowTicks := True;
  LBar.Title := 'Uso de CPU';
  LBar.StatusText := 'Pico';
  LBar.Position := 88;

  AddDivider(pnlDashboardCard, 154, 484);

  // 4. Barra de Uptime 30 Dias com Hover Interativo
  LBar := TFluiProgressBar.Create(Self);
  LBar.Parent := pnlDashboardCard;
  LBar.SetBounds(18, 160, 484, 64);
  LBar.Color := clWhite;
  LBar.Style := psUptimeBar;
  LBar.UptimeBarCount := 30;
  LBar.Title := 'API Gateway • Produção';
  LBar.StatusText := 'Passe o mouse sobre os dias para detalhes';
  LBar.GenerateSampleUptime(30);
  LBar.OnSegmentHover := HandleSegmentHover;
  FUptimeShowcaseBar := LBar;
end;

procedure TFormDemo.SyncControlsFromPreview;
var
  LThick: Integer;
begin
  if FPreviewBar = nil then
    Exit;

  cbbStyle.ItemIndex := Ord(FPreviewBar.Style);
  tbarPosition.Position := Round(FPreviewBar.Position);
  lbPosition.Caption := Format('Progresso (Position): %d%%', [tbarPosition.Position]);

  if FPreviewBar.Style in [psCircular, psSemiCircle, psArcGauge] then
  begin
    LThick := FPreviewBar.StrokeWidth;
    lbThickness.Caption := Format('Traço (StrokeWidth): %d px', [LThick]);
  end
  else
  begin
    LThick := FPreviewBar.BarHeight;
    lbThickness.Caption := Format('Altura (BarHeight): %d px', [LThick]);
  end;
  tbarThickness.Position := LThick;

  tbarRounding.Position := FPreviewBar.Rounding;
  lbRounding.Caption := Format('Arredondamento: %d px', [FPreviewBar.Rounding]);

  tbarStepCount.Position := FPreviewBar.StepCount;
  lbStepCount.Caption := Format('Etapas (StepCount): %d', [FPreviewBar.StepCount]);

  chkIndeterminate.Checked := FPreviewBar.Indeterminate;
  chkAnimateValue.Checked := FPreviewBar.AnimateValue;
  chkStriped.Checked := FPreviewBar.Striped;
  chkAnimatedStripes.Checked := FPreviewBar.AnimatedStripes;
  chkShowShimmer.Checked := FPreviewBar.ShowShimmer;
  chkUseGradient.Checked := FPreviewBar.UseGradient;
  chkAutoThreshold.Checked := FPreviewBar.AutoThresholdColors;
  chkShowNeedle.Checked := FPreviewBar.ShowNeedle;

  chkShowPercentage.Checked := FPreviewBar.ShowPercentage;
  cbbLabelPos.ItemIndex := Ord(FPreviewBar.LabelPosition);
  edtTitle.Text := FPreviewBar.Title;
  edtStatusText.Text := FPreviewBar.StatusText;

  cbTrackColor.Selected := FPreviewBar.TrackColor;
  cbFillColor.Selected := FPreviewBar.FillColor;
  cbFillColorEnd.Selected := FPreviewBar.FillColorEnd;
end;

procedure TFormDemo.cbbStyleChange(Sender: TObject);
begin
  if FUpdatingUI or (FPreviewBar = nil) then
    Exit;

  FUpdatingUI := True;
  try
    if cbbStyle.ItemIndex >= 0 then
    begin
      FPreviewBar.Style := TFluiProgressStyle(cbbStyle.ItemIndex);
      if FPreviewBar.Style = psArcGauge then
      begin
        FPreviewBar.ShowNeedle := True;
        FPreviewBar.AutoThresholdColors := True;
      end
      else if FPreviewBar.Style = psUptimeBar then
      begin
        if FPreviewBar.UptimeData = '' then
          FPreviewBar.GenerateSampleUptime(30);
      end;
      SyncControlsFromPreview;
      lbEventStatus.Caption := Format('Estilo alterado para: %s', [cbbStyle.Text]);
    end;
  finally
    FUpdatingUI := False;
  end;
end;

procedure TFormDemo.tbarPositionChange(Sender: TObject);
begin
  if FUpdatingUI or (FPreviewBar = nil) then
    Exit;

  StopSimulation;
  FPreviewBar.Position := tbarPosition.Position;
  lbPosition.Caption := Format('Progresso (Position): %d%%', [tbarPosition.Position]);
end;

procedure TFormDemo.LiveConfigChange(Sender: TObject);
begin
  if FUpdatingUI or (FPreviewBar = nil) then
    Exit;

  FUpdatingUI := True;
  try
    if FPreviewBar.Style in [psCircular, psSemiCircle, psArcGauge] then
    begin
      FPreviewBar.StrokeWidth := tbarThickness.Position;
      lbThickness.Caption := Format('Traço (StrokeWidth): %d px', [tbarThickness.Position]);
    end
    else
    begin
      FPreviewBar.BarHeight := tbarThickness.Position;
      lbThickness.Caption := Format('Altura (BarHeight): %d px', [tbarThickness.Position]);
    end;

    FPreviewBar.Rounding := tbarRounding.Position;
    lbRounding.Caption := Format('Arredondamento: %d px', [tbarRounding.Position]);

    FPreviewBar.StepCount := tbarStepCount.Position;
    lbStepCount.Caption := Format('Etapas (StepCount): %d', [tbarStepCount.Position]);

    FPreviewBar.Indeterminate := chkIndeterminate.Checked;
    FPreviewBar.AnimateValue := chkAnimateValue.Checked;
    FPreviewBar.Striped := chkStriped.Checked;
    FPreviewBar.AnimatedStripes := chkAnimatedStripes.Checked;
    FPreviewBar.ShowShimmer := chkShowShimmer.Checked;
    FPreviewBar.UseGradient := chkUseGradient.Checked;
    FPreviewBar.AutoThresholdColors := chkAutoThreshold.Checked;
    FPreviewBar.ShowNeedle := chkShowNeedle.Checked;

    FPreviewBar.ShowPercentage := chkShowPercentage.Checked;
    if cbbLabelPos.ItemIndex >= 0 then
      FPreviewBar.LabelPosition := TFluiProgressLabelPosition(cbbLabelPos.ItemIndex);
    FPreviewBar.Title := edtTitle.Text;
    FPreviewBar.StatusText := edtStatusText.Text;
  finally
    FUpdatingUI := False;
  end;
end;

procedure TFormDemo.ColorConfigChange(Sender: TObject);
begin
  if FUpdatingUI or (FPreviewBar = nil) then
    Exit;

  FPreviewBar.TrackColor := cbTrackColor.Selected;
  FPreviewBar.FillColor := cbFillColor.Selected;
  FPreviewBar.FillColorEnd := cbFillColorEnd.Selected;
end;

procedure TFormDemo.StopSimulation;
begin
  FSimulating := False;
  if Assigned(FSimTimer) then
    FSimTimer.Enabled := False;
  if Assigned(btnSimulateUpload) then
    btnSimulateUpload.Caption := 'Simular Upload';
end;

procedure TFormDemo.btnSimulateUploadClick(Sender: TObject);
begin
  if FPreviewBar = nil then
    Exit;

  if FSimulating then
  begin
    StopSimulation;
    lbEventStatus.Caption := 'Simulação de upload pausada pelo usuário.';
    Exit;
  end;

  FUpdatingUI := True;
  try
    FPreviewBar.Indeterminate := False;
    chkIndeterminate.Checked := False;
    FPreviewBar.AnimateValue := True;
    chkAnimateValue.Checked := True;
    FPreviewBar.Position := 0;
    tbarPosition.Position := 0;
    lbPosition.Caption := 'Progresso (Position): 0%';
  finally
    FUpdatingUI := False;
  end;

  if Assigned(FUploadShowcaseBar) then
    FUploadShowcaseBar.Position := 0;

  FSimulating := True;
  btnSimulateUpload.Caption := 'Parar Simulação';
  lbEventStatus.Caption := 'Simulando transferência de arquivos...';
  FSimTimer.Enabled := True;
end;

procedure TFormDemo.SimTimerTick(Sender: TObject);
var
  LNext: Double;
begin
  if (not FSimulating) or (FPreviewBar = nil) then
  begin
    StopSimulation;
    Exit;
  end;

  LNext := FPreviewBar.Position + 4.0;
  if LNext >= 100.0 then
    LNext := 100.0;

  FPreviewBar.Position := LNext;
  if Assigned(FUploadShowcaseBar) then
    FUploadShowcaseBar.Position := LNext;

  FUpdatingUI := True;
  try
    tbarPosition.Position := Round(LNext);
    lbPosition.Caption := Format('Progresso (Position): %d%%', [Round(LNext)]);
  finally
    FUpdatingUI := False;
  end;

  if LNext >= 100.0 then
    StopSimulation;
end;

procedure TFormDemo.btnSampleUptimeClick(Sender: TObject);
var
  LStates: array[0..3] of Char;
  I: Integer;
  LData: string;
  LRnd: Integer;
begin
  LStates[0] := 'O';
  LStates[1] := 'D';
  LStates[2] := 'X';
  LStates[3] := 'N';

  Randomize;
  SetLength(LData, 30);
  for I := 1 to 30 do
  begin
    LRnd := Random(100);
    if LRnd < 84 then
      LData[I] := LStates[0]
    else if LRnd < 92 then
      LData[I] := LStates[1]
    else if LRnd < 96 then
      LData[I] := LStates[2]
    else
      LData[I] := LStates[3];
  end;

  if Assigned(FUptimeShowcaseBar) then
    FUptimeShowcaseBar.UptimeData := LData;

  if Assigned(FPreviewBar) then
  begin
    FPreviewBar.UptimeData := LData;
    FUpdatingUI := True;
    try
      FPreviewBar.Style := psUptimeBar;
      SyncControlsFromPreview;
    finally
      FUpdatingUI := False;
    end;
  end;

  lbEventStatus.Caption := Format('Nova série de Uptime gerada (%.1f%% operacional).',
    [FUptimeShowcaseBar.GetUptimePercentage]);
end;

procedure TFormDemo.HandlePreviewChange(Sender: TObject);
begin
  if Sender = FPreviewBar then
    lbEventStatus.Caption := Format('OnChange: Position = %.0f (%.0f%%)',
      [FPreviewBar.Position, FPreviewBar.Percent]);
end;

procedure TFormDemo.HandlePreviewComplete(Sender: TObject);
begin
  if Sender = FPreviewBar then
    lbEventStatus.Caption := 'OnComplete: Progresso atingiu 100% com sucesso!';
end;

procedure TFormDemo.HandleSegmentHover(Sender: TObject; Index: Integer;
  const StatusLabel: string);
begin
  if Index >= 0 then
    lbEventStatus.Caption := Format('OnSegmentHover [#%d]: %s', [Index + 1, StatusLabel])
  else
    lbEventStatus.Caption := 'Status: passe o mouse nas barras de Uptime ou Etapas para inspecionar.';
end;

end.
