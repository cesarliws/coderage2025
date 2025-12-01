object MainForm: TMainForm
  Left = 0
  Top = 0
  Caption = 'CodeRage 2025 - From TThread Complexity to PPL Mastery'
  ClientHeight = 511
  ClientWidth = 1035
  Color = clBtnFace
  Constraints.MinHeight = 550
  Constraints.MinWidth = 900
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  RoundedCorners = rcOn
  WindowState = wsMaximized
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object ButtonsPanel: TPanel
    Left = 0
    Top = 0
    Width = 1035
    Height = 41
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object QuantityLabel: TLabel
      Left = 579
      Top = 13
      Width = 46
      Height = 15
      Caption = 'Quantity'
    end
    object StartTThreadButton: TButton
      AlignWithMargins = True
      Left = 5
      Top = 13
      Width = 150
      Height = 25
      Caption = 'Start Thread'
      TabOrder = 0
      OnClick = StartTThreadButtonClick
    end
    object CancelButton: TButton
      Left = 473
      Top = 9
      Width = 100
      Height = 25
      Caption = 'Cancel'
      TabOrder = 3
      OnClick = CancelButtonClick
    end
    object QuantitySpinEdit: TSpinEdit
      Left = 647
      Top = 10
      Width = 51
      Height = 24
      MaxValue = 0
      MinValue = 0
      TabOrder = 4
      Value = 32
    end
    object StartTaskButton: TButton
      AlignWithMargins = True
      Left = 161
      Top = 9
      Width = 150
      Height = 25
      Caption = 'Start Task'
      TabOrder = 1
      OnClick = StartTaskButtonClick
    end
    object StartParallelForButton: TButton
      AlignWithMargins = True
      Left = 317
      Top = 9
      Width = 150
      Height = 25
      Caption = 'Start ParallelFor'
      TabOrder = 2
      OnClick = StartParallelForButtonClick
    end
    object SimulateLatencyCheckBox: TCheckBox
      Left = 704
      Top = 13
      Width = 114
      Height = 17
      Caption = 'Simulate Latency'
      Checked = True
      State = cbChecked
      TabOrder = 5
    end
    object FixCardFontCheckBox: TCheckBox
      Left = 824
      Top = 13
      Width = 169
      Height = 17
      Caption = 'Card Fonts Auto Size'
      TabOrder = 6
      Visible = False
    end
  end
  object ScrollBox: TScrollBox
    AlignWithMargins = True
    Left = 3
    Top = 44
    Width = 1029
    Height = 433
    HorzScrollBar.Smooth = True
    HorzScrollBar.Visible = False
    VertScrollBar.Smooth = True
    Align = alClient
    BevelInner = bvLowered
    BevelOuter = bvRaised
    TabOrder = 1
    UseWheelForScrolling = True
    object FlowLayoutResults: TFlowPanel
      Left = 0
      Top = 0
      Width = 1025
      Height = 429
      Align = alClient
      BevelOuter = bvNone
      DoubleBuffered = True
      FlowStyle = fsLeftRightBottomTop
      FullRepaint = False
      ParentDoubleBuffered = False
      TabOrder = 0
    end
  end
  object ProgressBar: TProgressBar
    AlignWithMargins = True
    Left = 3
    Top = 483
    Width = 1029
    Height = 25
    Align = alBottom
    TabOrder = 2
  end
end
