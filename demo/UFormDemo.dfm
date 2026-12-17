object FormDemo: TFormDemo
  Left = 0
  Top = 0
  Caption = 'FluiProgressBar4D - Demonstra'#231#227'o Interativa'
  ClientHeight = 770
  ClientWidth = 1000
  Color = clWhite
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 1775640
  Font.Height = -12
  Font.Name = 'Google Sans'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 15
  object imgFlui: TImage
    Left = 20
    Top = 10
    Width = 174
    Height = 76
    Center = True
    Proportional = True
  end
  object lbTitleSettings: TLabel
    Left = 204
    Top = 30
    Width = 220
    Height = 30
    Caption = 'Configura'#231#245'es | Props'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 1775640
    Font.Height = -21
    Font.Name = 'Google Sans'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object pnlPreviewContainer: TPanel
    Left = 440
    Top = 0
    Width = 560
    Height = 770
    Align = alRight
    BevelOuter = bvNone
    Color = 16316664
    ParentBackground = False
    TabOrder = 0
    object pnlHeroCard: TPanel
      Left = 20
      Top = 16
      Width = 520
      Height = 236
      BevelKind = bkFlat
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 0
      object lbPreviewTitle: TLabel
        Left = 18
        Top = 12
        Width = 340
        Height = 20
        Caption = 'Pr'#233'-visualiza'#231#227'o ao Vivo (TFluiProgressBar)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 1775640
        Font.Height = -14
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object lbPreviewHint: TLabel
        Left = 18
        Top = 34
        Width = 484
        Height = 15
        Caption = 'Altere o estilo, progresso, efeitos ou clique em Simular Upload para testar.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 8024433
        Font.Height = -11
        Font.Name = 'Google Sans'
        Font.Style = []
        ParentFont = False
      end
      object lbEventStatus: TLabel
        Left = 18
        Top = 208
        Width = 484
        Height = 18
        AutoSize = False
        Caption = 'Status: pronto '#8226' ajuste os controles '#224' esquerda ou inspecione as barras abaixo.'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 15426341
        Font.Height = -11
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
      end
    end
    object pnlLinearCard: TPanel
      Left = 20
      Top = 264
      Width = 520
      Height = 248
      BevelKind = bkFlat
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 1
      object lbLinearCardTitle: TLabel
        Left = 18
        Top = 12
        Width = 380
        Height = 20
        Caption = 'Variantes Lineares '#8226' Shimmer, Listras, Etapas e Indeterminado'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 1775640
        Font.Height = -13
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
      end
    end
    object pnlDashboardCard: TPanel
      Left = 20
      Top = 524
      Width = 520
      Height = 232
      BevelKind = bkFlat
      BevelOuter = bvNone
      Color = clWhite
      ParentBackground = False
      TabOrder = 2
      object lbDashboardCardTitle: TLabel
        Left = 18
        Top = 12
        Width = 420
        Height = 20
        Caption = 'M'#233'tricas de Dashboard '#8226' Anel, Semic'#237'rculo, Medidor 270'#176' e Uptime'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 1775640
        Font.Height = -13
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
      end
    end
  end
  object ScrollBox1: TScrollBox
    Left = 0
    Top = 92
    Width = 438
    Height = 678
    Anchors = [akLeft, akTop, akBottom]
    BevelInner = bvNone
    BevelOuter = bvNone
    BorderStyle = bsNone
    Color = clWhite
    ParentColor = False
    TabOrder = 1
    object gbBasic: TGroupBox
      Left = 14
      Top = 6
      Width = 398
      Height = 262
      Caption = ' Estilo, Valor e Dimens'#245'es '
      TabOrder = 0
      object lbStyle: TLabel
        Left = 14
        Top = 24
        Width = 104
        Height = 15
        Caption = 'Estilo (Style):'
      end
      object lbPosition: TLabel
        Left = 14
        Top = 76
        Width = 154
        Height = 15
        Caption = 'Progresso (Position): 65%'
      end
      object lbThickness: TLabel
        Left = 14
        Top = 132
        Width = 136
        Height = 15
        Caption = 'Espessura: 10 px'
      end
      object lbRounding: TLabel
        Left = 208
        Top = 132
        Width = 140
        Height = 15
        Caption = 'Arredondamento: 12 px'
      end
      object lbStepCount: TLabel
        Left = 14
        Top = 190
        Width = 144
        Height = 15
        Caption = 'Etapas (StepCount): 5'
      end
      object cbbStyle: TComboBox
        Left = 14
        Top = 42
        Width = 224
        Height = 23
        Style = csDropDownList
        TabOrder = 0
        OnChange = cbbStyleChange
        Items.Strings = (
          'psLinear (Barra Linear)'
          'psCircular (Anel 360'#176')'
          'psSemiCircle (Semic'#237'rculo 180'#176')'
          'psArcGauge (Medidor 270'#176')'
          'psSteps (Etapas Segmentadas)'
          'psUptimeBar (Barra de Uptime)')
      end
      object btnSimulateUpload: TButton
        Left = 248
        Top = 40
        Width = 134
        Height = 27
        Caption = 'Simular Upload'
        TabOrder = 1
        OnClick = btnSimulateUploadClick
      end
      object tbarPosition: TTrackBar
        Left = 10
        Top = 94
        Width = 376
        Height = 30
        Frequency = 10
        Max = 100
        Min = 0
        Position = 65
        TabOrder = 2
        OnChange = tbarPositionChange
      end
      object tbarThickness: TTrackBar
        Left = 10
        Top = 150
        Width = 184
        Height = 30
        Frequency = 4
        Max = 32
        Min = 4
        Position = 10
        TabOrder = 3
        OnChange = LiveConfigChange
      end
      object tbarRounding: TTrackBar
        Left = 204
        Top = 150
        Width = 182
        Height = 30
        Frequency = 4
        Max = 24
        Min = 0
        Position = 12
        TabOrder = 4
        OnChange = LiveConfigChange
      end
      object tbarStepCount: TTrackBar
        Left = 10
        Top = 208
        Width = 376
        Height = 30
        Frequency = 1
        Max = 10
        Min = 2
        Position = 5
        TabOrder = 5
        OnChange = LiveConfigChange
      end
    end
    object gbEffects: TGroupBox
      Left = 14
      Top = 276
      Width = 398
      Height = 136
      Caption = ' Anima'#231#227'o e Efeitos Visuais '
      TabOrder = 1
      object chkIndeterminate: TCheckBox
        Left = 14
        Top = 24
        Width = 166
        Height = 17
        Caption = 'Indeterminado (Loop)'
        TabOrder = 0
        OnClick = LiveConfigChange
      end
      object chkAnimateValue: TCheckBox
        Left = 208
        Top = 24
        Width = 170
        Height = 17
        Caption = 'Animar Valor (Ease-Out)'
        Checked = True
        State = cbChecked
        TabOrder = 1
        OnClick = LiveConfigChange
      end
      object chkStriped: TCheckBox
        Left = 14
        Top = 50
        Width = 166
        Height = 17
        Caption = 'Listras Diagonais (Striped)'
        TabOrder = 2
        OnClick = LiveConfigChange
      end
      object chkAnimatedStripes: TCheckBox
        Left = 208
        Top = 50
        Width = 170
        Height = 17
        Caption = 'Animar Listras'
        TabOrder = 3
        OnClick = LiveConfigChange
      end
      object chkShowShimmer: TCheckBox
        Left = 14
        Top = 76
        Width = 186
        Height = 17
        Caption = 'Brilho Deslizante (Shimmer)'
        TabOrder = 4
        OnClick = LiveConfigChange
      end
      object chkUseGradient: TCheckBox
        Left = 208
        Top = 76
        Width = 170
        Height = 17
        Caption = 'Gradiente Linear'
        TabOrder = 5
        OnClick = LiveConfigChange
      end
      object chkAutoThreshold: TCheckBox
        Left = 14
        Top = 102
        Width = 184
        Height = 17
        Caption = 'Cores Autom'#225'ticas por Limite'
        TabOrder = 6
        OnClick = LiveConfigChange
      end
      object chkShowNeedle: TCheckBox
        Left = 208
        Top = 102
        Width = 170
        Height = 17
        Caption = 'Ponteiro (ArcGauge)'
        TabOrder = 7
        OnClick = LiveConfigChange
      end
    end
    object gbLabels: TGroupBox
      Left = 14
      Top = 420
      Width = 398
      Height = 174
      Caption = ' R'#243'tulos e Textos '
      TabOrder = 2
      object lbLabelPos: TLabel
        Left = 208
        Top = 22
        Width = 114
        Height = 15
        Caption = 'Posi'#231#227'o do R'#243'tulo:'
      end
      object lbTitleProp: TLabel
        Left = 14
        Top = 68
        Width = 90
        Height = 15
        Caption = 'T'#237'tulo (Title):'
      end
      object lbStatusProp: TLabel
        Left = 14
        Top = 118
        Width = 136
        Height = 15
        Caption = 'Texto de Status (StatusText):'
      end
      object chkShowPercentage: TCheckBox
        Left = 14
        Top = 38
        Width = 172
        Height = 17
        Caption = 'Exibir Percentual (%)'
        Checked = True
        State = cbChecked
        TabOrder = 0
        OnClick = LiveConfigChange
      end
      object cbbLabelPos: TComboBox
        Left = 208
        Top = 38
        Width = 174
        Height = 23
        Style = csDropDownList
        TabOrder = 1
        OnChange = LiveConfigChange
        Items.Strings = (
          'plpTop (Acima)'
          'plpRight ('#192' Direita)'
          'plpInside (Interno)'
          'plpBottom (Abaixo)'
          'plpNone (Oculto)')
      end
      object edtTitle: TEdit
        Left = 14
        Top = 86
        Width = 368
        Height = 23
        TabOrder = 2
        Text = 'Sincroniza'#231#227'o de Arquivos na Nuvem'
        OnChange = LiveConfigChange
      end
      object edtStatusText: TEdit
        Left = 14
        Top = 136
        Width = 368
        Height = 23
        TabOrder = 3
        Text = '42,5 MB de 65,0 MB transferidos'
        OnChange = LiveConfigChange
      end
    end
    object gbColors: TGroupBox
      Left = 14
      Top = 602
      Width = 398
      Height = 142
      Caption = ' Cores do Componente '
      TabOrder = 3
      object lbTrackColor: TLabel
        Left = 14
        Top = 24
        Width = 136
        Height = 15
        Caption = 'Trilho (TrackColor):'
      end
      object lbFillColor: TLabel
        Left = 208
        Top = 24
        Width = 148
        Height = 15
        Caption = 'Preenchimento (FillColor):'
      end
      object lbFillColorEnd: TLabel
        Left = 14
        Top = 78
        Width = 186
        Height = 15
        Caption = 'Gradiente Final (FillColorEnd):'
      end
      object cbTrackColor: TColorBox
        Left = 14
        Top = 42
        Width = 178
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 0
        OnChange = ColorConfigChange
      end
      object cbFillColor: TColorBox
        Left = 208
        Top = 42
        Width = 174
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 1
        OnChange = ColorConfigChange
      end
      object cbFillColorEnd: TColorBox
        Left = 14
        Top = 96
        Width = 178
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 2
        OnChange = ColorConfigChange
      end
      object btnSampleUptime: TButton
        Left = 208
        Top = 94
        Width = 174
        Height = 27
        Caption = 'Gerar Uptime de Exemplo'
        TabOrder = 3
        OnClick = btnSampleUptimeClick
      end
    end
  end
end
