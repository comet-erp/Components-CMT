unit CMTInfoPanel;

interface

uses
  System.Classes, System.SysUtils,
  Vcl.Controls, Vcl.StdCtrls, Vcl.Graphics,
  CMTNumericEdit, Vcl.Forms;

type
  TCMTInfoPanel = class(TCustomControl)
  private
    // Controles internos
    FTitleLabel: TLabel;
    FValueEdit: TCMTNumericEdit;

    // Fonts próprias
    FTitleFont: TFont;
    FValueFont: TFont;

    // Valor lógico
    FValue: Currency;
    FDecimals: Integer;

    // Aparência
    FBarColor: TColor;
    FBackgroundColor: TColor;
    FBarWidth: Integer;

    // Constantes de layout
    const
      TITLE_TOP_PADDING = 8;
      TITLE_HEIGHT      = 18;
      BOTTOM_PADDING    = 8;

    // Métodos internos
    procedure AjustarAlturaValor;
    function Escala(const APixels: Integer): Integer;

    procedure SetTitleFont(Value: TFont);
    procedure SetValueFont(Value: TFont);

    procedure SetBarColor(const Value: TColor);
    procedure SetBackgroundColor(const Value: TColor);
    procedure SetBarWidth(const Value: Integer);

    procedure SetTitle(const Value: string);
    procedure SetValue(const Value: Currency);
    procedure SetDecimals(const Value: Integer);

    function GetTitle: string;
    function GetValue: Currency;

  protected
    procedure Resize; override;
    procedure Loaded; override;
    procedure Paint; override;

  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

  published
    // Padrões VCL
    property Align;
    property Anchors;
    property Enabled;
    property Visible;

    property Width  default 300;
    property Height default 70;

    // Conteúdo
    property Title: string read GetTitle write SetTitle;
    property Value: Currency read GetValue write SetValue;
    property Decimals: Integer read FDecimals write SetDecimals default 2;

    // Visual
    property BarColor: TColor read FBarColor write SetBarColor default clRed;
    property BarWidth: Integer read FBarWidth write SetBarWidth default 5;
    property BackgroundColor: TColor read FBackgroundColor write SetBackgroundColor;

    // Fontes
    property TitleFont: TFont read FTitleFont write SetTitleFont;
    property ValueFont: TFont read FValueFont write SetValueFont;
  end;

procedure Register;

implementation

uses
  Winapi.Windows, System.Math;

procedure Register;
begin
  RegisterComponents('CMT', [TCMTInfoPanel]);
end;

{ TCMTInfoPanel }

constructor TCMTInfoPanel.Create(AOwner: TComponent);
begin
  inherited;

  Width  := 300;
  Height := 70;

  // Cores padrão
  Color := $00F2F2F2;
  FBackgroundColor := Color;
  FBarColor := clRed;
  FBarWidth := 5;

  // Fonts
  FTitleFont := TFont.Create;
  FValueFont := TFont.Create;

  FTitleFont.Name  := 'Segoe UI';
  FTitleFont.Size  := 9;
  FTitleFont.Color := clGray;

  FValueFont.Name  := 'Segoe UI';
  FValueFont.Size  := 20;
  FValueFont.Style := [fsBold];
  FValueFont.Color := clRed;

  // Valor inicial
  FValue := 0;
  FDecimals := 2;

  // ===== TÍTULO =====
  FTitleLabel := TLabel.Create(Self);
  FTitleLabel.Parent := Self;
  FTitleLabel.Caption := 'TÍTULO';
  FTitleLabel.Transparent := True;
  FTitleLabel.Font.Assign(FTitleFont);

  // ===== VALOR =====
  FValueEdit := TCMTNumericEdit.Create(Self);
  FValueEdit.Parent := Self;
  FValueEdit.BorderStyle := bsNone;
  FValueEdit.ReadOnly := True;
  FValueEdit.TabStop := False;
  FValueEdit.Cursor := crArrow;
  FValueEdit.Alignment := taRightJustify;
  FValueEdit.Color := FBackgroundColor;
  FValueEdit.Font.Assign(FValueFont);
  FValueEdit.Value := FValue;
end;

destructor TCMTInfoPanel.Destroy;
begin
  FTitleFont.Free;
  FValueFont.Free;
  inherited;
end;

procedure TCMTInfoPanel.Loaded;
begin
  inherited;
  FTitleLabel.Font.Assign(FTitleFont);
  FValueEdit.Font.Assign(FValueFont);
  FValueEdit.Value := FValue;
  Resize;
end;

procedure TCMTInfoPanel.Paint;
begin
  inherited;

  // Fundo
  Canvas.Brush.Color := FBackgroundColor;
  Canvas.FillRect(ClientRect);

  // Barra lateral esquerda
  Canvas.Brush.Color := FBarColor;
  Canvas.FillRect(Rect(0, 0, FBarWidth, Height));
end;

// Medidas do layout sao a 96 DPI: acompanham o DPI do monitor
function TCMTInfoPanel.Escala(const APixels: Integer): Integer;
begin
  Result := MulDiv(APixels, CurrentPPI, 96);
end;

procedure TCMTInfoPanel.Resize;
begin
  inherited;

  // Título
  FTitleLabel.Left := FBarWidth + Escala(10);
  FTitleLabel.Top  := Escala(TITLE_TOP_PADDING);

  // Valor
  FValueEdit.Left  := FBarWidth + Escala(10);
  FValueEdit.Width := Width - FBarWidth - Escala(20);

  AjustarAlturaValor;
end;

// O valor comeca onde o titulo termina de verdade. O rotulo do titulo se ajusta a fonte (com o pe
// do g, p, q); a caixa do valor e um controle com janela e fica por cima dele, entao, se comecasse
// na altura fixa TITLE_HEIGHT, cortava o pe das letras com fonte ou DPI maiores.
procedure TCMTInfoPanel.AjustarAlturaValor;
var
  TextHeight, AreaDisponivel, ValorTop, FimTitulo: Integer;
begin
  Canvas.Font.Assign(FValueFont);

  TextHeight := Canvas.TextHeight('Hg');
  FValueEdit.Height := TextHeight + Escala(6);

  FimTitulo := FTitleLabel.Top + Max(FTitleLabel.Height, Escala(TITLE_HEIGHT));

  AreaDisponivel := Height - FimTitulo - Escala(BOTTOM_PADDING);

  ValorTop := FimTitulo + (AreaDisponivel - FValueEdit.Height) div 2;

  if ValorTop < FimTitulo then
    ValorTop := FimTitulo;

  FValueEdit.Top := ValorTop;
end;

procedure TCMTInfoPanel.SetTitleFont(Value: TFont);
begin
  FTitleFont.Assign(Value);
  if Assigned(FTitleLabel) then
  begin
    FTitleLabel.Font.Assign(FTitleFont);
    // fonte maior deixa o titulo mais alto: o valor desce junto
    if Assigned(FValueEdit) and not (csLoading in ComponentState) then
      AjustarAlturaValor;
  end;
end;

procedure TCMTInfoPanel.SetValueFont(Value: TFont);
begin
  FValueFont.Assign(Value);
  if Assigned(FValueEdit) then
  begin
    FValueEdit.Font.Assign(FValueFont);
    AjustarAlturaValor;
  end;
end;

procedure TCMTInfoPanel.SetBarColor(const Value: TColor);
begin
  FBarColor := Value;
  Invalidate;
end;

procedure TCMTInfoPanel.SetBackgroundColor(const Value: TColor);
begin
  FBackgroundColor := Value;
  Color := Value;
  if Assigned(FValueEdit) then
    FValueEdit.Color := Value;
  Invalidate;
end;

procedure TCMTInfoPanel.SetBarWidth(const Value: Integer);
begin
  FBarWidth := Value;
  Resize;
  Invalidate;
end;

procedure TCMTInfoPanel.SetTitle(const Value: string);
begin
  FTitleLabel.Caption := Value;
end;

procedure TCMTInfoPanel.SetValue(const Value: Currency);
begin
  FValue := Value;
  if Assigned(FValueEdit) then
    FValueEdit.Value := Value;
end;

procedure TCMTInfoPanel.SetDecimals(const Value: Integer);
begin
  if Value < 0 then
    FDecimals := 0
  else
    FDecimals := Value;

  if Assigned(FValueEdit) then
  begin
    FValueEdit.Decimals := FDecimals;
    if FDecimals = 0 then
      FValueEdit.DisplayFormat := '#,##0';
    FValueEdit.Value := FValue;
  end;
end;

function TCMTInfoPanel.GetTitle: string;
begin
  Result := FTitleLabel.Caption;
end;

function TCMTInfoPanel.GetValue: Currency;
begin
  Result := FValue;
end;

end.
