unit FluiComboBox4D;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.StdCtrls, Vcl.Graphics,
  Vcl.ExtCtrls, Vcl.Forms, Winapi.Windows, Winapi.Messages, Winapi.GDIPOBJ,
  Winapi.GDIPAPI, Vcl.Imaging.pngimage, Vcl.Imaging.jpeg;

type
  TFluiComboBox4D = class;

  TFluiCorner = (cpTopLeft, cpTopRight, cpBottomRight, cpBottomLeft);
  TFluiCorners = set of TFluiCorner;

  TFluiIconScaleMode = (smNormal, smStretch, smProportional);

  // Helper class for Image Icons
  TFluiComboBoxIcon = class(TPersistent)
  private
    FOwner: TFluiComboBox4D;
    FPicture: TPicture;
    FVisible: Boolean;
    FScaleMode: TFluiIconScaleMode;
    procedure SetPicture(const Value: TPicture);
    procedure SetVisible(const Value: Boolean);
    procedure SetScaleMode(const Value: TFluiIconScaleMode);
    procedure PictureChanged(Sender: TObject);
  protected
    function GetOwner: TPersistent; override;
  public
    constructor Create(AOwner: TFluiComboBox4D);
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
  published
    property Picture: TPicture read FPicture write SetPicture;
    property Visible: Boolean read FVisible write SetVisible default True;
    property ScaleMode: TFluiIconScaleMode read FScaleMode write SetScaleMode default smProportional;
  end;

  // The Popup Form (The Dropdown part)
  TFluiComboPopup = class(TCustomForm)
  private
    FComboBox: TFluiComboBox4D;
    FList: TListBox;
    FSearchEdit: TEdit;
    FSearchPanel: TPanel;
    FSearchIconBox: TPaintBox;
    procedure ListDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure ListClick(Sender: TObject);
    procedure ListKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure SearchChange(Sender: TObject);
    procedure SearchKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure SearchIconBoxPaint(Sender: TObject);
    procedure WMActivate(var Message: TWMActivate); message WM_ACTIVATE;
    procedure CMDeactivate(var Message: TMessage); message CM_DEACTIVATE;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
    procedure Resize; override;
  public
    constructor CreatePopup(AOwner: TFluiComboBox4D);
    procedure UpdateItems;
    procedure CalculateHeight;
  end;

  TFluiComboBox4D = class(TCustomControl)
  private
    FItems: TStrings;
    FItemIndex: Integer;
    FRounding: Integer;
    FPopupRounding: Integer;
    FCorners: TFluiCorners;
    FPlaceholder: string;
    FBorderColor: TColor;
    FBorderWidth: Single;
    FFocusedColor: TColor;
    FBackgroundColor: TColor;
    FHoverColor: TColor;
    
    // Popup Custom Colors
    FPopupBackgroundColor: TColor;
    FPopupBorderColor: TColor;
    FPopupItemHoverColor: TColor;
    FPopupSearchColor: TColor;

    FIconDropdown: TFluiComboBoxIcon;
    FIconSearch: TFluiComboBoxIcon;
    FPopup: TFluiComboPopup;
    FDropDownCount: Integer;
    FIsHovered: Boolean;
    FIsFocused: Boolean;
    FOnChange: TNotifyEvent;
    FOnSelect: TNotifyEvent;
    
    procedure SetItems(const Value: TStrings);
    procedure SetItemIndex(const Value: Integer);
    procedure SetRounding(const Value: Integer);
    procedure SetPopupRounding(const Value: Integer);
    procedure SetDropDownCount(const Value: Integer);
    procedure SetCorners(const Value: TFluiCorners);
    procedure SetPlaceholder(const Value: string);
    procedure SetBorderColor(const Value: TColor);
    procedure SetBorderWidth(const Value: Single);
    procedure SetFocusedColor(const Value: TColor);
    procedure SetBackgroundColor(const Value: TColor);
    procedure SetHoverColor(const Value: TColor);
    procedure SetIconDropdown(const Value: TFluiComboBoxIcon);
    procedure SetIconSearch(const Value: TFluiComboBoxIcon);
    
    // Popup Color Setters
    procedure SetPopupBackgroundColor(const Value: TColor);
    procedure SetPopupBorderColor(const Value: TColor);
    procedure SetPopupItemHoverColor(const Value: TColor);
    procedure SetPopupSearchColor(const Value: TColor);

    procedure UpdateLayout;
    procedure ItemsChanged(Sender: TObject);
    procedure OpenPopup;
    procedure ClosePopup;
    function GetGDIColor(AColor: TColor; AAlpha: Byte = 255): TGPColor;
    procedure BuildPath(APath: TGPGraphicsPath; ARect: TGPRectF; ARadius: Single; ACorners: TFluiCorners);
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMKillFocus); message WM_KILLFOCUS;
  protected
    procedure Paint; override;
    procedure Resize; override;
    procedure Loaded; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function IsPopupOpen: Boolean;
  published
    property Items: TStrings read FItems write SetItems;
    property ItemIndex: Integer read FItemIndex write SetItemIndex default -1;
    property DropDownCount: Integer read FDropDownCount write SetDropDownCount default 8;
    property Placeholder: string read FPlaceholder write SetPlaceholder;
    property Rounding: Integer read FRounding write SetRounding default 6;
    property PopupRounding: Integer read FPopupRounding write SetPopupRounding default 8;
    property Corners: TFluiCorners read FCorners write SetCorners default [cpTopLeft, cpTopRight, cpBottomRight, cpBottomLeft];
    property BorderColor: TColor read FBorderColor write SetBorderColor default $00E2E2E2;
    property BorderWidth: Single read FBorderWidth write SetBorderWidth;
    property FocusedColor: TColor read FFocusedColor write SetFocusedColor default $00000000;
    property BackgroundColor: TColor read FBackgroundColor write SetBackgroundColor default clWhite;
    property HoverColor: TColor read FHoverColor write SetHoverColor default $00F9F9F9;
    
    // Popup Colors
    property PopupBackgroundColor: TColor read FPopupBackgroundColor write SetPopupBackgroundColor default clWhite;
    property PopupBorderColor: TColor read FPopupBorderColor write SetPopupBorderColor default $00E2E2E2;
    property PopupItemHoverColor: TColor read FPopupItemHoverColor write SetPopupItemHoverColor default $00F4F4F5;
    property PopupSearchColor: TColor read FPopupSearchColor write SetPopupSearchColor default clWhite;

    property IconDropdown: TFluiComboBoxIcon read FIconDropdown write SetIconDropdown;
    property IconSearch: TFluiComboBoxIcon read FIconSearch write SetIconSearch;
    
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnSelect: TNotifyEvent read FOnSelect write FOnSelect;

    property Align;
    property Anchors;
    property Font;
    property Enabled;
    property Visible;
    property TabOrder;
    property TabStop default True;
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('FLUI', [TFluiComboBox4D]);
end;

{ TFluiComboBoxIcon }

constructor TFluiComboBoxIcon.Create(AOwner: TFluiComboBox4D);
begin
  inherited Create;
  FOwner := AOwner;
  FPicture := TPicture.Create;
  FPicture.OnChange := PictureChanged;
  FVisible := True;
  FScaleMode := smProportional;
end;

destructor TFluiComboBoxIcon.Destroy;
begin
  FPicture.Free;
  inherited;
end;

procedure TFluiComboBoxIcon.Assign(Source: TPersistent);
begin
  if Source is TFluiComboBoxIcon then
  begin
    FPicture.Assign(TFluiComboBoxIcon(Source).Picture);
    FVisible := TFluiComboBoxIcon(Source).Visible;
    FScaleMode := TFluiComboBoxIcon(Source).ScaleMode;
    PictureChanged(Self);
  end
  else
    inherited Assign(Source);
end;

function TFluiComboBoxIcon.GetOwner: TPersistent;
begin
  Result := FOwner;
end;

procedure TFluiComboBoxIcon.PictureChanged(Sender: TObject);
begin
  if Assigned(FOwner) then
    FOwner.Invalidate;
end;

procedure TFluiComboBoxIcon.SetPicture(const Value: TPicture);
begin
  FPicture.Assign(Value);
end;

procedure TFluiComboBoxIcon.SetScaleMode(const Value: TFluiIconScaleMode);
begin
  if FScaleMode <> Value then
  begin
    FScaleMode := Value;
    PictureChanged(Self);
  end;
end;

procedure TFluiComboBoxIcon.SetVisible(const Value: Boolean);
begin
  if FVisible <> Value then
  begin
    FVisible := Value;
    PictureChanged(Self);
  end;
end;

{ TFluiComboPopup }

constructor TFluiComboPopup.CreatePopup(AOwner: TFluiComboBox4D);
begin
  inherited CreateNew(nil);
  FComboBox := AOwner;
  BorderStyle := bsNone;
  Color := FComboBox.PopupBackgroundColor;
  
  FSearchPanel := TPanel.Create(Self);
  FSearchPanel.Parent := Self;
  FSearchPanel.Align := alTop;
  FSearchPanel.Height := 40;
  FSearchPanel.BevelOuter := bvNone;
  FSearchPanel.Padding.SetBounds(8, 8, 8, 8);
  FSearchPanel.Color := FComboBox.PopupSearchColor;
  FSearchPanel.ParentBackground := False;

  FSearchIconBox := TPaintBox.Create(Self);
  FSearchIconBox.Parent := FSearchPanel;
  FSearchIconBox.Align := alLeft;
  FSearchIconBox.Width := 24;
  FSearchIconBox.OnPaint := SearchIconBoxPaint;

  FSearchEdit := TEdit.Create(Self);
  FSearchEdit.Parent := FSearchPanel;
  FSearchEdit.Align := alClient;
  FSearchEdit.BorderStyle := bsNone;
  FSearchEdit.TextHint := 'Search...';
  FSearchEdit.OnChange := SearchChange;
  FSearchEdit.OnKeyDown := SearchKeyDown;
  FSearchEdit.Font.Size := 10;
  FSearchEdit.Color := FComboBox.PopupSearchColor;
  FSearchEdit.Margins.Left := 4;
  FSearchEdit.AlignWithMargins := True;

  FList := TListBox.Create(Self);
  FList.Parent := Self;
  FList.Align := alClient;
  FList.BorderStyle := bsNone;
  FList.Style := lbOwnerDrawFixed;
  FList.ItemHeight := 32;
  FList.OnDrawItem := ListDrawItem;
  FList.OnClick := ListClick;
  FList.OnKeyDown := ListKeyDown;
  FList.Font.Assign(FComboBox.Font);
  FList.Color := FComboBox.PopupBackgroundColor;
end;

procedure TFluiComboPopup.CalculateHeight;
var
  LNewHeight: Integer;
  LMaxHeight: Integer;
begin
  LMaxHeight := FSearchPanel.Height + (FComboBox.DropDownCount * FList.ItemHeight) + 4;
  LNewHeight := FSearchPanel.Height + (FList.Count * FList.ItemHeight) + 4;
  
  if LNewHeight > LMaxHeight then
    LNewHeight := LMaxHeight;
    
  if LNewHeight < 80 then
    LNewHeight := 80;
    
  Self.Height := LNewHeight;
end;

procedure TFluiComboPopup.CMDeactivate(var Message: TMessage);
begin
  inherited;
  FComboBox.ClosePopup;
end;

procedure TFluiComboPopup.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.Style := WS_POPUP;
  Params.ExStyle := Params.ExStyle or WS_EX_TOPMOST or WS_EX_TOOLWINDOW;
  if (Win32MajorVersion >= 6) then
    Params.WindowClass.Style := Params.WindowClass.Style or CS_DROPSHADOW;
end;

procedure TFluiComboPopup.Resize;
var
  LRgn: HRGN;
begin
  inherited;
  LRgn := CreateRoundRectRgn(0, 0, Width + 1, Height + 1, FComboBox.PopupRounding * 2, FComboBox.PopupRounding * 2);
  SetWindowRgn(Handle, LRgn, True);
end;

procedure TFluiComboPopup.ListClick(Sender: TObject);
begin
  if FList.ItemIndex <> -1 then
  begin
    FComboBox.ItemIndex := FComboBox.Items.IndexOf(FList.Items[FList.ItemIndex]);
    FComboBox.ClosePopup;
    if Assigned(FComboBox.FOnSelect) then FComboBox.FOnSelect(FComboBox);
  end;
end;

procedure TFluiComboPopup.ListDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  LCanvas: TCanvas;
begin
  LCanvas := FList.Canvas;
  if odSelected in State then
  begin
    LCanvas.Brush.Color := FComboBox.PopupItemHoverColor;
    LCanvas.Font.Color := clBlack;
  end
  else
  begin
    LCanvas.Brush.Color := FComboBox.PopupBackgroundColor;
    LCanvas.Font.Color := clBlack;
  end;
  
  LCanvas.FillRect(Rect);
  InflateRect(Rect, -12, 0);
  LCanvas.TextRect(Rect, Rect.Left, Rect.Top + (FList.ItemHeight - LCanvas.TextHeight('A')) div 2, FList.Items[Index]);
end;

procedure TFluiComboPopup.ListKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then ListClick(Sender)
  else if Key = VK_ESCAPE then FComboBox.ClosePopup;
end;

procedure TFluiComboPopup.Paint;
var
  LGraphics: TGPGraphics;
  LPath: TGPGraphicsPath;
  LPen: TGPPen;
  LBrush: TGPSolidBrush;
  LRectF: TGPRectF;
begin
  inherited;
  LGraphics := TGPGraphics.Create(Canvas.Handle);
  try
    LGraphics.SetSmoothingMode(SmoothingModeAntiAlias);
    
    LRectF := MakeRect(0.5, 0.5, Width - 1.0, Height - 1.0);
    LPath := TGPGraphicsPath.Create;
    try
      FComboBox.BuildPath(LPath, LRectF, FComboBox.FPopupRounding, [cpTopLeft, cpTopRight, cpBottomRight, cpBottomLeft]);
      
      LBrush := TGPSolidBrush.Create(FComboBox.GetGDIColor(FComboBox.PopupBackgroundColor));
      try
        LGraphics.FillPath(LBrush, LPath);
      finally
        LBrush.Free;
      end;

      LPen := TGPPen.Create(FComboBox.GetGDIColor(FComboBox.PopupBorderColor), 1);
      try
        LGraphics.DrawPath(LPen, LPath);
      finally
        LPen.Free;
      end;
    finally
      LPath.Free;
    end;
  finally
    LGraphics.Free;
  end;
end;

procedure TFluiComboPopup.SearchIconBoxPaint(Sender: TObject);
var
  LIconRect: TRect;
  LIconWidth, LIconHeight: Integer;
  LScale: Double;
begin
  if FComboBox.IconSearch.Visible then
  begin
    if (FComboBox.IconSearch.Picture.Graphic <> nil) and not FComboBox.IconSearch.Picture.Graphic.Empty then
    begin
      LIconHeight := 16;
      LIconWidth := 16;
      
      case FComboBox.IconSearch.ScaleMode of
        smNormal: begin LIconWidth := FComboBox.IconSearch.Picture.Width; LIconHeight := FComboBox.IconSearch.Picture.Height; end;
        smStretch: ;
        smProportional: 
        begin
          if FComboBox.IconSearch.Picture.Height > 0 then
            LScale := 16 / FComboBox.IconSearch.Picture.Height
          else LScale := 1.0;
          LIconWidth := Round(FComboBox.IconSearch.Picture.Width * LScale);
        end;
      end;
      
      LIconRect.Left := (FSearchIconBox.Width - LIconWidth) div 2;
      LIconRect.Top := (FSearchIconBox.Height - LIconHeight) div 2;
      LIconRect.Right := LIconRect.Left + LIconWidth;
      LIconRect.Bottom := LIconRect.Top + LIconHeight;
      FSearchIconBox.Canvas.StretchDraw(LIconRect, FComboBox.IconSearch.Picture.Graphic);
    end
    else
    begin
      FSearchIconBox.Canvas.Font.Name := 'Segoe UI Symbol';
      FSearchIconBox.Canvas.Font.Size := 10;
      FSearchIconBox.Canvas.Font.Color := clGray;
      LIconRect := Rect(0, 0, FSearchIconBox.Width, FSearchIconBox.Height);
      DrawText(FSearchIconBox.Canvas.Handle, '', -1, LIconRect, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
    end;
  end;
end;

procedure TFluiComboPopup.SearchChange(Sender: TObject);
var
  I: Integer;
  LSearch: string;
begin
  LSearch := LowerCase(FSearchEdit.Text);
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    for I := 0 to FComboBox.Items.Count - 1 do
    begin
      if (LSearch = '') or (Pos(LSearch, LowerCase(FComboBox.Items[I])) > 0) then
        FList.Items.Add(FComboBox.Items[I]);
    end;
  finally
    FList.Items.EndUpdate;
  end;
  CalculateHeight;
end;

procedure TFluiComboPopup.SearchKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_DOWN then FList.SetFocus
  else if Key = VK_ESCAPE then FComboBox.ClosePopup;
end;

procedure TFluiComboPopup.UpdateItems;
begin
  FSearchEdit.Text := '';
  FList.Items.Assign(FComboBox.Items);
  FList.ItemIndex := FComboBox.ItemIndex;
  CalculateHeight;
end;

procedure TFluiComboPopup.WMActivate(var Message: TWMActivate);
begin
  inherited;
end;

{ TFluiComboBox4D }

constructor TFluiComboBox4D.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := 200;
  Height := 36;
  FRounding := 6;
  FPopupRounding := 8;
  FCorners := [cpTopLeft, cpTopRight, cpBottomRight, cpBottomLeft];
  FBorderColor := $00E2E2E2;
  FBorderWidth := 1.2;
  FFocusedColor := $00000000;
  FBackgroundColor := clWhite;
  FHoverColor := $00F9F9F9;
  FPlaceholder := 'Select item...';
  FItemIndex := -1;
  FDropDownCount := 8;
  
  FPopupBackgroundColor := clWhite;
  FPopupBorderColor := $00E2E2E2;
  FPopupItemHoverColor := $00F4F4F5;
  FPopupSearchColor := clWhite;

  FIconDropdown := TFluiComboBoxIcon.Create(Self);
  FIconSearch := TFluiComboBoxIcon.Create(Self);
  
  TabStop := True;
  
  FItems := TStringList.Create;
  TStringList(FItems).OnChange := ItemsChanged;
  
  UpdateLayout;
end;

destructor TFluiComboBox4D.Destroy;
begin
  FItems.Free;
  FIconDropdown.Free;
  FIconSearch.Free;
  if Assigned(FPopup) then FPopup.Free;
  inherited Destroy;
end;

procedure TFluiComboBox4D.BuildPath(APath: TGPGraphicsPath; ARect: TGPRectF; ARadius: Single; ACorners: TFluiCorners);
var
  LDiameter: Single;
begin
  LDiameter := ARadius * 2;
  if LDiameter > ARect.Width then LDiameter := ARect.Width;
  if LDiameter > ARect.Height then LDiameter := ARect.Height;

  if LDiameter < 1 then
  begin
    APath.AddRectangle(ARect);
    Exit;
  end;

  APath.StartFigure;
  if cpTopLeft in ACorners then
    APath.AddArc(ARect.X, ARect.Y, LDiameter, LDiameter, 180, 90)
  else
    APath.AddLine(ARect.X, ARect.Y, ARect.X, ARect.Y);

  if cpTopRight in ACorners then
    APath.AddArc(ARect.X + ARect.Width - LDiameter, ARect.Y, LDiameter, LDiameter, 270, 90)
  else
    APath.AddLine(ARect.X + ARect.Width, ARect.Y, ARect.X + ARect.Width, ARect.Y);

  if cpBottomRight in ACorners then
    APath.AddArc(ARect.X + ARect.Width - LDiameter, ARect.Y + ARect.Height - LDiameter, LDiameter, LDiameter, 0, 90)
  else
    APath.AddLine(ARect.X + ARect.Width, ARect.Y + ARect.Height, ARect.X + ARect.Width, ARect.Y + ARect.Height);

  if cpBottomLeft in ACorners then
    APath.AddArc(ARect.X, ARect.Y + ARect.Height - LDiameter, LDiameter, LDiameter, 90, 90)
  else
    APath.AddLine(ARect.X, ARect.Y + ARect.Height, ARect.X, ARect.Y + ARect.Height);

  APath.CloseFigure;
end;

procedure TFluiComboBox4D.ClosePopup;
begin
  if Assigned(FPopup) then
    FPopup.Hide;
  Invalidate; // Force repaint to restore normal border
end;

procedure TFluiComboBox4D.CMMouseEnter(var Message: TMessage);
begin
  FIsHovered := True;
  Invalidate;
end;

procedure TFluiComboBox4D.CMMouseLeave(var Message: TMessage);
begin
  FIsHovered := False;
  Invalidate;
end;

function TFluiComboBox4D.GetGDIColor(AColor: TColor; AAlpha: Byte): TGPColor;
var
  LColor: TColor;
begin
  LColor := ColorToRGB(AColor);
  Result := MakeColor(AAlpha, GetRValue(LColor), GetGValue(LColor), GetBValue(LColor));
end;

function TFluiComboBox4D.IsPopupOpen: Boolean;
begin
  Result := Assigned(FPopup) and FPopup.Visible;
end;

procedure TFluiComboBox4D.ItemsChanged(Sender: TObject);
begin
  Invalidate;
end;

procedure TFluiComboBox4D.KeyDown(var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_SPACE) or (Key = VK_RETURN) or (Key = VK_DOWN) then
    OpenPopup
  else
    inherited;
end;

procedure TFluiComboBox4D.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  SetFocus;
  OpenPopup;
end;

procedure TFluiComboBox4D.OpenPopup;
var
  LPnt: TPoint;
begin
  if not Assigned(FPopup) then
    FPopup := TFluiComboPopup.CreatePopup(Self);

  FPopup.Width := Width;
  FPopup.UpdateItems;

  LPnt := ClientToScreen(Point(0, Height + 4));
  FPopup.Left := LPnt.X;
  FPopup.Top := LPnt.Y;
  
  if FPopup.Top + FPopup.Height > Screen.DesktopHeight then
    FPopup.Top := ClientToScreen(Point(0, 0)).Y - FPopup.Height - 4;

  FPopup.Show;
  FPopup.FSearchEdit.SetFocus;
  Invalidate; // Ensure border stays focused
end;

procedure TFluiComboBox4D.Paint;
var
  LGraphics: TGPGraphics;
  LPath: TGPGraphicsPath;
  LBrush: TGPBrush;
  LPen: TGPPen;
  LRectF: TGPRectF;
  LText: string;
  LTextRect: TRect;
  LIconRect: TRect;
  LIconWidth, LIconHeight: Integer;
  LScale: Double;
  LHighlight: Boolean;
begin
  LGraphics := TGPGraphics.Create(Canvas.Handle);
  try
    LGraphics.SetSmoothingMode(SmoothingModeAntiAlias);

    LRectF := MakeRect(FBorderWidth / 2, FBorderWidth / 2, Width - FBorderWidth, Height - FBorderWidth);
    
    LPath := TGPGraphicsPath.Create;
    try
      BuildPath(LPath, LRectF, FRounding, FCorners);

      if FIsHovered then
        LBrush := TGPSolidBrush.Create(GetGDIColor(FHoverColor))
      else
        LBrush := TGPSolidBrush.Create(GetGDIColor(FBackgroundColor));
      try
        LGraphics.FillPath(LBrush, LPath);
      finally
        LBrush.Free;
      end;

      // Mantém destaque se focado OU se o popup estiver aberto
      LHighlight := FIsFocused or IsPopupOpen;

      if LHighlight then
        LPen := TGPPen.Create(GetGDIColor(FFocusedColor), FBorderWidth * 1.2)
      else
        LPen := TGPPen.Create(GetGDIColor(FBorderColor), FBorderWidth);
      try
        LPen.SetLineJoin(LineJoinRound);
        LGraphics.DrawPath(LPen, LPath);
      finally
        LPen.Free;
      end;
    finally
      LPath.Free;
    end;

    Canvas.Font.Assign(Font);
    Canvas.Brush.Style := bsClear;
    if (FItemIndex >= 0) and (FItemIndex < FItems.Count) then
    begin
      LText := FItems[FItemIndex];
      Canvas.Font.Color := clBlack;
    end
    else
    begin
      LText := FPlaceholder;
      Canvas.Font.Color := clGray;
    end;

    LTextRect := Rect(12, 0, Width - 32, Height);
    DrawText(Canvas.Handle, PChar(LText), -1, LTextRect, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

    if FIconDropdown.Visible then
    begin
      if (FIconDropdown.Picture.Graphic <> nil) and not FIconDropdown.Picture.Graphic.Empty then
      begin
        LIconHeight := Height - 20;
        LIconWidth := LIconHeight;
        
        case FIconDropdown.ScaleMode of
          smNormal: begin LIconWidth := FIconDropdown.Picture.Width; LIconHeight := FIconDropdown.Picture.Height; end;
          smStretch: ;
          smProportional: 
          begin
            if FIconDropdown.Picture.Height > 0 then
              LScale := (Height - 20) / FIconDropdown.Picture.Height
            else LScale := 1.0;
            LIconWidth := Round(FIconDropdown.Picture.Width * LScale);
          end;
        end;
        
        LIconRect.Left := Width - LIconWidth - 10;
        LIconRect.Top := (Height - LIconHeight) div 2;
        LIconRect.Right := LIconRect.Left + LIconWidth;
        LIconRect.Bottom := LIconRect.Top + LIconHeight;
        Canvas.StretchDraw(LIconRect, FIconDropdown.Picture.Graphic);
      end
      else
      begin
        Canvas.Font.Name := 'Segoe UI Symbol';
        Canvas.Font.Size := 8;
        Canvas.Font.Color := clGray;
        LTextRect := Rect(Width - 24, 0, Width - 8, Height);
        DrawText(Canvas.Handle, '', -1, LTextRect, DT_CENTER or DT_VCENTER or DT_SINGLELINE);
      end;
    end;
  finally
    LGraphics.Free;
  end;
end;

procedure TFluiComboBox4D.SetBackgroundColor(const Value: TColor);
begin
  FBackgroundColor := Value;
  Invalidate;
end;

procedure TFluiComboBox4D.SetBorderColor(const Value: TColor);
begin
  FBorderColor := Value;
  Invalidate;
end;

procedure TFluiComboBox4D.SetBorderWidth(const Value: Single);
begin
  FBorderWidth := Value;
  Invalidate;
end;

procedure TFluiComboBox4D.SetCorners(const Value: TFluiCorners);
begin
  FCorners := Value;
  Invalidate;
end;

procedure TFluiComboBox4D.SetDropDownCount(const Value: Integer);
begin
  if FDropDownCount <> Value then
  begin
    FDropDownCount := Value;
    if Assigned(FPopup) then
      FPopup.CalculateHeight;
  end;
end;

procedure TFluiComboBox4D.SetFocusedColor(const Value: TColor);
begin
  FFocusedColor := Value;
  Invalidate;
end;

procedure TFluiComboBox4D.SetHoverColor(const Value: TColor);
begin
  FHoverColor := Value;
  Invalidate;
end;

procedure TFluiComboBox4D.SetIconDropdown(const Value: TFluiComboBoxIcon);
begin
  FIconDropdown.Assign(Value);
end;

procedure TFluiComboBox4D.SetIconSearch(const Value: TFluiComboBoxIcon);
begin
  FIconSearch.Assign(Value);
end;

procedure TFluiComboBox4D.SetItemIndex(const Value: Integer);
begin
  if FItemIndex <> Value then
  begin
    FItemIndex := Value;
    Invalidate;
    if Assigned(FOnChange) then FOnChange(Self);
  end;
end;

procedure TFluiComboBox4D.SetItems(const Value: TStrings);
begin
  FItems.Assign(Value);
end;

procedure TFluiComboBox4D.SetPlaceholder(const Value: string);
begin
  FPlaceholder := Value;
  Invalidate;
end;

procedure TFluiComboBox4D.SetPopupBackgroundColor(const Value: TColor);
begin
  FPopupBackgroundColor := Value;
  if Assigned(FPopup) then
  begin
    FPopup.Color := Value;
    FPopup.FList.Color := Value;
    FPopup.Invalidate;
  end;
end;

procedure TFluiComboBox4D.SetPopupBorderColor(const Value: TColor);
begin
  FPopupBorderColor := Value;
  if Assigned(FPopup) then FPopup.Invalidate;
end;

procedure TFluiComboBox4D.SetPopupItemHoverColor(const Value: TColor);
begin
  FPopupItemHoverColor := Value;
  if Assigned(FPopup) then FPopup.FList.Invalidate;
end;

procedure TFluiComboBox4D.SetPopupSearchColor(const Value: TColor);
begin
  FPopupSearchColor := Value;
  if Assigned(FPopup) then
  begin
    FPopup.FSearchPanel.Color := Value;
    FPopup.FSearchEdit.Color := Value;
    FPopup.Invalidate;
  end;
end;

procedure TFluiComboBox4D.SetRounding(const Value: Integer);
begin
  FRounding := Value;
  Invalidate;
end;

procedure TFluiComboBox4D.SetPopupRounding(const Value: Integer);
begin
  if FPopupRounding <> Value then
  begin
    FPopupRounding := Value;
    if Assigned(FPopup) then FPopup.Invalidate;
  end;
end;

procedure TFluiComboBox4D.WMKillFocus(var Message: TWMKillFocus);
begin
  FIsFocused := False;
  Invalidate;
end;

procedure TFluiComboBox4D.WMSetFocus(var Message: TWMSetFocus);
begin
  FIsFocused := True;
  Invalidate;
end;

procedure TFluiComboBox4D.UpdateLayout;
begin
  Invalidate;
end;

procedure TFluiComboBox4D.Loaded;
begin
  inherited;
  UpdateLayout;
end;

procedure TFluiComboBox4D.Resize;
begin
  inherited;
  UpdateLayout;
end;

procedure TFluiComboBox4D.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TFluiComboBox4D.CMFontChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

end.
