unit ConsultaCEP.View.Main;

interface

uses
  System.Classes,
  Vcl.Controls,
  Vcl.ExtCtrls,
  Vcl.Forms,
  Vcl.Graphics,
  Vcl.Grids,
  Vcl.StdCtrls,
  ConsultaCEP.DTO,
  ConsultaCEP.Interfaces;

type
  TFormMain = class(TForm)
  private
    FConsultando: Boolean;
    FService: IConsultaCEPService;
    FHeaderPanel: TPanel;
    FSearchPanel: TPanel;
    FResultPanel: TPanel;
    FGridPanel: TPanel;
    FTitleLabel: TLabel;
    FSubtitleLabel: TLabel;
    FCepLabel: TLabel;
    FMessageLabel: TLabel;
    FLogradouroLabel: TLabel;
    FBairroLabel: TLabel;
    FCidadeLabel: TLabel;
    FUFLabel: TLabel;
    FComplementoLabel: TLabel;
    FEdtCEP: TEdit;
    FBtnBuscar: TButton;
    FBtnHistorico: TButton;
    FGridHistorico: TStringGrid;
    procedure BtnBuscarClick(Sender: TObject);
    procedure BtnHistoricoClick(Sender: TObject);
    procedure EdtCEPChange(Sender: TObject);
    procedure ExibirResultado(const ADTO: TDadosEnderecoDTO);
    procedure ExibirHistorico;
    procedure LimparResultado;
    procedure SetBusy(const AValue: Boolean);
    procedure SetService(const AValue: IConsultaCEPService);
    procedure SetLinhaResultado(const ALabel: TLabel; const ATitulo, AValor: string);
  public
    constructor Create(AOwner: TComponent); override;
    property Service: IConsultaCEPService read FService write SetService;
  end;

var
  FormMain: TFormMain;

implementation

uses
  System.SysUtils,
  System.Threading;

constructor TFormMain.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := 'ConsultaCepZ';
  Width := 920;
  Height := 680;
  Position := poScreenCenter;
  Color := $00F5F7FA;
  Font.Name := 'Segoe UI';
  Font.Size := 9;

  FHeaderPanel := TPanel.Create(Self);
  FHeaderPanel.Parent := Self;
  FHeaderPanel.Align := alTop;
  FHeaderPanel.Height := 92;
  FHeaderPanel.BevelOuter := bvNone;
  FHeaderPanel.Color := $00302A24;
  FHeaderPanel.ParentBackground := False;

  FTitleLabel := TLabel.Create(Self);
  FTitleLabel.Parent := FHeaderPanel;
  FTitleLabel.SetBounds(28, 16, 300, 30);
  FTitleLabel.Caption := 'ConsultaCepZ';
  FTitleLabel.Font.Name := 'Segoe UI Semibold';
  FTitleLabel.Font.Size := 18;
  FTitleLabel.Font.Color := clWhite;

  FSubtitleLabel := TLabel.Create(Self);
  FSubtitleLabel.Parent := FHeaderPanel;
  FSubtitleLabel.SetBounds(30, 54, 620, 20);
  FSubtitleLabel.Caption := 'Consulta de CEP com historico em Firebird';
  FSubtitleLabel.Font.Color := $00D5D9DE;

  FSearchPanel := TPanel.Create(Self);
  FSearchPanel.Parent := Self;
  FSearchPanel.SetBounds(24, 116, 850, 88);
  FSearchPanel.BevelOuter := bvNone;
  FSearchPanel.Color := clWhite;
  FSearchPanel.ParentBackground := False;

  FCepLabel := TLabel.Create(Self);
  FCepLabel.Parent := FSearchPanel;
  FCepLabel.SetBounds(18, 14, 80, 18);
  FCepLabel.Caption := 'CEP';
  FCepLabel.Font.Style := [fsBold];
  FCepLabel.Font.Color := $005B5F66;

  FEdtCEP := TEdit.Create(Self);
  FEdtCEP.Parent := FSearchPanel;
  FEdtCEP.SetBounds(18, 38, 170, 25);
  FEdtCEP.MaxLength := 8;
  FEdtCEP.TextHint := 'Somente numeros';
  FEdtCEP.OnChange := EdtCEPChange;

  FBtnBuscar := TButton.Create(Self);
  FBtnBuscar.Parent := FSearchPanel;
  FBtnBuscar.SetBounds(206, 36, 110, 29);
  FBtnBuscar.Caption := 'Buscar';
  FBtnBuscar.Enabled := False;
  FBtnBuscar.OnClick := BtnBuscarClick;

  FBtnHistorico := TButton.Create(Self);
  FBtnHistorico.Parent := FSearchPanel;
  FBtnHistorico.SetBounds(330, 36, 120, 29);
  FBtnHistorico.Caption := 'Historico';
  FBtnHistorico.OnClick := BtnHistoricoClick;

  FMessageLabel := TLabel.Create(Self);
  FMessageLabel.Parent := FSearchPanel;
  FMessageLabel.SetBounds(474, 41, 340, 22);
  FMessageLabel.Font.Color := $00605A54;

  FResultPanel := TPanel.Create(Self);
  FResultPanel.Parent := Self;
  FResultPanel.SetBounds(24, 222, 850, 162);
  FResultPanel.BevelOuter := bvNone;
  FResultPanel.Color := clWhite;
  FResultPanel.ParentBackground := False;

  FLogradouroLabel := TLabel.Create(Self);
  FLogradouroLabel.Parent := FResultPanel;
  FLogradouroLabel.SetBounds(18, 18, 800, 22);

  FBairroLabel := TLabel.Create(Self);
  FBairroLabel.Parent := FResultPanel;
  FBairroLabel.SetBounds(18, 46, 800, 22);

  FCidadeLabel := TLabel.Create(Self);
  FCidadeLabel.Parent := FResultPanel;
  FCidadeLabel.SetBounds(18, 74, 800, 22);

  FUFLabel := TLabel.Create(Self);
  FUFLabel.Parent := FResultPanel;
  FUFLabel.SetBounds(18, 102, 800, 22);

  FComplementoLabel := TLabel.Create(Self);
  FComplementoLabel.Parent := FResultPanel;
  FComplementoLabel.SetBounds(18, 130, 800, 22);

  FGridPanel := TPanel.Create(Self);
  FGridPanel.Parent := Self;
  FGridPanel.SetBounds(24, 404, 850, 220);
  FGridPanel.BevelOuter := bvNone;
  FGridPanel.Color := clWhite;
  FGridPanel.ParentBackground := False;

  FGridHistorico := TStringGrid.Create(Self);
  FGridHistorico.Parent := FGridPanel;
  FGridHistorico.Align := alClient;
  FGridHistorico.FixedRows := 1;
  FGridHistorico.ColCount := 4;
  FGridHistorico.RowCount := 2;
  FGridHistorico.Options := FGridHistorico.Options + [goRowSelect] - [goEditing];
  FGridHistorico.ColWidths[0] := 110;
  FGridHistorico.ColWidths[1] := 150;
  FGridHistorico.ColWidths[2] := 280;
  FGridHistorico.ColWidths[3] := 180;

  LimparResultado;
  ExibirHistorico;
end;

procedure TFormMain.SetLinhaResultado(const ALabel: TLabel; const ATitulo,
  AValor: string);
begin
  ALabel.Caption := Format('%s: %s', [ATitulo, AValor]);
end;

procedure TFormMain.SetService(const AValue: IConsultaCEPService);
begin
  FService := AValue;
  ExibirHistorico;
end;

procedure TFormMain.SetBusy(const AValue: Boolean);
begin
  FConsultando := AValue;
  FEdtCEP.Enabled := not AValue;
  FBtnHistorico.Enabled := not AValue;
  FBtnBuscar.Enabled := (not AValue) and (Length(Trim(FEdtCEP.Text)) = 8);

  if AValue then
  begin
    FBtnBuscar.Caption := 'Aguarde...';
    FMessageLabel.Caption := 'Consultando...';
  end
  else
    FBtnBuscar.Caption := 'Buscar';
end;

procedure TFormMain.LimparResultado;
begin
  SetLinhaResultado(FLogradouroLabel, 'Logradouro', '');
  SetLinhaResultado(FBairroLabel, 'Bairro', '');
  SetLinhaResultado(FCidadeLabel, 'Cidade', '');
  SetLinhaResultado(FUFLabel, 'UF', '');
  SetLinhaResultado(FComplementoLabel, 'Complemento', '');
end;

procedure TFormMain.EdtCEPChange(Sender: TObject);
begin
  FBtnBuscar.Enabled := (not FConsultando) and (Length(Trim(FEdtCEP.Text)) = 8);
end;

procedure TFormMain.BtnBuscarClick(Sender: TObject);
var
  LCEP: string;
  LService: IConsultaCEPService;
begin
  if not Assigned(FService) then
    raise EInvalidOperation.Create('Servico de consulta nao foi injetado');

  if FConsultando then
    Exit;

  LCEP := Trim(FEdtCEP.Text);
  LService := FService;
  SetBusy(True);

  TTask.Run(
    procedure
    var
      LDTO: TDadosEnderecoDTO;
      LErro: string;
    begin
      LErro := '';
      try
        LDTO := LService.ConsultarCEP(LCEP);
      except
        on E: EArgumentException do
          LErro := E.Message;
        on E: Exception do
          LErro := 'Erro inesperado: ' + E.Message;
      end;

      TThread.Queue(nil,
        procedure
        begin
          if csDestroying in ComponentState then
            Exit;

          try
            if LErro <> '' then
              FMessageLabel.Caption := LErro
            else
              ExibirResultado(LDTO);
          finally
            SetBusy(False);
          end;
        end);
    end);
end;

procedure TFormMain.ExibirResultado(const ADTO: TDadosEnderecoDTO);
begin
  if ADTO.Encontrado then
  begin
    SetLinhaResultado(FLogradouroLabel, 'Logradouro', ADTO.Logradouro);
    SetLinhaResultado(FBairroLabel, 'Bairro', ADTO.Bairro);
    SetLinhaResultado(FCidadeLabel, 'Cidade', ADTO.Cidade);
    SetLinhaResultado(FUFLabel, 'UF', ADTO.UF);
    SetLinhaResultado(FComplementoLabel, 'Complemento', ADTO.Complemento);
    FMessageLabel.Caption := 'Consulta realizada com sucesso';
  end
  else
  begin
    LimparResultado;
    case ADTO.Resultado of
      rcCEPNaoEncontrado:
        FMessageLabel.Caption := 'CEP nao encontrado';
      rcErroAPI:
        FMessageLabel.Caption := 'Servico temporariamente indisponivel';
    end;
  end;

  ExibirHistorico;
end;

procedure TFormMain.BtnHistoricoClick(Sender: TObject);
begin
  ExibirHistorico;
  FMessageLabel.Caption := 'Historico atualizado';
end;

procedure TFormMain.ExibirHistorico;
var
  LLista: TArray<TConsultaCEPRecord>;
  LIndex: Integer;
  LCol: Integer;
begin
  FGridHistorico.Cells[0, 0] := 'CEP';
  FGridHistorico.Cells[1, 0] := 'Data/Hora';
  FGridHistorico.Cells[2, 0] := 'Cidade';
  FGridHistorico.Cells[3, 0] := 'Resultado';

  if not Assigned(FService) then
    Exit;

  LLista := FService.ObterHistorico;
  FGridHistorico.RowCount := Length(LLista) + 1;
  if FGridHistorico.RowCount < 2 then
    FGridHistorico.RowCount := 2;

  for LIndex := 1 to FGridHistorico.RowCount - 1 do
    for LCol := 0 to FGridHistorico.ColCount - 1 do
      FGridHistorico.Cells[LCol, LIndex] := '';

  if Length(LLista) = 0 then
  begin
    FGridHistorico.Cells[0, 1] := 'Sem consultas';
    FGridHistorico.Cells[1, 1] := '-';
    FGridHistorico.Cells[2, 1] := '-';
    FGridHistorico.Cells[3, 1] := '-';
    Exit;
  end;

  for LIndex := 0 to High(LLista) do
  begin
    FGridHistorico.Cells[0, LIndex + 1] := LLista[LIndex].CEP;
    FGridHistorico.Cells[1, LIndex + 1] :=
      FormatDateTime('dd/mm/yyyy hh:nn', LLista[LIndex].DataHora);
    FGridHistorico.Cells[2, LIndex + 1] := LLista[LIndex].Cidade;
    FGridHistorico.Cells[3, LIndex + 1] := LLista[LIndex].Resultado.ToString;
  end;
end;

end.
