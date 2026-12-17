unit FluiProgressBar4D;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Math,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.ExtCtrls,
  Winapi.GDIPAPI,
  Winapi.GDIPOBJ;

const
  FLUI_ZINC_900 = $001B1818; // #18181B
  FLUI_ZINC_700 = $00463F3F; // #3F3F46
  FLUI_ZINC_500 = $007A7171; // #71717A
  FLUI_ZINC_400 = $00AAA1A1; // #A1A1AA
  FLUI_ZINC_300 = $00D8D4D4; // #D4D4D8
  FLUI_ZINC_200 = $00E7E4E4; // #E4E4E7
  FLUI_ZINC_100 = $00F5F4F4; // #F4F4F5
  FLUI_ZINC_50  = $00FAFAFA; // #FAFAFA
  FLUI_BLUE_600 = $00EB6325; // #2563EB
  FLUI_BLUE_50  = $00FFF6EF; // #EFF6FF
  FLUI_VIOLET   = $00ED3A7C; // #7C3AED
  FLUI_CYAN     = $00D4B606; // #06B6D4
  FLUI_EMERALD  = $00699605; // #059669
  FLUI_AMBER    = $000677D9; // #D97706
  FLUI_ROSE     = $00481DE1; // #E11D48

type
  TFluiProgressStyle = (
    psLinear,
    psCircular,
    psSemiCircle,
    psArcGauge,
    psSteps,
    psUptimeBar
  );

  TFluiProgressLabelPosition = (
    plpTop,
    plpRight,
    plpInside,
    plpBottom,
    plpNone
  );

  TFluiProgressSegmentHoverEvent = procedure(Sender: TObject; Index: Integer;
    const StatusLabel: string) of object;

  TFluiProgressBar = class(TCustomControl)
  private
    FMin: Double;
    FMax: Double;
    FPosition: Double;
    FDisplayPosition: Double;
    FStartPosition: Double;
    FAnimStartTick: Cardinal;
    FValueAnimating: Boolean;

    FStyle: TFluiProgressStyle;
    FBarHeight: Integer;
    FStrokeWidth: Integer;
    FRounding: Integer;
    FStepCount: Integer;
    FStepGap: Integer;

    FTrackColor: TColor;
    FFillColor: TColor;
    FFillColorEnd: TColor;
    FUseGradient: Boolean;
    FStriped: Boolean;
    FAnimatedStripes: Boolean;
    FShowShimmer: Boolean;
    FShowNeedle: Boolean;
    FShowTicks: Boolean;

    FAutoThresholdColors: Boolean;
    FThresholdWarning: Double;
    FThresholdDanger: Double;
    FColorSuccess: TColor;
    FColorWarning: TColor;
    FColorDanger: TColor;
    FInvertThresholds: Boolean;

    FTitle: string;
    FStatusText: string;
    FShowPercentage: Boolean;
    FLabelPosition: TFluiProgressLabelPosition;
    FPercentageDecimals: Integer;
    FSubtitleFont: TFont;
    FValueFont: TFont;

    FAnimateValue: Boolean;
    FAnimationDuration: Integer;
    FIndeterminate: Boolean;
    FAnimTimer: TTimer;
    FIndeterminatePhase: Single;
    FStripeOffset: Single;
    FShimmerPhase: Single;
    FLastTickCount: Cardinal;

    FUptimeBarCount: Integer;
    FUptimeData: string;
    FUptimeNoDataColor: TColor;
    FHoveredSegment: Integer;
    FSegmentRects: array of TGPRectF;
    FBaseHint: string;
    FSettingInternalHint: Boolean;

    FOnChange: TNotifyEvent;
    FOnComplete: TNotifyEvent;
    FOnSegmentHover: TFluiProgressSegmentHoverEvent;

    function GetPercent: Double;
    function GetDisplayRatio: Single;
    function ClampPosition(const AValue: Double): Double;
    function IsMinStored: Boolean;
    function IsMaxStored: Boolean;
    function IsPositionStored: Boolean;
    function IsThresholdWarningStored: Boolean;
    function IsThresholdDangerStored: Boolean;

    procedure SetMin(const Value: Double);
    procedure SetMax(const Value: Double);
    procedure SetPosition(const Value: Double);
    procedure SetStyle(const Value: TFluiProgressStyle);
    procedure SetBarHeight(const Value: Integer);
    procedure SetStrokeWidth(const Value: Integer);
    procedure SetRounding(const Value: Integer);
    procedure SetStepCount(const Value: Integer);
    procedure SetStepGap(const Value: Integer);

    procedure SetTrackColor(const Value: TColor);
    procedure SetFillColor(const Value: TColor);
    procedure SetFillColorEnd(const Value: TColor);
    procedure SetUseGradient(const Value: Boolean);
    procedure SetStriped(const Value: Boolean);
    procedure SetAnimatedStripes(const Value: Boolean);
    procedure SetShowShimmer(const Value: Boolean);
    procedure SetShowNeedle(const Value: Boolean);
    procedure SetShowTicks(const Value: Boolean);

    procedure SetAutoThresholdColors(const Value: Boolean);
    procedure SetThresholdWarning(const Value: Double);
    procedure SetThresholdDanger(const Value: Double);
    procedure SetColorSuccess(const Value: TColor);
    procedure SetColorWarning(const Value: TColor);
    procedure SetColorDanger(const Value: TColor);
    procedure SetInvertThresholds(const Value: Boolean);

    procedure SetTitle(const Value: string);
    procedure SetStatusText(const Value: string);
    procedure SetShowPercentage(const Value: Boolean);
    procedure SetLabelPosition(const Value: TFluiProgressLabelPosition);
    procedure SetPercentageDecimals(const Value: Integer);
    procedure SetSubtitleFont(const Value: TFont);
    procedure SetValueFont(const Value: TFont);

    procedure SetAnimateValue(const Value: Boolean);
    procedure SetAnimationDuration(const Value: Integer);
    procedure SetIndeterminate(const Value: Boolean);

    procedure SetUptimeBarCount(const Value: Integer);
    procedure SetUptimeData(const Value: string);
    procedure SetUptimeNoDataColor(const Value: TColor);

    procedure SubFontChanged(Sender: TObject);
    procedure EnsureAnimTimer;
    procedure UpdateTimerState;
    procedure AnimTimerTick(Sender: TObject);

    function ColorToGDIP(AColor: TColor; AAlpha: Byte): TGPColor;
    function AdjustBrightness(AColor: TColor; ADelta: Integer): TColor;
    function ResolveActiveColor(APercent: Double): TColor;
    function ResolveActiveEndColor(APercent: Double): TColor;
    function CreateRoundedRectPath(const ARect: TGPRectF; ARadius: Single): TGPGraphicsPath;
    function CreateFontFamilySafe(const AFontName: string): TGPFontFamily;
    function GetGDIPlusFontStyle(AStyle: TFontStyles): Integer;
    function FormatPercentText(APercent: Double): string;
    function GetUptimeCharAt(AIndex: Integer): Char;
    function GetUptimeStatusName(ACh: Char): string;
    function GetUptimeDayLabel(AIndex: Integer): string;
    function GetUptimeColorForChar(ACh: Char): TColor;
    function GetStepSegmentLabel(AIndex: Integer): string;

    procedure DrawTextGP(AGraphics: TGPGraphics; const AText: string;
      AFont: TFont; const ARect: TGPRectF; AHAlign, AVAlign: TStringAlignment;
      AColorOverride: TColor; AUseColorOverride: Boolean; AOpacity: Single;
      AFontSizeOverride: Single = 0.0);
    procedure DrawDiagonalStripes(AGraphics: TGPGraphics; const AClipPath: TGPGraphicsPath;
      const ABounds: TGPRectF; AOpacity: Single);
    procedure DrawShimmerSweep(AGraphics: TGPGraphics; const AClipPath: TGPGraphicsPath;
      const ABounds: TGPRectF; AOpacity: Single);
    procedure DrawFilledBarRect(AGraphics: TGPGraphics; const ABarRect: TGPRectF;
      ARadius: Single; AStartColor, AEndColor: TColor; AOpacity: Single;
      AAllowEffects: Boolean);

    procedure PaintLinear(AGraphics: TGPGraphics; AOpacity: Single);
    procedure PaintCircular(AGraphics: TGPGraphics; AOpacity: Single);
    procedure PaintSemiCircle(AGraphics: TGPGraphics; AOpacity: Single);
    procedure PaintArcGauge(AGraphics: TGPGraphics; AOpacity: Single);
    procedure PaintSteps(AGraphics: TGPGraphics; AOpacity: Single);
    procedure PaintUptimeBar(AGraphics: TGPGraphics; AOpacity: Single);

    procedure UpdateHoveredSegment(AX, AY: Integer);
    procedure ClearHoveredSegment;
  protected
    procedure Loaded; override;
    procedure Paint; override;
    procedure Resize; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;
    procedure CMHintShow(var Message: TCMHintShow); message CM_HINTSHOW;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure DoChange; virtual;
    procedure DoComplete; virtual;
    procedure DoSegmentHover(AIndex: Integer; const AStatusLabel: string); virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure StepBy(ADelta: Double);
    procedure Reset;
    procedure SetUptimeDay(AIndex: Integer; AStatus: Char);
    procedure GenerateSampleUptime(ADays: Integer = 30);
    function GetUptimePercentage: Double;

    property Percent: Double read GetPercent;
    property HoveredSegment: Integer read FHoveredSegment;
  published
    property Min: Double read FMin write SetMin stored IsMinStored;
    property Max: Double read FMax write SetMax stored IsMaxStored;
    property Position: Double read FPosition write SetPosition stored IsPositionStored;

    property Style: TFluiProgressStyle read FStyle write SetStyle default psLinear;
    property BarHeight: Integer read FBarHeight write SetBarHeight default 10;
    property StrokeWidth: Integer read FStrokeWidth write SetStrokeWidth default 12;
    property Rounding: Integer read FRounding write SetRounding default 12;
    property StepCount: Integer read FStepCount write SetStepCount default 5;
    property StepGap: Integer read FStepGap write SetStepGap default 6;

    property TrackColor: TColor read FTrackColor write SetTrackColor default FLUI_ZINC_200;
    property FillColor: TColor read FFillColor write SetFillColor default FLUI_BLUE_600;
    property FillColorEnd: TColor read FFillColorEnd write SetFillColorEnd default FLUI_VIOLET;
    property UseGradient: Boolean read FUseGradient write SetUseGradient default False;
    property Striped: Boolean read FStriped write SetStriped default False;
    property AnimatedStripes: Boolean read FAnimatedStripes write SetAnimatedStripes default False;
    property ShowShimmer: Boolean read FShowShimmer write SetShowShimmer default False;
    property ShowNeedle: Boolean read FShowNeedle write SetShowNeedle default False;
    property ShowTicks: Boolean read FShowTicks write SetShowTicks default True;

    property AutoThresholdColors: Boolean read FAutoThresholdColors write SetAutoThresholdColors default False;
    property ThresholdWarning: Double read FThresholdWarning write SetThresholdWarning stored IsThresholdWarningStored;
    property ThresholdDanger: Double read FThresholdDanger write SetThresholdDanger stored IsThresholdDangerStored;
    property ColorSuccess: TColor read FColorSuccess write SetColorSuccess default FLUI_EMERALD;
    property ColorWarning: TColor read FColorWarning write SetColorWarning default FLUI_AMBER;
    property ColorDanger: TColor read FColorDanger write SetColorDanger default FLUI_ROSE;
    property InvertThresholds: Boolean read FInvertThresholds write SetInvertThresholds default False;

    property Title: string read FTitle write SetTitle;
    property StatusText: string read FStatusText write SetStatusText;
    property ShowPercentage: Boolean read FShowPercentage write SetShowPercentage default True;
    property LabelPosition: TFluiProgressLabelPosition read FLabelPosition write SetLabelPosition default plpTop;
    property PercentageDecimals: Integer read FPercentageDecimals write SetPercentageDecimals default 0;
    property SubtitleFont: TFont read FSubtitleFont write SetSubtitleFont;
    property ValueFont: TFont read FValueFont write SetValueFont;

    property AnimateValue: Boolean read FAnimateValue write SetAnimateValue default True;
    property AnimationDuration: Integer read FAnimationDuration write SetAnimationDuration default 320;
    property Indeterminate: Boolean read FIndeterminate write SetIndeterminate default False;

    property UptimeBarCount: Integer read FUptimeBarCount write SetUptimeBarCount default 30;
    property UptimeData: string read FUptimeData write SetUptimeData;
    property UptimeNoDataColor: TColor read FUptimeNoDataColor write SetUptimeNoDataColor default FLUI_ZINC_200;

    property Align;
    property Anchors;
    property Color default clWhite;
    property Constraints;
    property Cursor;
    property Enabled;
    property Font;
    property Hint;
    property ParentColor default False;
    property ParentFont default False;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property Visible;

    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnComplete: TNotifyEvent read FOnComplete write FOnComplete;
    property OnSegmentHover: TFluiProgressSegmentHoverEvent read FOnSegmentHover write FOnSegmentHover;
    property OnClick;
    property OnDblClick;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
  end;

procedure Register;

implementation

const
  DEG_TO_RAD = Pi / 180.0;
  EPSILON    = 1.0E-6;

function ClampByte(AValue: Integer): Byte;
begin
  if AValue < 0 then
    Result := 0
  else if AValue > 255 then
    Result := 255
  else
    Result := Byte(AValue);
end;

function EaseOutCubic(T: Single): Single;
var
  Inv: Single;
begin
  if T <= 0.0 then
    Result := 0.0
  else if T >= 1.0 then
    Result := 1.0
  else
  begin
    Inv := 1.0 - T;
    Result := 1.0 - (Inv * Inv * Inv);
  end;
end;

function PointInGPRectF(AX, AY: Single; const ARect: TGPRectF): Boolean;
begin
  Result := (AX >= ARect.X) and (AX <= ARect.X + ARect.Width) and
            (AY >= ARect.Y) and (AY <= ARect.Y + ARect.Height);
end;

{ TFluiProgressBar }

constructor TFluiProgressBar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque, csClickEvents];
  DoubleBuffered := True;
  ParentColor := False;
  ParentFont := False;
  Color := clWhite;

  Width := 320;
  Height := 56;

  Font.Name := 'Google Sans';
  Font.Size := 9;
  Font.Color := FLUI_ZINC_900;
  Font.Style := [fsBold];

  FSubtitleFont := TFont.Create;
  FSubtitleFont.Name := 'Google Sans';
  FSubtitleFont.Size := 8;
  FSubtitleFont.Color := FLUI_ZINC_500;
  FSubtitleFont.OnChange := SubFontChanged;

  FValueFont := TFont.Create;
  FValueFont.Name := 'Google Sans';
  FValueFont.Size := 16;
  FValueFont.Style := [fsBold];
  FValueFont.Color := FLUI_ZINC_900;
  FValueFont.OnChange := SubFontChanged;

  FMin := 0.0;
  FMax := 100.0;
  FPosition := 65.0;
  FDisplayPosition := 65.0;
  FStartPosition := 65.0;
  FAnimStartTick := 0;
  FValueAnimating := False;

  FStyle := psLinear;
  FBarHeight := 10;
  FStrokeWidth := 12;
  FRounding := 12;
  FStepCount := 5;
  FStepGap := 6;

  FTrackColor := FLUI_ZINC_200;
  FFillColor := FLUI_BLUE_600;
  FFillColorEnd := FLUI_VIOLET;
  FUseGradient := False;
  FStriped := False;
  FAnimatedStripes := False;
  FShowShimmer := False;
  FShowNeedle := False;
  FShowTicks := True;

  FAutoThresholdColors := False;
  FThresholdWarning := 60.0;
  FThresholdDanger := 85.0;
  FColorSuccess := FLUI_EMERALD;
  FColorWarning := FLUI_AMBER;
  FColorDanger := FLUI_ROSE;
  FInvertThresholds := False;

  FTitle := '';
  FStatusText := '';
  FShowPercentage := True;
  FLabelPosition := plpTop;
  FPercentageDecimals := 0;

  FAnimateValue := True;
  FAnimationDuration := 320;
  FIndeterminate := False;
  FAnimTimer := nil;
  FIndeterminatePhase := 0.0;
  FStripeOffset := 0.0;
  FShimmerPhase := 0.0;
  FLastTickCount := 0;

  FUptimeBarCount := 30;
  FUptimeData := '';
  FUptimeNoDataColor := FLUI_ZINC_200;
  FHoveredSegment := -1;
  FBaseHint := '';
  FSettingInternalHint := False;
  ShowHint := True;
end;

destructor TFluiProgressBar.Destroy;
begin
  FreeAndNil(FAnimTimer);
  FreeAndNil(FSubtitleFont);
  FreeAndNil(FValueFont);
  inherited Destroy;
end;

procedure TFluiProgressBar.Loaded;
begin
  inherited Loaded;
  FBaseHint := Hint;
  FPosition := ClampPosition(FPosition);
  FDisplayPosition := FPosition;
  FStartPosition := FPosition;
  FValueAnimating := False;
  UpdateTimerState;
end;

function TFluiProgressBar.ClampPosition(const AValue: Double): Double;
begin
  if AValue < FMin then
    Result := FMin
  else if AValue > FMax then
    Result := FMax
  else
    Result := AValue;
end;

function TFluiProgressBar.GetPercent: Double;
var
  LRange: Double;
begin
  LRange := FMax - FMin;
  if LRange <= EPSILON then
    Result := 0.0
  else
    Result := EnsureRange(((FPosition - FMin) / LRange) * 100.0, 0.0, 100.0);
end;

function TFluiProgressBar.GetDisplayRatio: Single;
var
  LRange: Double;
begin
  LRange := FMax - FMin;
  if LRange <= EPSILON then
    Result := 0.0
  else
    Result := EnsureRange((FDisplayPosition - FMin) / LRange, 0.0, 1.0);
end;

function TFluiProgressBar.IsMinStored: Boolean;
begin
  Result := Abs(FMin - 0.0) > EPSILON;
end;

function TFluiProgressBar.IsMaxStored: Boolean;
begin
  Result := Abs(FMax - 100.0) > EPSILON;
end;

function TFluiProgressBar.IsPositionStored: Boolean;
begin
  Result := Abs(FPosition - 65.0) > EPSILON;
end;

function TFluiProgressBar.IsThresholdWarningStored: Boolean;
begin
  Result := Abs(FThresholdWarning - 60.0) > EPSILON;
end;

function TFluiProgressBar.IsThresholdDangerStored: Boolean;
begin
  Result := Abs(FThresholdDanger - 85.0) > EPSILON;
end;

procedure TFluiProgressBar.SetMin(const Value: Double);
begin
  if Abs(FMin - Value) > EPSILON then
  begin
    FMin := Value;
    if FMax < FMin then
      FMax := FMin;
    FPosition := ClampPosition(FPosition);
    FDisplayPosition := ClampPosition(FDisplayPosition);
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetMax(const Value: Double);
begin
  if Abs(FMax - Value) > EPSILON then
  begin
    FMax := Value;
    if FMin > FMax then
      FMin := FMax;
    FPosition := ClampPosition(FPosition);
    FDisplayPosition := ClampPosition(FDisplayPosition);
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetPosition(const Value: Double);
var
  LClamped: Double;
  LWasComplete: Boolean;
  LNowComplete: Boolean;
begin
  LClamped := ClampPosition(Value);
  if Abs(FPosition - LClamped) <= EPSILON then
    Exit;

  LWasComplete := (FMax > FMin) and (FPosition >= FMax - EPSILON);
  FPosition := LClamped;
  LNowComplete := (FMax > FMin) and (FPosition >= FMax - EPSILON);

  if (not FAnimateValue) or (csDesigning in ComponentState) or
     (csLoading in ComponentState) then
  begin
    FDisplayPosition := FPosition;
    FStartPosition := FPosition;
    FValueAnimating := False;
    UpdateTimerState;
    Invalidate;
  end
  else
  begin
    FStartPosition := FDisplayPosition;
    FAnimStartTick := GetTickCount;
    FValueAnimating := True;
    UpdateTimerState;
    Invalidate;
  end;

  if not (csLoading in ComponentState) then
  begin
    DoChange;
    if LNowComplete and (not LWasComplete) then
      DoComplete;
  end;
end;

procedure TFluiProgressBar.SetStyle(const Value: TFluiProgressStyle);
begin
  if FStyle <> Value then
  begin
    FStyle := Value;
    ClearHoveredSegment;
    SetLength(FSegmentRects, 0);
    UpdateTimerState;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetBarHeight(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 4, 64);
  if FBarHeight <> LClamped then
  begin
    FBarHeight := LClamped;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetStrokeWidth(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 2, 48);
  if FStrokeWidth <> LClamped then
  begin
    FStrokeWidth := LClamped;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetRounding(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := System.Math.Max(0, Value);
  if FRounding <> LClamped then
  begin
    FRounding := LClamped;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetStepCount(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 2, 24);
  if FStepCount <> LClamped then
  begin
    FStepCount := LClamped;
    ClearHoveredSegment;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetStepGap(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 2, 24);
  if FStepGap <> LClamped then
  begin
    FStepGap := LClamped;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetTrackColor(const Value: TColor);
begin
  if FTrackColor <> Value then
  begin
    FTrackColor := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetFillColor(const Value: TColor);
begin
  if FFillColor <> Value then
  begin
    FFillColor := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetFillColorEnd(const Value: TColor);
begin
  if FFillColorEnd <> Value then
  begin
    FFillColorEnd := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetUseGradient(const Value: Boolean);
begin
  if FUseGradient <> Value then
  begin
    FUseGradient := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetStriped(const Value: Boolean);
begin
  if FStriped <> Value then
  begin
    FStriped := Value;
    UpdateTimerState;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetAnimatedStripes(const Value: Boolean);
begin
  if FAnimatedStripes <> Value then
  begin
    FAnimatedStripes := Value;
    UpdateTimerState;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetShowShimmer(const Value: Boolean);
begin
  if FShowShimmer <> Value then
  begin
    FShowShimmer := Value;
    UpdateTimerState;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetShowNeedle(const Value: Boolean);
begin
  if FShowNeedle <> Value then
  begin
    FShowNeedle := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetShowTicks(const Value: Boolean);
begin
  if FShowTicks <> Value then
  begin
    FShowTicks := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetAutoThresholdColors(const Value: Boolean);
begin
  if FAutoThresholdColors <> Value then
  begin
    FAutoThresholdColors := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetThresholdWarning(const Value: Double);
var
  LClamped: Double;
begin
  LClamped := EnsureRange(Value, 0.0, 100.0);
  if Abs(FThresholdWarning - LClamped) > EPSILON then
  begin
    FThresholdWarning := LClamped;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetThresholdDanger(const Value: Double);
var
  LClamped: Double;
begin
  LClamped := EnsureRange(Value, 0.0, 100.0);
  if Abs(FThresholdDanger - LClamped) > EPSILON then
  begin
    FThresholdDanger := LClamped;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetColorSuccess(const Value: TColor);
begin
  if FColorSuccess <> Value then
  begin
    FColorSuccess := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetColorWarning(const Value: TColor);
begin
  if FColorWarning <> Value then
  begin
    FColorWarning := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetColorDanger(const Value: TColor);
begin
  if FColorDanger <> Value then
  begin
    FColorDanger := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetInvertThresholds(const Value: Boolean);
begin
  if FInvertThresholds <> Value then
  begin
    FInvertThresholds := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetTitle(const Value: string);
begin
  if FTitle <> Value then
  begin
    FTitle := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetStatusText(const Value: string);
begin
  if FStatusText <> Value then
  begin
    FStatusText := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetShowPercentage(const Value: Boolean);
begin
  if FShowPercentage <> Value then
  begin
    FShowPercentage := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetLabelPosition(const Value: TFluiProgressLabelPosition);
begin
  if FLabelPosition <> Value then
  begin
    FLabelPosition := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetPercentageDecimals(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 0, 2);
  if FPercentageDecimals <> LClamped then
  begin
    FPercentageDecimals := LClamped;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetSubtitleFont(const Value: TFont);
begin
  FSubtitleFont.Assign(Value);
end;

procedure TFluiProgressBar.SetValueFont(const Value: TFont);
begin
  FValueFont.Assign(Value);
end;

procedure TFluiProgressBar.SetAnimateValue(const Value: Boolean);
begin
  if FAnimateValue <> Value then
  begin
    FAnimateValue := Value;
    if not FAnimateValue then
    begin
      FValueAnimating := False;
      FDisplayPosition := FPosition;
      FStartPosition := FPosition;
      UpdateTimerState;
      Invalidate;
    end;
  end;
end;

procedure TFluiProgressBar.SetAnimationDuration(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 40, 2500);
  if FAnimationDuration <> LClamped then
    FAnimationDuration := LClamped;
end;

procedure TFluiProgressBar.SetIndeterminate(const Value: Boolean);
begin
  if FIndeterminate <> Value then
  begin
    FIndeterminate := Value;
    FIndeterminatePhase := 0.0;
    UpdateTimerState;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetUptimeBarCount(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 5, 90);
  if FUptimeBarCount <> LClamped then
  begin
    FUptimeBarCount := LClamped;
    ClearHoveredSegment;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetUptimeData(const Value: string);
begin
  if FUptimeData <> Value then
  begin
    FUptimeData := UpperCase(Value);
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SetUptimeNoDataColor(const Value: TColor);
begin
  if FUptimeNoDataColor <> Value then
  begin
    FUptimeNoDataColor := Value;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.SubFontChanged(Sender: TObject);
begin
  Invalidate;
end;

procedure TFluiProgressBar.EnsureAnimTimer;
begin
  if csDesigning in ComponentState then
    Exit;

  if FAnimTimer = nil then
  begin
    FAnimTimer := TTimer.Create(Self);
    FAnimTimer.Enabled := False;
    FAnimTimer.Interval := 16; // ~60fps
    FAnimTimer.OnTimer := AnimTimerTick;
  end;
end;

procedure TFluiProgressBar.UpdateTimerState;
var
  LNeedsTimer: Boolean;
begin
  if csDesigning in ComponentState then
  begin
    if Assigned(FAnimTimer) then
      FAnimTimer.Enabled := False;
    Exit;
  end;

  LNeedsTimer :=
    FValueAnimating or
    (FIndeterminate and (FStyle <> psUptimeBar)) or
    (FStriped and FAnimatedStripes and (FStyle in [psLinear, psSteps])) or
    (FShowShimmer and (FStyle in [psLinear, psSteps]));

  if LNeedsTimer then
  begin
    EnsureAnimTimer;
    if Assigned(FAnimTimer) and (not FAnimTimer.Enabled) then
    begin
      FLastTickCount := GetTickCount;
      FAnimTimer.Enabled := True;
    end;
  end
  else if Assigned(FAnimTimer) then
  begin
    FAnimTimer.Enabled := False;
  end;
end;

procedure TFluiProgressBar.AnimTimerTick(Sender: TObject);
var
  LNow: Cardinal;
  LDeltaSec: Single;
  LElapsed: Cardinal;
  LT: Single;
begin
  if csDesigning in ComponentState then
  begin
    if Assigned(FAnimTimer) then
      FAnimTimer.Enabled := False;
    Exit;
  end;

  LNow := GetTickCount;
  if FLastTickCount = 0 then
    LDeltaSec := 0.016
  else
    LDeltaSec := EnsureRange((LNow - FLastTickCount) / 1000.0, 0.001, 0.1);
  FLastTickCount := LNow;

  if FValueAnimating then
  begin
    LElapsed := LNow - FAnimStartTick;
    if (FAnimationDuration <= 0) or (LElapsed >= Cardinal(FAnimationDuration)) then
    begin
      FDisplayPosition := FPosition;
      FStartPosition := FPosition;
      FValueAnimating := False;
    end
    else
    begin
      LT := EaseOutCubic(LElapsed / FAnimationDuration);
      FDisplayPosition := FStartPosition + (FPosition - FStartPosition) * LT;
    end;
  end;

  if FIndeterminate then
  begin
    FIndeterminatePhase := FIndeterminatePhase + LDeltaSec * 0.62;
    if FIndeterminatePhase >= 1.0 then
      FIndeterminatePhase := FIndeterminatePhase - Int(FIndeterminatePhase);
  end;

  if FStriped and FAnimatedStripes then
  begin
    FStripeOffset := FStripeOffset + LDeltaSec * 36.0;
    if FStripeOffset >= 24.0 then
      FStripeOffset := FStripeOffset - 24.0;
  end;

  if FShowShimmer then
  begin
    FShimmerPhase := FShimmerPhase + LDeltaSec * 0.68;
    if FShimmerPhase >= 1.45 then
      FShimmerPhase := 0.0;
  end;

  UpdateTimerState;
  Invalidate;
end;

procedure TFluiProgressBar.StepBy(ADelta: Double);
begin
  Position := FPosition + ADelta;
end;

procedure TFluiProgressBar.Reset;
begin
  Position := FMin;
end;

procedure TFluiProgressBar.SetUptimeDay(AIndex: Integer; AStatus: Char);
var
  LData: string;
  LChar: Char;
begin
  if (AIndex < 0) or (AIndex >= FUptimeBarCount) then
    Exit;

  LChar := UpCase(AStatus);
  if not CharInSet(LChar, ['O', 'D', 'X', 'N']) then
    LChar := 'O';

  LData := FUptimeData;
  while Length(LData) < FUptimeBarCount do
    LData := LData + 'O';

  LData[AIndex + 1] := LChar;
  FUptimeData := LData;
  Invalidate;
end;

procedure TFluiProgressBar.GenerateSampleUptime(ADays: Integer);
var
  LCount: Integer;
  I: Integer;
  LBuf: string;
begin
  LCount := EnsureRange(ADays, 5, 90);
  FUptimeBarCount := LCount;
  SetLength(LBuf, LCount);
  for I := 1 to LCount do
    LBuf[I] := 'O';

  // Amostra realista de telemetria (~95% a 99% operacional)
  if LCount >= 8 then
    LBuf[System.Math.Max(1, Round(LCount * 0.24))] := 'N';
  if LCount >= 12 then
    LBuf[System.Math.Max(1, Round(LCount * 0.48))] := 'D';
  if LCount >= 20 then
    LBuf[System.Math.Max(1, Round(LCount * 0.67))] := 'X';
  if LCount >= 25 then
    LBuf[System.Math.Max(1, Round(LCount * 0.83))] := 'D';

  FUptimeData := LBuf;
  ClearHoveredSegment;
  Invalidate;
end;

function TFluiProgressBar.GetUptimeCharAt(AIndex: Integer): Char;
var
  LIdx: Integer;
begin
  LIdx := AIndex + 1;
  if (LIdx >= 1) and (LIdx <= Length(FUptimeData)) then
  begin
    Result := UpCase(FUptimeData[LIdx]);
    if not CharInSet(Result, ['O', 'D', 'X', 'N']) then
      Result := 'O';
  end
  else
    Result := 'O';
end;

function TFluiProgressBar.GetUptimePercentage: Double;
var
  I: Integer;
  LValidCount: Integer;
  LScore: Double;
  LCh: Char;
begin
  LValidCount := 0;
  LScore := 0.0;

  for I := 0 to FUptimeBarCount - 1 do
  begin
    LCh := GetUptimeCharAt(I);
    case LCh of
      'O':
        begin
          Inc(LValidCount);
          LScore := LScore + 1.0;
        end;
      'D':
        begin
          Inc(LValidCount);
          LScore := LScore + 0.5;
        end;
      'X':
        begin
          Inc(LValidCount);
        end;
    end;
  end;

  if LValidCount = 0 then
    Result := 100.0
  else
    Result := (LScore / LValidCount) * 100.0;
end;

function TFluiProgressBar.GetUptimeStatusName(ACh: Char): string;
begin
  case UpCase(ACh) of
    'O': Result := 'Operacional';
    'D': Result := 'Degradado';
    'X': Result := 'Indisponível';
    'N': Result := 'Sem dados';
  else
    Result := 'Operacional';
  end;
end;

function TFluiProgressBar.GetUptimeDayLabel(AIndex: Integer): string;
var
  LDaysAgo: Integer;
  LStatus: string;
begin
  LDaysAgo := (FUptimeBarCount - 1) - AIndex;
  LStatus := GetUptimeStatusName(GetUptimeCharAt(AIndex));
  if LDaysAgo = 0 then
    Result := Format('Hoje • %s', [LStatus])
  else if LDaysAgo = 1 then
    Result := Format('Ontem • %s', [LStatus])
  else
    Result := Format('Há %d dias (Dia %d) • %s', [LDaysAgo, AIndex + 1, LStatus]);
end;

function TFluiProgressBar.GetUptimeColorForChar(ACh: Char): TColor;
begin
  case UpCase(ACh) of
    'O': Result := FColorSuccess;
    'D': Result := FColorWarning;
    'X': Result := FColorDanger;
    'N': Result := FUptimeNoDataColor;
  else
    Result := FColorSuccess;
  end;
end;

function TFluiProgressBar.GetStepSegmentLabel(AIndex: Integer): string;
var
  LStepProgress: Single;
  LState: string;
begin
  LStepProgress := GetDisplayRatio * FStepCount;
  if AIndex + 1 <= Floor(LStepProgress + 0.0001) then
    LState := 'Concluída'
  else if AIndex = Floor(LStepProgress + 0.0001) then
    LState := 'Em andamento'
  else
    LState := 'Pendente';

  Result := Format('Etapa %d de %d • %s', [AIndex + 1, FStepCount, LState]);
end;

function TFluiProgressBar.ColorToGDIP(AColor: TColor; AAlpha: Byte): TGPColor;
var
  LRGB: COLORREF;
begin
  LRGB := ColorToRGB(AColor);
  Result := MakeColor(AAlpha, GetRValue(LRGB), GetGValue(LRGB), GetBValue(LRGB));
end;

function TFluiProgressBar.AdjustBrightness(AColor: TColor; ADelta: Integer): TColor;
var
  LRGB: COLORREF;
  LR, LG, LB: Byte;
begin
  LRGB := ColorToRGB(AColor);
  LR := ClampByte(GetRValue(LRGB) + ADelta);
  LG := ClampByte(GetGValue(LRGB) + ADelta);
  LB := ClampByte(GetBValue(LRGB) + ADelta);
  Result := RGB(LR, LG, LB);
end;

function TFluiProgressBar.ResolveActiveColor(APercent: Double): TColor;
var
  LLow, LHigh: Double;
begin
  if not FAutoThresholdColors then
  begin
    Result := FFillColor;
    Exit;
  end;

  LLow := System.Math.Min(FThresholdWarning, FThresholdDanger);
  LHigh := System.Math.Max(FThresholdWarning, FThresholdDanger);

  if not FInvertThresholds then
  begin
    if APercent >= LHigh then
      Result := FColorDanger
    else if APercent >= LLow then
      Result := FColorWarning
    else
      Result := FColorSuccess;
  end
  else
  begin
    if APercent < LLow then
      Result := FColorDanger
    else if APercent < LHigh then
      Result := FColorWarning
    else
      Result := FColorSuccess;
  end;
end;

function TFluiProgressBar.ResolveActiveEndColor(APercent: Double): TColor;
var
  LBase: TColor;
begin
  if not FAutoThresholdColors then
  begin
    Result := FFillColorEnd;
    Exit;
  end;

  LBase := ResolveActiveColor(APercent);
  Result := AdjustBrightness(LBase, 34);
end;

function TFluiProgressBar.CreateRoundedRectPath(const ARect: TGPRectF;
  ARadius: Single): TGPGraphicsPath;
var
  LRadius: Single;
  LDiam: Single;
  LRight: Single;
  LBottom: Single;
begin
  Result := TGPGraphicsPath.Create;
  if (ARect.Width <= 0.1) or (ARect.Height <= 0.1) then
    Exit;

  LRadius := System.Math.Max(0.0, System.Math.Min(ARadius, System.Math.Min(ARect.Width, ARect.Height) * 0.5));
  if LRadius <= 0.5 then
  begin
    Result.AddRectangle(ARect);
    Exit;
  end;

  LDiam := LRadius * 2.0;
  LRight := ARect.X + ARect.Width;
  LBottom := ARect.Y + ARect.Height;

  Result.AddArc(ARect.X, ARect.Y, LDiam, LDiam, 180.0, 90.0);
  Result.AddArc(LRight - LDiam, ARect.Y, LDiam, LDiam, 270.0, 90.0);
  Result.AddArc(LRight - LDiam, LBottom - LDiam, LDiam, LDiam, 0.0, 90.0);
  Result.AddArc(ARect.X, LBottom - LDiam, LDiam, LDiam, 90.0, 90.0);
  Result.CloseFigure;
end;

function TFluiProgressBar.CreateFontFamilySafe(const AFontName: string): TGPFontFamily;
begin
  Result := TGPFontFamily.Create(AFontName);
  if Result.GetLastStatus <> Ok then
  begin
    Result.Free;
    Result := TGPFontFamily.Create('Segoe UI');
    if Result.GetLastStatus <> Ok then
    begin
      Result.Free;
      Result := TGPFontFamily.GenericSansSerif.Clone;
    end;
  end;
end;

function TFluiProgressBar.GetGDIPlusFontStyle(AStyle: TFontStyles): Integer;
begin
  Result := FontStyleRegular;
  if fsBold in AStyle then
    Result := Result or FontStyleBold;
  if fsItalic in AStyle then
    Result := Result or FontStyleItalic;
  if fsUnderline in AStyle then
    Result := Result or FontStyleUnderline;
  if fsStrikeOut in AStyle then
    Result := Result or FontStyleStrikeout;
end;

function TFluiProgressBar.FormatPercentText(APercent: Double): string;
begin
  if FPercentageDecimals <= 0 then
    Result := Format('%d%%', [Round(APercent)])
  else
    Result := Format('%.*f%%', [FPercentageDecimals, APercent]);
end;

procedure TFluiProgressBar.DrawTextGP(AGraphics: TGPGraphics; const AText: string;
  AFont: TFont; const ARect: TGPRectF; AHAlign, AVAlign: TStringAlignment;
  AColorOverride: TColor; AUseColorOverride: Boolean; AOpacity: Single;
  AFontSizeOverride: Single);
var
  LFamily: TGPFontFamily;
  LGPFont: TGPFont;
  LFormat: TGPStringFormat;
  LBrush: TGPSolidBrush;
  LColor: TColor;
  LSize: Single;
begin
  if (AText = '') or (ARect.Width <= 1.0) or (ARect.Height <= 1.0) then
    Exit;

  if AUseColorOverride then
    LColor := AColorOverride
  else
    LColor := AFont.Color;

  if AFontSizeOverride > 0.0 then
    LSize := AFontSizeOverride
  else
    LSize := System.Math.Max(6.0, Abs(AFont.Size));

  LFamily := CreateFontFamilySafe(AFont.Name);
  try
    LGPFont := TGPFont.Create(LFamily, LSize, GetGDIPlusFontStyle(AFont.Style), UnitPoint);
    try
      LFormat := TGPStringFormat.Create;
      try
        LFormat.SetAlignment(AHAlign);
        LFormat.SetLineAlignment(AVAlign);
        LFormat.SetTrimming(StringTrimmingEllipsisCharacter);
        LFormat.SetFormatFlags(StringFormatFlagsNoWrap);

        LBrush := TGPSolidBrush.Create(ColorToGDIP(LColor, ClampByte(Round(255.0 * AOpacity))));
        try
          AGraphics.DrawString(AText, -1, LGPFont, ARect, LFormat, LBrush);
        finally
          LBrush.Free;
        end;
      finally
        LFormat.Free;
      end;
    finally
      LGPFont.Free;
    end;
  finally
    LFamily.Free;
  end;
end;

procedure TFluiProgressBar.DrawDiagonalStripes(AGraphics: TGPGraphics;
  const AClipPath: TGPGraphicsPath; const ABounds: TGPRectF; AOpacity: Single);
var
  LState: GraphicsState;
  LPen: TGPPen;
  LStep: Single;
  LX: Single;
  LStartX: Single;
  LEndX: Single;
  LHeight: Single;
begin
  if (ABounds.Width <= 1.0) or (ABounds.Height <= 1.0) then
    Exit;

  LState := AGraphics.Save;
  try
    AGraphics.SetClip(AClipPath, CombineModeIntersect);
    LStep := 16.0;
    LHeight := ABounds.Height + 6.0;
    LStartX := ABounds.X - LHeight - LStep + FStripeOffset;
    LEndX := ABounds.X + ABounds.Width + LHeight + LStep;

    LPen := TGPPen.Create(MakeColor(ClampByte(Round(58.0 * AOpacity)), 255, 255, 255), 5.5);
    try
      LX := LStartX;
      while LX < LEndX do
      begin
        AGraphics.DrawLine(LPen, LX, ABounds.Y + ABounds.Height + 3.0,
          LX + LHeight, ABounds.Y - 3.0);
        LX := LX + LStep;
      end;
    finally
      LPen.Free;
    end;
  finally
    AGraphics.Restore(LState);
  end;
end;

procedure TFluiProgressBar.DrawShimmerSweep(AGraphics: TGPGraphics;
  const AClipPath: TGPGraphicsPath; const ABounds: TGPRectF; AOpacity: Single);
var
  LState: GraphicsState;
  LBandWidth: Single;
  LBandX: Single;
  LShimmerRect: TGPRectF;
  LBrush: TGPLinearGradientBrush;
  LPeakAlpha: Byte;
begin
  if (ABounds.Width <= 2.0) or (ABounds.Height <= 1.0) then
    Exit;
  if FShimmerPhase > 1.05 then
    Exit;

  LState := AGraphics.Save;
  try
    AGraphics.SetClip(AClipPath, CombineModeIntersect);
    LBandWidth := System.Math.Max(42.0, ABounds.Width * 0.38);
    LBandX := ABounds.X - LBandWidth + (ABounds.Width + LBandWidth * 2.0) * EnsureRange(FShimmerPhase, 0.0, 1.0);
    LShimmerRect := MakeRect(LBandX, ABounds.Y, LBandWidth, ABounds.Height);
    LPeakAlpha := ClampByte(Round(128.0 * AOpacity));

    LBrush := TGPLinearGradientBrush.Create(
      LShimmerRect,
      MakeColor(0, 255, 255, 255),
      MakeColor(LPeakAlpha, 255, 255, 255),
      15.0,
      False
    );
    try
      LBrush.SetBlendTriangularShape(0.5, 1.0);
      AGraphics.FillRectangle(LBrush, LShimmerRect);
    finally
      LBrush.Free;
    end;
  finally
    AGraphics.Restore(LState);
  end;
end;

procedure TFluiProgressBar.DrawFilledBarRect(AGraphics: TGPGraphics;
  const ABarRect: TGPRectF; ARadius: Single; AStartColor, AEndColor: TColor;
  AOpacity: Single; AAllowEffects: Boolean);
var
  LPath: TGPGraphicsPath;
  LSolidBrush: TGPSolidBrush;
  LGradBrush: TGPLinearGradientBrush;
  LAlpha: Byte;
begin
  if (ABarRect.Width <= 0.5) or (ABarRect.Height <= 0.5) then
    Exit;

  LAlpha := ClampByte(Round(255.0 * AOpacity));
  LPath := CreateRoundedRectPath(ABarRect, ARadius);
  try
    if FUseGradient then
    begin
      LGradBrush := TGPLinearGradientBrush.Create(
        ABarRect,
        ColorToGDIP(AStartColor, LAlpha),
        ColorToGDIP(AEndColor, LAlpha),
        0.0,
        False
      );
      try
        AGraphics.FillPath(LGradBrush, LPath);
      finally
        LGradBrush.Free;
      end;
    end
    else
    begin
      LSolidBrush := TGPSolidBrush.Create(ColorToGDIP(AStartColor, LAlpha));
      try
        AGraphics.FillPath(LSolidBrush, LPath);
      finally
        LSolidBrush.Free;
      end;
    end;

    if AAllowEffects then
    begin
      if FStriped then
        DrawDiagonalStripes(AGraphics, LPath, ABarRect, AOpacity);
      if FShowShimmer then
        DrawShimmerSweep(AGraphics, LPath, ABarRect, AOpacity);
    end;
  finally
    LPath.Free;
  end;
end;

procedure TFluiProgressBar.PaintLinear(AGraphics: TGPGraphics; AOpacity: Single);
var
  LPadX: Single;
  LBarH: Single;
  LBarW: Single;
  LBarX: Single;
  LBarY: Single;
  LTrackRect: TGPRectF;
  LFillRect: TGPRectF;
  LTrackPath: TGPGraphicsPath;
  LTrackBrush: TGPSolidBrush;
  LClipState: GraphicsState;
  LRadius: Single;
  LRatio: Single;
  LDisplayPct: Double;
  LPctText: string;
  LActiveColor: TColor;
  LActiveEndColor: TColor;
  LHeaderH: Single;
  LFooterH: Single;
  LRightLabelW: Single;
  LTotalH: Single;
  LTopY: Single;
  LSegW: Single;
  LSegX: Single;
  LInsideTextColor: TColor;
begin
  LPadX := 2.0;
  LRatio := GetDisplayRatio;
  LDisplayPct := LRatio * 100.0;
  LActiveColor := ResolveActiveColor(LDisplayPct);
  LActiveEndColor := ResolveActiveEndColor(LDisplayPct);

  if FIndeterminate then
    LPctText := ''
  else if FShowPercentage then
    LPctText := FormatPercentText(LDisplayPct)
  else
    LPctText := '';

  LBarH := FBarHeight;
  if (FLabelPosition = plpInside) and (LPctText <> '') then
    LBarH := System.Math.Max(LBarH, 20.0);

  LHeaderH := 0.0;
  LFooterH := 0.0;
  LRightLabelW := 0.0;

  case FLabelPosition of
    plpTop:
      begin
        if (FTitle <> '') or (LPctText <> '') then
          LHeaderH := 20.0;
        if FStatusText <> '' then
          LFooterH := 18.0;
      end;
    plpBottom:
      begin
        if (FTitle <> '') or (FStatusText <> '') or (LPctText <> '') then
          LFooterH := 20.0;
      end;
    plpRight:
      begin
        if FTitle <> '' then
          LHeaderH := 19.0;
        if LPctText <> '' then
          LRightLabelW := 46.0;
        if FStatusText <> '' then
          LFooterH := 18.0;
      end;
    plpInside:
      begin
        if FTitle <> '' then
          LHeaderH := 19.0;
        if FStatusText <> '' then
          LFooterH := 18.0;
      end;
    plpNone:
      begin
        LHeaderH := 0.0;
        LFooterH := 0.0;
      end;
  end;

  LTotalH := LHeaderH + LBarH + LFooterH;
  LTopY := System.Math.Max(2.0, (ClientHeight - LTotalH) * 0.5);

  LBarX := LPadX;
  LBarW := System.Math.Max(12.0, ClientWidth - LPadX * 2.0 - LRightLabelW);
  LBarY := LTopY + LHeaderH;

  // Header
  if LHeaderH > 0.0 then
  begin
    if FTitle <> '' then
      DrawTextGP(AGraphics, FTitle, Font,
        MakeRect(LPadX, LTopY, System.Math.Max(10.0, ClientWidth - LPadX * 2.0 - 54.0), LHeaderH - 2.0),
        StringAlignmentNear, StringAlignmentCenter, clNone, False, AOpacity);

    if (FLabelPosition = plpTop) and (LPctText <> '') then
      DrawTextGP(AGraphics, LPctText, Font,
        MakeRect(ClientWidth - LPadX - 64.0, LTopY, 64.0, LHeaderH - 2.0),
        StringAlignmentFar, StringAlignmentCenter, FLUI_ZINC_700, True, AOpacity);
  end;

  // Track
  LTrackRect := MakeRect(LBarX, LBarY, LBarW, LBarH);
  LRadius := System.Math.Min(FRounding, LBarH * 0.5);
  LTrackPath := CreateRoundedRectPath(LTrackRect, LRadius);
  try
    LTrackBrush := TGPSolidBrush.Create(ColorToGDIP(FTrackColor, ClampByte(Round(255.0 * AOpacity))));
    try
      AGraphics.FillPath(LTrackBrush, LTrackPath);
    finally
      LTrackBrush.Free;
    end;

    // Clipped fill inside track
    LClipState := AGraphics.Save;
    try
      AGraphics.SetClip(LTrackPath, CombineModeIntersect);
      if FIndeterminate then
      begin
        LSegW := System.Math.Max(24.0, LBarW * (0.28 + 0.10 * Sin(FIndeterminatePhase * Pi * 2.0)));
        LSegX := LBarX - LSegW + (LBarW + LSegW) * FIndeterminatePhase;
        LFillRect := MakeRect(LSegX, LBarY, LSegW, LBarH);
        DrawFilledBarRect(AGraphics, LFillRect, LRadius, LActiveColor, LActiveEndColor, AOpacity, False);
      end
      else if LRatio > 0.0005 then
      begin
        LFillRect := MakeRect(LBarX, LBarY, System.Math.Max(LBarH * 0.4, LBarW * LRatio), LBarH);
        DrawFilledBarRect(AGraphics, LFillRect, LRadius, LActiveColor, LActiveEndColor, AOpacity, True);
      end;
    finally
      AGraphics.Restore(LClipState);
    end;
  finally
    LTrackPath.Free;
  end;

  // Right percentage
  if (FLabelPosition = plpRight) and (LPctText <> '') then
  begin
    DrawTextGP(AGraphics, LPctText, Font,
      MakeRect(LBarX + LBarW + 6.0, LBarY - 4.0, LRightLabelW - 6.0, LBarH + 8.0),
      StringAlignmentFar, StringAlignmentCenter, FLUI_ZINC_700, True, AOpacity);
  end;

  // Inside percentage
  if (FLabelPosition = plpInside) and (LPctText <> '') then
  begin
    if LRatio >= 0.52 then
      LInsideTextColor := clWhite
    else
      LInsideTextColor := FLUI_ZINC_900;
    DrawTextGP(AGraphics, LPctText, Font, LTrackRect,
      StringAlignmentCenter, StringAlignmentCenter, LInsideTextColor, True, AOpacity,
      EnsureRange(LBarH * 0.48, 7.5, 11.0));
  end;

  // Footer
  if LFooterH > 0.0 then
  begin
    if FLabelPosition = plpBottom then
    begin
      if FTitle <> '' then
        DrawTextGP(AGraphics, FTitle, Font,
          MakeRect(LPadX, LBarY + LBarH + 3.0, System.Math.Max(10.0, ClientWidth - LPadX * 2.0 - 54.0), LFooterH - 2.0),
          StringAlignmentNear, StringAlignmentCenter, clNone, False, AOpacity)
      else if FStatusText <> '' then
        DrawTextGP(AGraphics, FStatusText, FSubtitleFont,
          MakeRect(LPadX, LBarY + LBarH + 3.0, System.Math.Max(10.0, ClientWidth - LPadX * 2.0 - 54.0), LFooterH - 2.0),
          StringAlignmentNear, StringAlignmentCenter, clNone, False, AOpacity);

      if LPctText <> '' then
        DrawTextGP(AGraphics, LPctText, Font,
          MakeRect(ClientWidth - LPadX - 64.0, LBarY + LBarH + 3.0, 64.0, LFooterH - 2.0),
          StringAlignmentFar, StringAlignmentCenter, FLUI_ZINC_700, True, AOpacity);
    end
    else if FStatusText <> '' then
    begin
      DrawTextGP(AGraphics, FStatusText, FSubtitleFont,
        MakeRect(LPadX, LBarY + LBarH + 3.0, ClientWidth - LPadX * 2.0, LFooterH - 2.0),
        StringAlignmentNear, StringAlignmentCenter, clNone, False, AOpacity);
    end;
  end;
end;

procedure TFluiProgressBar.PaintCircular(AGraphics: TGPGraphics; AOpacity: Single);
var
  LFooterH: Single;
  LAvailW: Single;
  LAvailH: Single;
  LStroke: Single;
  LDiam: Single;
  LArcRect: TGPRectF;
  LTrackPen: TGPPen;
  LFillPen: TGPPen;
  LGradBrush: TGPLinearGradientBrush;
  LRatio: Single;
  LDisplayPct: Double;
  LActiveColor: TColor;
  LActiveEndColor: TColor;
  LAlpha: Byte;
  LStartAngle: Single;
  LSweepAngle: Single;
  LInnerRect: TGPRectF;
  LCenterSub: string;
  LValSize: Single;
  LPctText: string;
begin
  LRatio := GetDisplayRatio;
  LDisplayPct := LRatio * 100.0;
  LActiveColor := ResolveActiveColor(LDisplayPct);
  LActiveEndColor := ResolveActiveEndColor(LDisplayPct);
  LAlpha := ClampByte(Round(255.0 * AOpacity));

  if (FTitle <> '') and (FStatusText <> '') and (ClientHeight >= 110) then
    LFooterH := 20.0
  else
    LFooterH := 0.0;

  LAvailW := System.Math.Max(24.0, ClientWidth - 8.0);
  LAvailH := System.Math.Max(24.0, ClientHeight - LFooterH - 8.0);
  LDiam := System.Math.Min(LAvailW, LAvailH);
  LStroke := System.Math.Min(FStrokeWidth, LDiam * 0.28);
  LDiam := System.Math.Max(12.0, LDiam - LStroke);

  LArcRect := MakeRect(
    (ClientWidth - LDiam) * 0.5,
    4.0 + (LAvailH - LDiam) * 0.5,
    LDiam,
    LDiam
  );

  // Track ring
  LTrackPen := TGPPen.Create(ColorToGDIP(FTrackColor, LAlpha), LStroke);
  try
    AGraphics.DrawEllipse(LTrackPen, LArcRect);
  finally
    LTrackPen.Free;
  end;

  // Progress arc
  if FIndeterminate then
  begin
    LStartAngle := -90.0 + FIndeterminatePhase * 360.0;
    LSweepAngle := 78.0 + 36.0 * Sin(FIndeterminatePhase * Pi * 2.0);
  end
  else
  begin
    LStartAngle := -90.0;
    LSweepAngle := 360.0 * LRatio;
  end;

  if LSweepAngle > 0.4 then
  begin
    if FUseGradient then
    begin
      LGradBrush := TGPLinearGradientBrush.Create(
        MakeRect(LArcRect.X - LStroke, LArcRect.Y - LStroke,
          LArcRect.Width + LStroke * 2.0, LArcRect.Height + LStroke * 2.0),
        ColorToGDIP(LActiveColor, LAlpha),
        ColorToGDIP(LActiveEndColor, LAlpha),
        45.0,
        False
      );
      try
        LFillPen := TGPPen.Create(LGradBrush, LStroke);
        try
          LFillPen.SetStartCap(LineCapRound);
          LFillPen.SetEndCap(LineCapRound);
          AGraphics.DrawArc(LFillPen, LArcRect, LStartAngle, LSweepAngle);
        finally
          LFillPen.Free;
        end;
      finally
        LGradBrush.Free;
      end;
    end
    else
    begin
      LFillPen := TGPPen.Create(ColorToGDIP(LActiveColor, LAlpha), LStroke);
      try
        LFillPen.SetStartCap(LineCapRound);
        LFillPen.SetEndCap(LineCapRound);
        AGraphics.DrawArc(LFillPen, LArcRect, LStartAngle, LSweepAngle);
      finally
        LFillPen.Free;
      end;
    end;
  end;

  // Center text
  LInnerRect := MakeRect(
    LArcRect.X + LStroke * 0.65,
    LArcRect.Y + LStroke * 0.65,
    System.Math.Max(10.0, LArcRect.Width - LStroke * 1.3),
    System.Math.Max(10.0, LArcRect.Height - LStroke * 1.3)
  );

  if FStatusText <> '' then
    LCenterSub := FStatusText
  else
    LCenterSub := FTitle;

  if FIndeterminate then
    LPctText := '...'
  else if FShowPercentage then
    LPctText := FormatPercentText(LDisplayPct)
  else
    LPctText := '';

  LValSize := System.Math.Min(Abs(FValueFont.Size), EnsureRange(LDiam * 0.21, 9.0, 26.0));

  if (LPctText <> '') and (LCenterSub <> '') and (LDiam >= 64.0) then
  begin
    DrawTextGP(AGraphics, LPctText, FValueFont,
      MakeRect(LInnerRect.X, LInnerRect.Y + LInnerRect.Height * 0.16,
        LInnerRect.Width, LInnerRect.Height * 0.44),
      StringAlignmentCenter, StringAlignmentFar, clNone, False, AOpacity, LValSize);
    DrawTextGP(AGraphics, LCenterSub, FSubtitleFont,
      MakeRect(LInnerRect.X, LInnerRect.Y + LInnerRect.Height * 0.60,
        LInnerRect.Width, LInnerRect.Height * 0.28),
      StringAlignmentCenter, StringAlignmentNear, clNone, False, AOpacity,
      System.Math.Min(Abs(FSubtitleFont.Size), EnsureRange(LDiam * 0.10, 7.0, 10.0)));
  end
  else if LPctText <> '' then
  begin
    DrawTextGP(AGraphics, LPctText, FValueFont, LInnerRect,
      StringAlignmentCenter, StringAlignmentCenter, clNone, False, AOpacity, LValSize);
  end
  else if LCenterSub <> '' then
  begin
    DrawTextGP(AGraphics, LCenterSub, FSubtitleFont, LInnerRect,
      StringAlignmentCenter, StringAlignmentCenter, clNone, False, AOpacity);
  end;

  if LFooterH > 0.0 then
  begin
    DrawTextGP(AGraphics, FTitle, Font,
      MakeRect(4.0, ClientHeight - LFooterH, ClientWidth - 8.0, LFooterH - 2.0),
      StringAlignmentCenter, StringAlignmentCenter, clNone, False, AOpacity);
  end;
end;

procedure TFluiProgressBar.PaintSemiCircle(AGraphics: TGPGraphics; AOpacity: Single);
var
  LFooterH: Single;
  LAvailW: Single;
  LAvailH: Single;
  LStroke: Single;
  LDiam: Single;
  LArcRect: TGPRectF;
  LTrackPen: TGPPen;
  LFillPen: TGPPen;
  LGradBrush: TGPLinearGradientBrush;
  LRatio: Single;
  LDisplayPct: Double;
  LActiveColor: TColor;
  LActiveEndColor: TColor;
  LAlpha: Byte;
  LStartAngle: Single;
  LSweepAngle: Single;
  LPctText: string;
  LCenterSub: string;
  LValSize: Single;
  LBaseY: Single;
  LCenterX: Single;
begin
  LRatio := GetDisplayRatio;
  LDisplayPct := LRatio * 100.0;
  LActiveColor := ResolveActiveColor(LDisplayPct);
  LActiveEndColor := ResolveActiveEndColor(LDisplayPct);
  LAlpha := ClampByte(Round(255.0 * AOpacity));

  if (FTitle <> '') and (FStatusText <> '') and (ClientHeight >= 96) then
    LFooterH := 20.0
  else
    LFooterH := 0.0;

  LAvailW := System.Math.Max(40.0, ClientWidth - 16.0);
  LAvailH := System.Math.Max(28.0, ClientHeight - LFooterH - 14.0);
  LDiam := System.Math.Min(LAvailW, LAvailH * 2.0);
  LStroke := System.Math.Min(FStrokeWidth, LDiam * 0.22);
  LDiam := System.Math.Max(24.0, LDiam - LStroke);

  LArcRect := MakeRect(
    (ClientWidth - LDiam) * 0.5,
    6.0 + (LAvailH - (LDiam * 0.5 + LStroke * 0.5)) * 0.5 + LStroke * 0.25,
    LDiam,
    LDiam
  );

  // Track 180 deg
  LTrackPen := TGPPen.Create(ColorToGDIP(FTrackColor, LAlpha), LStroke);
  try
    LTrackPen.SetStartCap(LineCapRound);
    LTrackPen.SetEndCap(LineCapRound);
    AGraphics.DrawArc(LTrackPen, LArcRect, 180.0, 180.0);
  finally
    LTrackPen.Free;
  end;

  if FIndeterminate then
  begin
    LSweepAngle := 52.0;
    LStartAngle := 180.0 + (180.0 - LSweepAngle) * (0.5 - 0.5 * Cos(FIndeterminatePhase * Pi * 2.0));
  end
  else
  begin
    LStartAngle := 180.0;
    LSweepAngle := 180.0 * LRatio;
  end;

  if LSweepAngle > 0.4 then
  begin
    if FUseGradient then
    begin
      LGradBrush := TGPLinearGradientBrush.Create(
        MakeRect(LArcRect.X - LStroke, LArcRect.Y - LStroke,
          LArcRect.Width + LStroke * 2.0, LArcRect.Height * 0.5 + LStroke * 2.0),
        ColorToGDIP(LActiveColor, LAlpha),
        ColorToGDIP(LActiveEndColor, LAlpha),
        0.0,
        False
      );
      try
        LFillPen := TGPPen.Create(LGradBrush, LStroke);
        try
          LFillPen.SetStartCap(LineCapRound);
          LFillPen.SetEndCap(LineCapRound);
          AGraphics.DrawArc(LFillPen, LArcRect, LStartAngle, LSweepAngle);
        finally
          LFillPen.Free;
        end;
      finally
        LGradBrush.Free;
      end;
    end
    else
    begin
      LFillPen := TGPPen.Create(ColorToGDIP(LActiveColor, LAlpha), LStroke);
      try
        LFillPen.SetStartCap(LineCapRound);
        LFillPen.SetEndCap(LineCapRound);
        AGraphics.DrawArc(LFillPen, LArcRect, LStartAngle, LSweepAngle);
      finally
        LFillPen.Free;
      end;
    end;
  end;

  LCenterX := LArcRect.X + LDiam * 0.5;
  LBaseY := LArcRect.Y + LDiam * 0.5;

  if FStatusText <> '' then
    LCenterSub := FStatusText
  else
    LCenterSub := FTitle;

  if FIndeterminate then
    LPctText := '...'
  else if FShowPercentage then
    LPctText := FormatPercentText(LDisplayPct)
  else
    LPctText := '';

  LValSize := System.Math.Min(Abs(FValueFont.Size), EnsureRange(LDiam * 0.17, 10.0, 24.0));

  if (LPctText <> '') and (LCenterSub <> '') then
  begin
    DrawTextGP(AGraphics, LPctText, FValueFont,
      MakeRect(LCenterX - LDiam * 0.38, LBaseY - LDiam * 0.34, LDiam * 0.76, LDiam * 0.22),
      StringAlignmentCenter, StringAlignmentFar, clNone, False, AOpacity, LValSize);
    DrawTextGP(AGraphics, LCenterSub, FSubtitleFont,
      MakeRect(LCenterX - LDiam * 0.40, LBaseY - LDiam * 0.12, LDiam * 0.80, 18.0),
      StringAlignmentCenter, StringAlignmentNear, clNone, False, AOpacity,
      System.Math.Min(Abs(FSubtitleFont.Size), EnsureRange(LDiam * 0.08, 7.5, 10.0)));
  end
  else if LPctText <> '' then
  begin
    DrawTextGP(AGraphics, LPctText, FValueFont,
      MakeRect(LCenterX - LDiam * 0.38, LBaseY - LDiam * 0.28, LDiam * 0.76, LDiam * 0.28),
      StringAlignmentCenter, StringAlignmentCenter, clNone, False, AOpacity, LValSize);
  end;

  if LFooterH > 0.0 then
  begin
    DrawTextGP(AGraphics, FTitle, Font,
      MakeRect(4.0, ClientHeight - LFooterH, ClientWidth - 8.0, LFooterH - 2.0),
      StringAlignmentCenter, StringAlignmentCenter, clNone, False, AOpacity);
  end;
end;

procedure TFluiProgressBar.PaintArcGauge(AGraphics: TGPGraphics; AOpacity: Single);
const
  GAUGE_START = 135.0;
  GAUGE_SWEEP = 270.0;
var
  LFooterH: Single;
  LAvailW: Single;
  LAvailH: Single;
  LStroke: Single;
  LDiam: Single;
  LArcRect: TGPRectF;
  LCenterX: Single;
  LCenterY: Single;
  LRadius: Single;
  LRatio: Single;
  LDisplayPct: Double;
  LActiveColor: TColor;
  LActiveEndColor: TColor;
  LAlpha: Byte;
  LTrackPen: TGPPen;
  LZonePen: TGPPen;
  LFillPen: TGPPen;
  LGradBrush: TGPLinearGradientBrush;
  LTickPen: TGPPen;
  LNeedleBrush: TGPSolidBrush;
  LHubBrush: TGPSolidBrush;
  LNeedlePath: TGPGraphicsPath;
  LLowPct: Double;
  LHighPct: Double;
  LZone1Color: TColor;
  LZone2Color: TColor;
  LZone3Color: TColor;
  I: Integer;
  LAngleRad: Single;
  LInnerR: Single;
  LOuterR: Single;
  LStartAngle: Single;
  LSweepAngle: Single;
  LNeedleAngle: Single;
  LTipX, LTipY: Single;
  LBaseL_X, LBaseL_Y: Single;
  LBaseR_X, LBaseR_Y: Single;
  LPts: array[0..2] of TGPPointF;
  LPctText: string;
  LCenterSub: string;
  LValSize: Single;
  LValTopY: Single;
begin
  LRatio := GetDisplayRatio;
  LDisplayPct := LRatio * 100.0;
  LActiveColor := ResolveActiveColor(LDisplayPct);
  LActiveEndColor := ResolveActiveEndColor(LDisplayPct);
  LAlpha := ClampByte(Round(255.0 * AOpacity));

  if (FTitle <> '') and (FStatusText <> '') and (ClientHeight >= 112) then
    LFooterH := 20.0
  else
    LFooterH := 0.0;

  LAvailW := System.Math.Max(36.0, ClientWidth - 10.0);
  LAvailH := System.Math.Max(36.0, ClientHeight - LFooterH - 8.0);
  LDiam := System.Math.Min(LAvailW, LAvailH);
  LStroke := System.Math.Min(FStrokeWidth, LDiam * 0.22);
  LDiam := System.Math.Max(24.0, LDiam - LStroke - 4.0);

  LArcRect := MakeRect(
    (ClientWidth - LDiam) * 0.5,
    4.0 + (LAvailH - LDiam) * 0.5,
    LDiam,
    LDiam
  );
  LCenterX := LArcRect.X + LDiam * 0.5;
  LCenterY := LArcRect.Y + LDiam * 0.5;
  LRadius := LDiam * 0.5;

  // Base 270 deg track
  LTrackPen := TGPPen.Create(ColorToGDIP(FTrackColor, LAlpha), LStroke);
  try
    LTrackPen.SetStartCap(LineCapRound);
    LTrackPen.SetEndCap(LineCapRound);
    AGraphics.DrawArc(LTrackPen, LArcRect, GAUGE_START, GAUGE_SWEEP);
  finally
    LTrackPen.Free;
  end;

  // Optional subtle threshold color zones along track
  if FAutoThresholdColors then
  begin
    LLowPct := EnsureRange(System.Math.Min(FThresholdWarning, FThresholdDanger), 5.0, 90.0);
    LHighPct := EnsureRange(System.Math.Max(FThresholdWarning, FThresholdDanger), LLowPct + 5.0, 95.0);

    if not FInvertThresholds then
    begin
      LZone1Color := FColorSuccess;
      LZone2Color := FColorWarning;
      LZone3Color := FColorDanger;
    end
    else
    begin
      LZone1Color := FColorDanger;
      LZone2Color := FColorWarning;
      LZone3Color := FColorSuccess;
    end;

    LZonePen := TGPPen.Create(ColorToGDIP(LZone1Color, ClampByte(Round(55.0 * AOpacity))), LStroke);
    try
      LZonePen.SetStartCap(LineCapRound);
      LZonePen.SetEndCap(LineCapFlat);
      AGraphics.DrawArc(LZonePen, LArcRect, GAUGE_START, GAUGE_SWEEP * (LLowPct / 100.0));

      LZonePen.SetColor(ColorToGDIP(LZone2Color, ClampByte(Round(55.0 * AOpacity))));
      LZonePen.SetStartCap(LineCapFlat);
      LZonePen.SetEndCap(LineCapFlat);
      AGraphics.DrawArc(LZonePen, LArcRect, GAUGE_START + GAUGE_SWEEP * (LLowPct / 100.0),
        GAUGE_SWEEP * ((LHighPct - LLowPct) / 100.0));

      LZonePen.SetColor(ColorToGDIP(LZone3Color, ClampByte(Round(55.0 * AOpacity))));
      LZonePen.SetStartCap(LineCapFlat);
      LZonePen.SetEndCap(LineCapRound);
      AGraphics.DrawArc(LZonePen, LArcRect, GAUGE_START + GAUGE_SWEEP * (LHighPct / 100.0),
        GAUGE_SWEEP * ((100.0 - LHighPct) / 100.0));
    finally
      LZonePen.Free;
    end;
  end;

  // Subtle radial tick marks inside the arc
  if FShowTicks and (LDiam >= 64.0) then
  begin
    LTickPen := TGPPen.Create(ColorToGDIP(FLUI_ZINC_300, ClampByte(Round(210.0 * AOpacity))), 1.3);
    try
      LTickPen.SetStartCap(LineCapRound);
      LTickPen.SetEndCap(LineCapRound);
      for I := 0 to 10 do
      begin
        LAngleRad := (GAUGE_START + (GAUGE_SWEEP * (I / 10.0))) * DEG_TO_RAD;
        LOuterR := LRadius - LStroke * 0.5 - 3.5;
        if (I mod 5) = 0 then
          LInnerR := LOuterR - 6.0
        else
          LInnerR := LOuterR - 3.5;

        if LInnerR > 6.0 then
          AGraphics.DrawLine(LTickPen,
            LCenterX + Cos(LAngleRad) * LInnerR,
            LCenterY + Sin(LAngleRad) * LInnerR,
            LCenterX + Cos(LAngleRad) * LOuterR,
            LCenterY + Sin(LAngleRad) * LOuterR);
      end;
    finally
      LTickPen.Free;
    end;
  end;

  // Value arc
  if FIndeterminate then
  begin
    LSweepAngle := 72.0;
    LStartAngle := GAUGE_START + (GAUGE_SWEEP - LSweepAngle) * (0.5 - 0.5 * Cos(FIndeterminatePhase * Pi * 2.0));
  end
  else
  begin
    LStartAngle := GAUGE_START;
    LSweepAngle := GAUGE_SWEEP * LRatio;
  end;

  if LSweepAngle > 0.4 then
  begin
    if FUseGradient then
    begin
      LGradBrush := TGPLinearGradientBrush.Create(
        MakeRect(LArcRect.X - LStroke, LArcRect.Y - LStroke,
          LArcRect.Width + LStroke * 2.0, LArcRect.Height + LStroke * 2.0),
        ColorToGDIP(LActiveColor, LAlpha),
        ColorToGDIP(LActiveEndColor, LAlpha),
        0.0,
        False
      );
      try
        LFillPen := TGPPen.Create(LGradBrush, LStroke);
        try
          LFillPen.SetStartCap(LineCapRound);
          LFillPen.SetEndCap(LineCapRound);
          AGraphics.DrawArc(LFillPen, LArcRect, LStartAngle, LSweepAngle);
        finally
          LFillPen.Free;
        end;
      finally
        LGradBrush.Free;
      end;
    end
    else
    begin
      LFillPen := TGPPen.Create(ColorToGDIP(LActiveColor, LAlpha), LStroke);
      try
        LFillPen.SetStartCap(LineCapRound);
        LFillPen.SetEndCap(LineCapRound);
        AGraphics.DrawArc(LFillPen, LArcRect, LStartAngle, LSweepAngle);
      finally
        LFillPen.Free;
      end;
    end;
  end;

  // Optional needle indicator
  if FShowNeedle and (LDiam >= 54.0) then
  begin
    if FIndeterminate then
      LNeedleAngle := (LStartAngle + LSweepAngle * 0.5) * DEG_TO_RAD
    else
      LNeedleAngle := (GAUGE_START + GAUGE_SWEEP * LRatio) * DEG_TO_RAD;

    LOuterR := System.Math.Max(10.0, LRadius - LStroke * 0.65 - 6.0);
    LTipX := LCenterX + Cos(LNeedleAngle) * LOuterR;
    LTipY := LCenterY + Sin(LNeedleAngle) * LOuterR;
    LBaseL_X := LCenterX + Cos(LNeedleAngle + Pi * 0.5) * 3.0;
    LBaseL_Y := LCenterY + Sin(LNeedleAngle + Pi * 0.5) * 3.0;
    LBaseR_X := LCenterX + Cos(LNeedleAngle - Pi * 0.5) * 3.0;
    LBaseR_Y := LCenterY + Sin(LNeedleAngle - Pi * 0.5) * 3.0;

    LPts[0] := MakePoint(LTipX, LTipY);
    LPts[1] := MakePoint(LBaseL_X, LBaseL_Y);
    LPts[2] := MakePoint(LBaseR_X, LBaseR_Y);

    LNeedlePath := TGPGraphicsPath.Create;
    try
      LNeedlePath.AddPolygon(PGPPointF(@LPts[0]), 3);
      LNeedleBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_900, LAlpha));
      try
        AGraphics.FillPath(LNeedleBrush, LNeedlePath);
      finally
        LNeedleBrush.Free;
      end;
    finally
      LNeedlePath.Free;
    end;

    LHubBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_900, LAlpha));
    try
      AGraphics.FillEllipse(LHubBrush, LCenterX - 5.0, LCenterY - 5.0, 10.0, 10.0);
    finally
      LHubBrush.Free;
    end;

    LHubBrush := TGPSolidBrush.Create(ColorToGDIP(clWhite, LAlpha));
    try
      AGraphics.FillEllipse(LHubBrush, LCenterX - 2.2, LCenterY - 2.2, 4.4, 4.4);
    finally
      LHubBrush.Free;
    end;
  end;

  // Score / Percentage & Subtitle
  if FStatusText <> '' then
    LCenterSub := FStatusText
  else
    LCenterSub := FTitle;

  if FIndeterminate then
    LPctText := '...'
  else if FShowPercentage then
    LPctText := FormatPercentText(LDisplayPct)
  else
    LPctText := '';

  LValSize := System.Math.Min(Abs(FValueFont.Size), EnsureRange(LDiam * 0.19, 9.5, 22.0));
  if FShowNeedle then
  begin
    LValSize := System.Math.Max(9.0, LValSize * 0.84);
    LValTopY := LCenterY + LRadius * 0.15;
  end
  else
    LValTopY := LCenterY - LRadius * 0.28;

  if (LPctText <> '') and (LCenterSub <> '') then
  begin
    DrawTextGP(AGraphics, LPctText, FValueFont,
      MakeRect(LCenterX - LRadius * 0.72, LValTopY, LRadius * 1.44, LRadius * 0.38),
      StringAlignmentCenter, StringAlignmentCenter, clNone, False, AOpacity, LValSize);
    DrawTextGP(AGraphics, LCenterSub, FSubtitleFont,
      MakeRect(LCenterX - LRadius * 0.76, LValTopY + LRadius * 0.36, LRadius * 1.52, 16.0),
      StringAlignmentCenter, StringAlignmentNear, clNone, False, AOpacity,
      System.Math.Min(Abs(FSubtitleFont.Size), EnsureRange(LDiam * 0.085, 7.0, 9.5)));
  end
  else if LPctText <> '' then
  begin
    DrawTextGP(AGraphics, LPctText, FValueFont,
      MakeRect(LCenterX - LRadius * 0.72, LValTopY, LRadius * 1.44, LRadius * 0.46),
      StringAlignmentCenter, StringAlignmentCenter, clNone, False, AOpacity, LValSize);
  end;

  if LFooterH > 0.0 then
  begin
    DrawTextGP(AGraphics, FTitle, Font,
      MakeRect(4.0, ClientHeight - LFooterH, ClientWidth - 8.0, LFooterH - 2.0),
      StringAlignmentCenter, StringAlignmentCenter, clNone, False, AOpacity);
  end;
end;

procedure TFluiProgressBar.PaintSteps(AGraphics: TGPGraphics; AOpacity: Single);
var
  LPadX: Single;
  LBarH: Single;
  LHeaderH: Single;
  LFooterH: Single;
  LTotalH: Single;
  LTopY: Single;
  LBarY: Single;
  LAvailW: Single;
  LSegW: Single;
  LRadius: Single;
  LRatio: Single;
  LDisplayPct: Double;
  LStepProgress: Single;
  LCompletedSteps: Integer;
  LActiveIdx: Integer;
  LActiveColor: TColor;
  LActiveEndColor: TColor;
  LAlpha: Byte;
  I: Integer;
  LSegRect: TGPRectF;
  LTrackPath: TGPGraphicsPath;
  LTrackBrush: TGPSolidBrush;
  LBorderPen: TGPPen;
  LClipState: GraphicsState;
  LPartialRatio: Single;
  LFillRect: TGPRectF;
  LRightText: string;
  LIndetIdx: Integer;
begin
  LPadX := 2.0;
  LRatio := GetDisplayRatio;
  LDisplayPct := LRatio * 100.0;
  LStepProgress := LRatio * FStepCount;
  LCompletedSteps := EnsureRange(Floor(LStepProgress + 0.0001), 0, FStepCount);
  if LCompletedSteps < FStepCount then
    LActiveIdx := LCompletedSteps
  else
    LActiveIdx := -1;

  LActiveColor := ResolveActiveColor(LDisplayPct);
  LActiveEndColor := ResolveActiveEndColor(LDisplayPct);
  LAlpha := ClampByte(Round(255.0 * AOpacity));

  LBarH := FBarHeight;
  LHeaderH := 0.0;
  LFooterH := 0.0;

  if FLabelPosition <> plpNone then
  begin
    LHeaderH := 20.0;
    if FStatusText <> '' then
      LFooterH := 18.0;
  end;

  LTotalH := LHeaderH + LBarH + LFooterH;
  LTopY := System.Math.Max(2.0, (ClientHeight - LTotalH) * 0.5);
  LBarY := LTopY + LHeaderH;

  if LHeaderH > 0.0 then
  begin
    if FTitle <> '' then
      DrawTextGP(AGraphics, FTitle, Font,
        MakeRect(LPadX, LTopY, System.Math.Max(10.0, ClientWidth - LPadX * 2.0 - 110.0), LHeaderH - 2.0),
        StringAlignmentNear, StringAlignmentCenter, clNone, False, AOpacity);

    if FIndeterminate then
      LRightText := 'Processando...'
    else if FShowPercentage then
      LRightText := Format('Etapa %d de %d • %s', [System.Math.Min(FStepCount, LCompletedSteps + Ord(LCompletedSteps < FStepCount)),
        FStepCount, FormatPercentText(LDisplayPct)])
    else
      LRightText := Format('Etapa %d de %d', [LCompletedSteps, FStepCount]);

    DrawTextGP(AGraphics, LRightText, Font,
      MakeRect(LPadX, LTopY, ClientWidth - LPadX * 2.0, LHeaderH - 2.0),
      StringAlignmentFar, StringAlignmentCenter, FLUI_ZINC_700, True, AOpacity);
  end;

  LAvailW := System.Math.Max(20.0, ClientWidth - LPadX * 2.0);
  LSegW := System.Math.Max(6.0, (LAvailW - (FStepCount - 1) * FStepGap) / FStepCount);
  LRadius := System.Math.Min(FRounding, LBarH * 0.5);
  LIndetIdx := Floor(FIndeterminatePhase * FStepCount) mod FStepCount;

  SetLength(FSegmentRects, FStepCount);

  for I := 0 to FStepCount - 1 do
  begin
    LSegRect := MakeRect(LPadX + I * (LSegW + FStepGap), LBarY, LSegW, LBarH);
    FSegmentRects[I] := LSegRect;

    if I = FHoveredSegment then
    begin
      LSegRect.Y := LSegRect.Y - 1.5;
      LSegRect.Height := LSegRect.Height + 3.0;
    end;

    LTrackPath := CreateRoundedRectPath(LSegRect, LRadius);
    try
      // Base track
      LTrackBrush := TGPSolidBrush.Create(ColorToGDIP(FTrackColor, LAlpha));
      try
        AGraphics.FillPath(LTrackBrush, LTrackPath);
      finally
        LTrackBrush.Free;
      end;

      if FIndeterminate then
      begin
        if (I = LIndetIdx) or (I = ((LIndetIdx + FStepCount - 1) mod FStepCount)) then
        begin
          if I = LIndetIdx then
            DrawFilledBarRect(AGraphics, LSegRect, LRadius, LActiveColor, LActiveEndColor, AOpacity, False)
          else
            DrawFilledBarRect(AGraphics, LSegRect, LRadius, LActiveColor, LActiveEndColor, AOpacity * 0.42, False);
        end;
      end
      else if I < LCompletedSteps then
      begin
        // Completed segment
        DrawFilledBarRect(AGraphics, LSegRect, LRadius, LActiveColor, LActiveEndColor, AOpacity, True);
      end
      else if I = LActiveIdx then
      begin
        // Active segment: subtle accent tint + partial fill if between steps
        LPartialRatio := EnsureRange(LStepProgress - LCompletedSteps, 0.0, 1.0);
        LTrackBrush := TGPSolidBrush.Create(ColorToGDIP(LActiveColor, ClampByte(Round(38.0 * AOpacity))));
        try
          AGraphics.FillPath(LTrackBrush, LTrackPath);
        finally
          LTrackBrush.Free;
        end;

        if LPartialRatio > 0.01 then
        begin
          LClipState := AGraphics.Save;
          try
            AGraphics.SetClip(LTrackPath, CombineModeIntersect);
            LFillRect := MakeRect(LSegRect.X, LSegRect.Y, LSegRect.Width * LPartialRatio, LSegRect.Height);
            DrawFilledBarRect(AGraphics, LFillRect, LRadius, LActiveColor, LActiveEndColor, AOpacity, True);
          finally
            AGraphics.Restore(LClipState);
          end;
        end;

        LBorderPen := TGPPen.Create(ColorToGDIP(LActiveColor, ClampByte(Round(175.0 * AOpacity))), 1.2);
        try
          AGraphics.DrawPath(LBorderPen, LTrackPath);
        finally
          LBorderPen.Free;
        end;
      end;
    finally
      LTrackPath.Free;
    end;
  end;

  if (LFooterH > 0.0) and (FStatusText <> '') then
  begin
    DrawTextGP(AGraphics, FStatusText, FSubtitleFont,
      MakeRect(LPadX, LBarY + LBarH + 3.0, ClientWidth - LPadX * 2.0, LFooterH - 2.0),
      StringAlignmentNear, StringAlignmentCenter, clNone, False, AOpacity);
  end;
end;

procedure TFluiProgressBar.PaintUptimeBar(AGraphics: TGPGraphics; AOpacity: Single);
var
  LPadX: Single;
  LHeaderH: Single;
  LFooterH: Single;
  LStripH: Single;
  LStripY: Single;
  LTopY: Single;
  LTotalH: Single;
  LAvailW: Single;
  LGap: Single;
  LBarW: Single;
  LRadius: Single;
  I: Integer;
  LCh: Char;
  LBarColor: TColor;
  LBarRect: TGPRectF;
  LBarPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LHoverPen: TGPPen;
  LAlpha: Byte;
  LUptimePct: Double;
  LUptimeStr: string;
  LUptimeColor: TColor;
  LCenterFooter: string;
begin
  LPadX := 2.0;
  LAlpha := ClampByte(Round(255.0 * AOpacity));

  LHeaderH := 20.0;
  LFooterH := 18.0;
  LStripH := EnsureRange(ClientHeight - LHeaderH - LFooterH - 8.0, 18.0, 44.0);
  LTotalH := LHeaderH + LStripH + LFooterH + 4.0;
  LTopY := System.Math.Max(2.0, (ClientHeight - LTotalH) * 0.5);
  LStripY := LTopY + LHeaderH + 2.0;

  LUptimePct := GetUptimePercentage;
  if LUptimePct >= 98.0 then
    LUptimeColor := FColorSuccess
  else if LUptimePct >= 90.0 then
    LUptimeColor := FColorWarning
  else
    LUptimeColor := FColorDanger;

  LUptimeStr := Format('%.1f%% operacional', [LUptimePct]);

  // Header
  if FTitle <> '' then
    DrawTextGP(AGraphics, FTitle, Font,
      MakeRect(LPadX, LTopY, System.Math.Max(10.0, ClientWidth - LPadX * 2.0 - 130.0), LHeaderH - 2.0),
      StringAlignmentNear, StringAlignmentCenter, clNone, False, AOpacity);

  if FShowPercentage then
    DrawTextGP(AGraphics, LUptimeStr, Font,
      MakeRect(ClientWidth - LPadX - 140.0, LTopY, 140.0, LHeaderH - 2.0),
      StringAlignmentFar, StringAlignmentCenter, LUptimeColor, True, AOpacity);

  // Bars
  LAvailW := System.Math.Max(20.0, ClientWidth - LPadX * 2.0);
  if FUptimeBarCount > 50 then
    LGap := 2.0
  else
    LGap := 3.0;
  LBarW := System.Math.Max(2.5, (LAvailW - (FUptimeBarCount - 1) * LGap) / FUptimeBarCount);
  LRadius := System.Math.Min(3.0, LBarW * 0.45);

  SetLength(FSegmentRects, FUptimeBarCount);

  for I := 0 to FUptimeBarCount - 1 do
  begin
    LCh := GetUptimeCharAt(I);
    LBarColor := GetUptimeColorForChar(LCh);
    LBarRect := MakeRect(LPadX + I * (LBarW + LGap), LStripY + 2.0, LBarW, LStripH - 4.0);
    FSegmentRects[I] := MakeRect(LBarRect.X - LGap * 0.5, LStripY, LBarW + LGap, LStripH);

    if I = FHoveredSegment then
    begin
      LBarRect.Y := LStripY - 1.0;
      LBarRect.Height := LStripH + 2.0;
      LBarColor := AdjustBrightness(LBarColor, 18);
    end;

    LBarPath := CreateRoundedRectPath(LBarRect, LRadius);
    try
      LBrush := TGPSolidBrush.Create(ColorToGDIP(LBarColor, LAlpha));
      try
        AGraphics.FillPath(LBrush, LBarPath);
      finally
        LBrush.Free;
      end;

      if I = FHoveredSegment then
      begin
        LHoverPen := TGPPen.Create(ColorToGDIP(FLUI_ZINC_900, ClampByte(Round(170.0 * AOpacity))), 1.2);
        try
          AGraphics.DrawPath(LHoverPen, LBarPath);
        finally
          LHoverPen.Free;
        end;
      end;
    finally
      LBarPath.Free;
    end;
  end;

  // Footer timeline
  DrawTextGP(AGraphics, Format('%d dias atrás', [FUptimeBarCount]), FSubtitleFont,
    MakeRect(LPadX, LStripY + LStripH + 2.0, 90.0, LFooterH - 2.0),
    StringAlignmentNear, StringAlignmentCenter, clNone, False, AOpacity);

  if (FHoveredSegment >= 0) and (FHoveredSegment < FUptimeBarCount) then
    LCenterFooter := GetUptimeDayLabel(FHoveredSegment)
  else if FStatusText <> '' then
    LCenterFooter := FStatusText
  else
    LCenterFooter := 'Passe o mouse nas barras para inspecionar';

  DrawTextGP(AGraphics, LCenterFooter, FSubtitleFont,
    MakeRect(LPadX + 86.0, LStripY + LStripH + 2.0, System.Math.Max(10.0, ClientWidth - LPadX * 2.0 - 134.0), LFooterH - 2.0),
    StringAlignmentCenter, StringAlignmentCenter,
    FLUI_ZINC_900, (FHoveredSegment >= 0), AOpacity);

  DrawTextGP(AGraphics, 'Hoje', FSubtitleFont,
    MakeRect(ClientWidth - LPadX - 46.0, LStripY + LStripH + 2.0, 46.0, LFooterH - 2.0),
    StringAlignmentFar, StringAlignmentCenter, clNone, False, AOpacity);
end;

procedure TFluiProgressBar.Paint;
var
  LBuffer: TBitmap;
  LGraphics: TGPGraphics;
  LOpacity: Single;
begin
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;

  LBuffer := TBitmap.Create;
  try
    LBuffer.PixelFormat := pf32bit;
    LBuffer.SetSize(ClientWidth, ClientHeight);

    LBuffer.Canvas.Brush.Style := bsSolid;
    LBuffer.Canvas.Brush.Color := Color;
    LBuffer.Canvas.FillRect(ClientRect);

    LGraphics := TGPGraphics.Create(LBuffer.Canvas.Handle);
    try
      LGraphics.SetSmoothingMode(SmoothingModeAntiAlias);
      LGraphics.SetPixelOffsetMode(PixelOffsetModeHighQuality);
      LGraphics.SetTextRenderingHint(TextRenderingHintAntiAliasGridFit);

      if Enabled then
        LOpacity := 1.0
      else
        LOpacity := 0.48;

      case FStyle of
        psLinear:     PaintLinear(LGraphics, LOpacity);
        psCircular:   PaintCircular(LGraphics, LOpacity);
        psSemiCircle: PaintSemiCircle(LGraphics, LOpacity);
        psArcGauge:   PaintArcGauge(LGraphics, LOpacity);
        psSteps:      PaintSteps(LGraphics, LOpacity);
        psUptimeBar:  PaintUptimeBar(LGraphics, LOpacity);
      end;
    finally
      LGraphics.Free;
    end;

    Canvas.Draw(0, 0, LBuffer);
  finally
    LBuffer.Free;
  end;
end;

procedure TFluiProgressBar.Resize;
begin
  inherited Resize;
  Invalidate;
end;

procedure TFluiProgressBar.UpdateHoveredSegment(AX, AY: Integer);
var
  I: Integer;
  LFound: Integer;
  LLabel: string;
begin
  if not (FStyle in [psUptimeBar, psSteps]) then
  begin
    ClearHoveredSegment;
    Exit;
  end;

  LFound := -1;
  for I := Low(FSegmentRects) to High(FSegmentRects) do
  begin
    if PointInGPRectF(AX, AY, FSegmentRects[I]) then
    begin
      LFound := I;
      Break;
    end;
  end;

  if LFound <> FHoveredSegment then
  begin
    FHoveredSegment := LFound;
    if FHoveredSegment >= 0 then
    begin
      if FStyle = psUptimeBar then
        LLabel := GetUptimeDayLabel(FHoveredSegment)
      else
        LLabel := GetStepSegmentLabel(FHoveredSegment);

      if not FSettingInternalHint then
      begin
        FSettingInternalHint := True;
        try
          Hint := LLabel;
        finally
          FSettingInternalHint := False;
        end;
      end;
      DoSegmentHover(FHoveredSegment, LLabel);
    end
    else
    begin
      if not FSettingInternalHint then
      begin
        FSettingInternalHint := True;
        try
          Hint := FBaseHint;
        finally
          FSettingInternalHint := False;
        end;
      end;
      DoSegmentHover(-1, '');
    end;
    Invalidate;
  end;
end;

procedure TFluiProgressBar.ClearHoveredSegment;
begin
  if FHoveredSegment <> -1 then
  begin
    FHoveredSegment := -1;
    if not FSettingInternalHint then
    begin
      FSettingInternalHint := True;
      try
        Hint := FBaseHint;
      finally
        FSettingInternalHint := False;
      end;
    end;
    DoSegmentHover(-1, '');
    Invalidate;
  end;
end;

procedure TFluiProgressBar.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  UpdateHoveredSegment(X, Y);
end;

procedure TFluiProgressBar.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  ClearHoveredSegment;
end;

procedure TFluiProgressBar.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFluiProgressBar.CMFontChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFluiProgressBar.CMHintShow(var Message: TCMHintShow);
begin
  inherited;
  if (FHoveredSegment >= 0) and (FStyle = psUptimeBar) then
    Message.HintInfo^.HintStr := GetUptimeDayLabel(FHoveredSegment)
  else if (FHoveredSegment >= 0) and (FStyle = psSteps) then
    Message.HintInfo^.HintStr := GetStepSegmentLabel(FHoveredSegment);
end;

procedure TFluiProgressBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TFluiProgressBar.DoChange;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TFluiProgressBar.DoComplete;
begin
  if Assigned(FOnComplete) then
    FOnComplete(Self);
end;

procedure TFluiProgressBar.DoSegmentHover(AIndex: Integer; const AStatusLabel: string);
begin
  if Assigned(FOnSegmentHover) then
    FOnSegmentHover(Self, AIndex, AStatusLabel);
end;

procedure Register;
begin
  RegisterComponents('FLUI', [TFluiProgressBar]);
end;

end.
