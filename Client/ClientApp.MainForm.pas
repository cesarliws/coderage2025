unit ClientApp.MainForm;

interface

uses
  System.Classes,
  System.Generics.Collections,
  System.Math,
  System.SysUtils,
  System.UITypes,
  System.Variants,
  Vcl.ComCtrls,
  Vcl.Controls,
  Vcl.Dialogs,
  Vcl.ExtCtrls,
  Vcl.Forms,
  Vcl.Graphics,
  Vcl.Samples.Spin,
  Vcl.StdCtrls,
  Vcl.Themes,
  ClientApp.Card.Widget,
  ClientApp.UserModel,
  ClientApp.Result,
  ClientApp.Pipeline.Interfaces;

type
  TMainForm = class(TForm)
    ButtonsPanel: TPanel;
    CancelButton: TButton;
    FixCardFontCheckBox: TCheckBox;
    FlowLayoutResults: TFlowPanel;
    ProgressBar: TProgressBar;
    QuantityLabel: TLabel;
    QuantitySpinEdit: TSpinEdit;
    ScrollBox: TScrollBox;
    SimulateLatencyCheckBox: TCheckBox;
    StartParallelForButton: TButton;
    StartTaskButton: TButton;
    StartTThreadButton: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure StartParallelForButtonClick(Sender: TObject);
    procedure StartTaskButtonClick(Sender: TObject);
    procedure StartTThreadButtonClick(Sender: TObject);
    procedure CancelButtonClick(Sender: TObject);
  private
    FCardMap: TDictionary<Integer, TPanel>;
    FCurrentPipeline: IPipelineStrategy;
    FFontSize: Integer;
    FIsCancelling: Boolean;
    FIsDestroying: Boolean;
    FStartTime: TDateTime;

    function CanStartPipeline: Boolean;
    function CanStartThreadStrategy(const StrategyClass: TPipelineStrategyClass): Boolean;
    function CreateNewCards(Count: Integer): TArray<Integer>;

    procedure ClearResults;
    procedure ConfigControls;
    procedure PipelineCompleted;
    procedure SetUIState(IsRunning: Boolean);
    procedure StartPipeline(const StrategyClass: TPipelineStrategyClass);
    procedure UpdateCardStatus(Id: Integer; Status: TPipelineStatus; Data: TObject);
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses
  System.DateUtils,
  System.TypInfo,
  System.Threading,
  ClientApp.Client.Service,
  ClientApp.ParallelFor.Strategy,
  ClientApp.Task.Strategy,
  ClientApp.Thread.Strategy,
  ClientApp.Utils;

{ TMainForm }

procedure TMainForm.FormCreate(Sender: TObject);
begin
  FIsDestroying := False;
  FCardMap := TDictionary<Integer, TPanel>.Create;
  ConfigControls;
  SetUIState(False);
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  FIsDestroying := True;
  if Assigned(FCurrentPipeline) then
    FCurrentPipeline.Cancel;
  FCurrentPipeline := nil;
  FCardMap.Free;
end;

procedure TMainForm.ConfigControls;
begin
  StartTThreadButton.Caption := 'Execute with TThread';
  StartTaskButton.Caption := 'Execute with Task';
  StartParallelForButton.Caption := 'Execute with Parallel.For';
  CancelButton.Caption := 'Cancel';
  QuantityLabel.Caption := 'Requests:';
end;

procedure TMainForm.SetUIState(IsRunning: Boolean);
begin
  StartTThreadButton.Enabled := not IsRunning;
  StartTaskButton.Enabled := not IsRunning;
  StartParallelForButton.Enabled := not IsRunning;
  QuantitySpinEdit.Enabled := not IsRunning;
  SimulateLatencyCheckBox.Enabled := not IsRunning;
  FixCardFontCheckBox.Enabled := not IsRunning;
  CancelButton.Enabled := IsRunning;

  if IsRunning then
  begin
    CancelButton.SetFocus;
    ProcessControlMessages(CancelButton);
  end;
end;

function TMainForm.CanStartPipeline: Boolean;
begin
  Result := not Assigned(FCurrentPipeline);
end;

procedure TMainForm.ClearResults;
begin
  FlowLayoutResults.Visible := False;
  try
    FIsCancelling := False;
    ProgressBar.Position := 0;
    ProgressBar.Refresh;
    FCardMap.Clear;
    while FlowLayoutResults.ControlCount > 0 do
      FlowLayoutResults.Controls[0].Free;

    FlowLayoutResults.Align := alTop;
    FlowLayoutResults.Height := FlowLayoutResults.Parent.ClientHeight;
    FlowLayoutResults.AutoSize := True;
  finally
    FlowLayoutResults.Visible := True;
  end;
  Application.ProcessMessages;
end;

function TMainForm.CanStartThreadStrategy(const StrategyClass: TPipelineStrategyClass): Boolean;
begin
  Result := True;
  if StrategyClass <> TThreadStrategy then Exit;
  var MaxtThreads := TThreadPoolStats.Default.MaxLimitWorkerThreadCount;
  var ThreadsRequested := QuantitySpinEdit.Value;

  if QuantitySpinEdit.Value > MaxtThreads then
  begin
    var Msg := Format('You are requesting %d Threads.' + sLineBreak +
      'The maximum recommended number for your CPU is %d.' + sLineBreak +
      'Do you want to continue?', [ThreadsRequested, MaxtThreads]);

    Result := MessageDlg(Msg, mtWarning, [mbOK, mbCancel], 0) = mrOK;
    if not Result then
    begin
      QuantitySpinEdit.SetFocus;
    end;
  end;
end;

procedure TMainForm.StartTThreadButtonClick(Sender: TObject);
begin
  StartPipeline(TThreadStrategy);
end;

procedure TMainForm.StartTaskButtonClick(Sender: TObject);
begin
  StartPipeline(TTaskStrategy);
end;

procedure TMainForm.StartParallelForButtonClick(Sender: TObject);
begin
  StartPipeline(TParallelForStrategy);
end;

procedure TMainForm.CancelButtonClick(Sender: TObject);
begin
  FIsCancelling := True;
  if Assigned(FCurrentPipeline) then
  begin
    FCurrentPipeline.Cancel;
  end;
  PipelineCompleted;
end;

procedure TMainForm.StartPipeline(const StrategyClass: TPipelineStrategyClass);
var
  Ids: TArray<Integer>;
  Count: Integer;
  ClientService: IClientService;
begin
  if not CanStartPipeline then
    Exit;

  ClearResults;
  Count := QuantitySpinEdit.Value;
  ProgressBar.Max := Count;
  SetUIState(True);
  FStartTime := Now;

  if FixCardFontCheckBox.Checked then
    FFontSize := Trunc(MainForm.Font.Size * 50 / 75)
  else
    FFontSize := MainForm.Font.Size;

  Ids := CreateNewCards(Count);
  // Manual service dependency injection
  ClientService := TClientService.Create(SimulateLatencyCheckBox.Checked);
  // Create the chosen strategy, injecting the service.
  FCurrentPipeline := StrategyClass.Create(ClientService);
  // Execute the pipeline.
  FCurrentPipeline.Execute(Ids, UpdateCardStatus, PipelineCompleted);
end;

procedure TMainForm.UpdateCardStatus(Id: Integer; Status: TPipelineStatus; Data: TObject);
var
  Card: TPanel;
  Color: TColor;
  Text: string;
begin
  if FIsDestroying or not FCardMap.TryGetValue(Id, Card) then
  begin
    if Assigned(Data) then
      Data.Free;
    Exit;
  end;

  case Status of
    TPipelineStatus.Downloading:
      begin
        Color := TColors.Royalblue;
        Text := 'Downloading...' + sLineBreak + '(ID: ' + Id.ToString + ')';
      end;
    TPipelineStatus.Serializing:
      begin
        Color := TColors.Goldenrod;
        Text := 'Serializing...' + sLineBreak + '(ID: ' + Id.ToString + ')';
      end;
    TPipelineStatus.Success:
      begin
        Color := TColors.Green;
        var User := Data as TUserModel;
        Text := Format('ID: %d' + sLineBreak + '%s' + sLineBreak + '[%s]',
          [User.Id, User.Name, User.Source]);
      end;
    TPipelineStatus.Error:
      begin
        Color := TColors.Darkred;

        if Assigned(Data) then
        begin
          var Error := Data as Exception;
          Text := Format('ID: %d' + sLineBreak + '%s', [Id, Error.Message]);
        end
        else
        if FIsCancelling then
        begin
          Color := TColors.Orange;
          Text := Format('ID: %d' + sLineBreak + '%s', [Id, 'Cancelled']);
        end
        else
          Text := Format('ID: %d' + sLineBreak + '%s', [Id, 'Error']);
      end;
    TPipelineStatus.Cancelled:
      begin
        Color := TColors.Orange;
        Text := Format('ID: %d' + sLineBreak + 'Cancelled', [Id]);
      end;
  else
    Color := TColors.Mediumpurple;
    Text := 'Unknown State';
  end;

  (Card as TCard).UpdateStatus(CalculateColorShadeByTime(Color, Id,
    QuantitySpinEdit.Value, FStartTime), Text);

  if Status in [TPipelineStatus.Success, TPipelineStatus.Error, TPipelineStatus.Cancelled] then
    ProgressBar.Position := ProgressBar.Position + 1;

  if Assigned(Data) then
    Data.Free;
end;

procedure TMainForm.PipelineCompleted;
begin
  if FIsDestroying then
    Exit;
  SetUIState(False);
  FCurrentPipeline := nil;

  if FIsCancelling then
  begin
    for var i := 0 to FlowLayoutResults.ControlCount -1 do
    begin
      var Card := TPanel(FlowLayoutResults.Controls[i]);
      var CardText := TLabel(Card.Controls[0]);
      var Text: string := CardText.Caption;
      if Text.Contains('Waiting') or
         Text.Contains('Downloading') or
         Text.Contains('Serializing') then
      begin
        CardText.Caption := Format('ID: %d' + sLineBreak + '%s',
          [Card.Tag, 'Cancelled']);
        Card.Color := CalculateColorShadeByTime(TColors.Orangered, Card.Tag,
          QuantitySpinEdit.Value, FStartTime);

        if ProgressBar.Position < ProgressBar.Max then
          ProgressBar.Position := ProgressBar.Position + 1;
      end;
    end;
  end;
end;

function TMainForm.CreateNewCards(Count: Integer): TArray<Integer>;
begin
  FlowLayoutResults.Visible := False;
  try
    SetLength(Result, Count);
    for var i := 1 to Count do
    begin
      var CardCaption := 'Waiting...' + sLineBreak + '(ID: ' + i.ToString + ')';
      // Now we create an instance of our TCard class.
      var Card := TCard.Create(Self, CardCaption, i, FFontSize);
      FCardMap.Add(i, Card);
      Card.Parent := FlowLayoutResults;
      Result[i - 1] := i;
    end;
  finally
    FlowLayoutResults.Visible := True;
    FlowLayoutResults.Refresh;
  end;
end;

end.

