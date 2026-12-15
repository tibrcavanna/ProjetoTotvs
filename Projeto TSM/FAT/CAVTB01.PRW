#Include "TOTVS.CH"
#Include "FWMVCDEF.CH"

/*/{Protheus.doc} CAVTB01
Cadastro de Regras de Derivacao de Tabela de Preco (MVC)
Cabecalho = ZT1 (regra / tabela base)  |  Itens = ZT2 (filtros + fator de ajuste)

@type    User Function
@author  Cavanna / Consultoria Protheus
@since   13/10/2026
@version 1.0
@obs     Ao confirmar Inclusao/Alteracao, a rotina pergunta se deseja
         executar a regra imediatamente (chama U_CAVTB02).
/*/

Static cUltReg := ""

//-------------------------------------------------------------------
User Function CAVTB01()
    Local oBrowse := FWMBrowse():New()

    oBrowse:SetAlias("ZT1")
    oBrowse:SetDescription("Regras de Derivação de Tabela de Preço")
    oBrowse:SetMenuDef("CAVTB01")
    oBrowse:AddLegend("ZT1_ATIVO == '1'", "GREEN", "Regra ativa")
    oBrowse:AddLegend("ZT1_ATIVO == '2'", "RED",   "Regra inativa")
    oBrowse:Activate()
Return Nil

//-------------------------------------------------------------------
Static Function MenuDef()
    Local aRotina := {}

    ADD OPTION aRotina TITLE "Pesquisar"          ACTION "PesqBrw"          OPERATION 1 ACCESS 0
    ADD OPTION aRotina TITLE "Visualizar"         ACTION "VIEWDEF.CAVTB01"  OPERATION 2 ACCESS 0
    ADD OPTION aRotina TITLE "Incluir"            ACTION "U_CAVTBINC"       OPERATION 3 ACCESS 0
    ADD OPTION aRotina TITLE "Alterar"            ACTION "U_CAVTBALT"       OPERATION 4 ACCESS 0
    ADD OPTION aRotina TITLE "Excluir"            ACTION "VIEWDEF.CAVTB01"  OPERATION 5 ACCESS 0
    ADD OPTION aRotina TITLE "Processar regras"   ACTION "U_CAVTB02"        OPERATION 6 ACCESS 0
    ADD OPTION aRotina TITLE "Log de execuções"   ACTION "U_CAVTB03"        OPERATION 2 ACCESS 0
Return aRotina

//-------------------------------------------------------------------
Static Function ModelDef()
    Local oModel  := Nil
    Local oStrZT1 := FWFormStruct(1, "ZT1")
    Local oStrZT2 := FWFormStruct(1, "ZT2")

    // Codigo da regra via numerador padrao (SXE/SXF)
    oStrZT1:SetProperty("ZT1_CODREG", MODEL_FIELD_INIT, {|| GetSXENum("ZT1", "ZT1_CODREG")})

    // Campos de controle: somente leitura
    oStrZT1:SetProperty("ZT1_DTEXEC", MODEL_FIELD_WHEN, {|| .F.})
    oStrZT1:SetProperty("ZT1_HREXEC", MODEL_FIELD_WHEN, {|| .F.})
    oStrZT1:SetProperty("ZT1_USREXE", MODEL_FIELD_WHEN, {|| .F.})

    oModel := MPFormModel():New("CAVTB01M", Nil, {|oMdl| CAVPosVld(oMdl)}, {|oMdl| CAVCommit(oMdl)}, {|oMdl| CAVCancel(oMdl)})

    oModel:AddFields("ZT1MASTER", Nil, oStrZT1)
    oModel:AddGrid("ZT2DETAIL", "ZT1MASTER", oStrZT2, Nil, {|oGrd| CAVLinVld(oGrd)})

    oModel:SetRelation("ZT2DETAIL", {{"ZT2_FILIAL", "xFilial('ZT2')"}, {"ZT2_CODREG", "ZT1_CODREG"}}, ZT2->(IndexKey(1)))
    oModel:SetPrimaryKey({"ZT1_FILIAL", "ZT1_CODREG"})
    oModel:GetModel("ZT2DETAIL"):SetUniqueLine({"ZT2_ITEM"})

    oModel:SetDescription("Regras de Derivação de Tabela de Preço")
    oModel:GetModel("ZT1MASTER"):SetDescription("Regra / Tabela base")
    oModel:GetModel("ZT2DETAIL"):SetDescription("Condições e fator de ajuste")
Return oModel

//-------------------------------------------------------------------
Static Function ViewDef()
    Local oModel  := FWLoadModel("CAVTB01")
    Local oStrZT1 := FWFormStruct(2, "ZT1")
    Local oStrZT2 := FWFormStruct(2, "ZT2")
    Local oView   := FWFormView():New()

    oStrZT2:RemoveField("ZT2_CODREG")

    oView:SetModel(oModel)
    oView:AddField("VIEW_ZT1", oStrZT1, "ZT1MASTER")
    oView:AddGrid("VIEW_ZT2", oStrZT2, "ZT2DETAIL")

    oView:CreateHorizontalBox("SUPERIOR", 30)
    oView:CreateHorizontalBox("INFERIOR", 70)
    oView:SetOwnerView("VIEW_ZT1", "SUPERIOR")
    oView:SetOwnerView("VIEW_ZT2", "INFERIOR")

    oView:AddIncrementField("VIEW_ZT2", "ZT2_ITEM")
    oView:EnableTitleView("VIEW_ZT1", "Regra")
    oView:EnableTitleView("VIEW_ZT2", "Condições (filtros) e fator de ajuste")
Return oView

//-------------------------------------------------------------------
// Wrappers de Incluir / Alterar: apos confirmar, oferece executar a regra
//-------------------------------------------------------------------
User Function CAVTBINC()
    Local nRet := 0

    cUltReg := ""
    nRet := FWExecView("Incluir regra", "CAVTB01", MODEL_OPERATION_INSERT, Nil, {|| .T.})
    If nRet == 0
        CAVAskProc()
    EndIf
Return Nil

User Function CAVTBALT()
    Local nRet := 0

    cUltReg := ""
    nRet := FWExecView("Alterar regra", "CAVTB01", MODEL_OPERATION_UPDATE, Nil, {|| .T.})
    If nRet == 0
        CAVAskProc()
    EndIf
Return Nil

Static Function CAVAskProc()
    If !Empty(cUltReg)
        If MsgYesNo("Regra " + AllTrim(cUltReg) + " gravada." + CRLF + CRLF + ;
                    "Deseja aplicar a regra agora nas tabelas de preço?" + CRLF + ;
                    "(A tela seguinte permite simular antes de gravar.)", "Processar regra")
            U_CAVTB02(cUltReg)
        EndIf
    EndIf
Return Nil

//-------------------------------------------------------------------
// Commit / Cancel (controle da numeracao SXE)
//-------------------------------------------------------------------
Static Function CAVCommit(oModel)
    Local lOk := FWFormCommit(oModel)

    If lOk
        cUltReg := oModel:GetModel("ZT1MASTER"):GetValue("ZT1_CODREG")
        If oModel:GetOperation() == MODEL_OPERATION_INSERT
            ConfirmSX8()
        EndIf
    EndIf
Return lOk

Static Function CAVCancel(oModel)
    If oModel:GetOperation() == MODEL_OPERATION_INSERT
        RollBackSX8()
    EndIf
Return .T.

//-------------------------------------------------------------------
// Validacao do modelo (TudoOk)
//-------------------------------------------------------------------
Static Function CAVPosVld(oModel)
    Local lRet   := .T.
    Local nOp    := oModel:GetOperation()
    Local oGrid  := oModel:GetModel("ZT2DETAIL")
    Local cBase  := oModel:GetModel("ZT1MASTER"):GetValue("ZT1_TABBAS")
    Local nI     := 0
    Local nAtivo := 0

    If nOp == MODEL_OPERATION_INSERT .Or. nOp == MODEL_OPERATION_UPDATE

        DbSelectArea("DA0")
        DA0->(DbSetOrder(1))
        If !DA0->(DbSeek(xFilial("DA0") + cBase))
            CAVHelp("Tabela de preço base " + AllTrim(cBase) + " não cadastrada.", "Informe uma tabela existente (DA0).")
            Return .F.
        EndIf

        For nI := 1 To oGrid:Length()
            oGrid:GoLine(nI)
            If !oGrid:IsDeleted() .And. oGrid:GetValue("ZT2_ATIVO") <> "2"
                nAtivo++
            EndIf
        Next nI

        If nAtivo == 0
            CAVHelp("A regra não possui nenhuma condição ativa.", "Inclua ao menos uma linha ativa com fator de ajuste.")
            lRet := .F.
        EndIf
    EndIf
Return lRet

//-------------------------------------------------------------------
// Validacao de linha (ZT2)
//-------------------------------------------------------------------
Static Function CAVLinVld(oGrid)
    Local oMdl    := FWModelActive()
    Local cBase   := oMdl:GetModel("ZT1MASTER"):GetValue("ZT1_TABBAS")
    Local cUF     := "|AC|AL|AP|AM|BA|CE|DF|ES|GO|MA|MT|MS|MG|PA|PB|PR|PE|PI|RJ|RN|RS|RO|RR|SC|SP|SE|TO|EX|"
    Local cTabDe  := ""
    Local cTabAte := ""
    Local cNovTab := ""
    Local cEst    := ""
    Local cCli    := ""
    Local cLoja   := ""
    Local cTp     := ""
    Local nFator  := 0

    If oGrid:IsDeleted()
        Return .T.
    EndIf

    cTabDe  := oGrid:GetValue("ZT2_TABDE")
    cTabAte := oGrid:GetValue("ZT2_TABATE")
    cNovTab := oGrid:GetValue("ZT2_NOVTAB")
    cEst    := AllTrim(oGrid:GetValue("ZT2_EST"))
    cCli    := oGrid:GetValue("ZT2_CLIENT")
    cLoja   := oGrid:GetValue("ZT2_LOJA")
    cTp     := oGrid:GetValue("ZT2_TPAJUS")
    nFator  := oGrid:GetValue("ZT2_FATOR")

    // RN: ao menos um seletor de TABELA (evita atualizar todas as tabelas sem querer)
    If Empty(cTabDe) .And. Empty(cTabAte) .And. Empty(cNovTab) .And. Empty(cEst) .And. Empty(cCli)
        CAVHelp("Nenhum seletor de tabela informado.", "Informe faixa de tabelas, nova tabela, estado ou cliente.")
        Return .F.
    EndIf

    If !Empty(cTabDe) .And. !Empty(cTabAte) .And. cTabDe > cTabAte
        CAVHelp("Faixa de tabelas inválida (De > Até).", "Corrija os campos Tabela De / Tabela Até.")
        Return .F.
    EndIf

    If !Empty(cNovTab) .And. cNovTab == cBase
        CAVHelp("A nova tabela não pode ser igual à tabela base.", "Informe outro código de tabela.")
        Return .F.
    EndIf

    If !Empty(cEst) .And. !("|" + cEst + "|" $ cUF)
        CAVHelp("Estado " + cEst + " inválido.", "Informe uma UF válida (ex.: SP).")
        Return .F.
    EndIf

    If !Empty(cCli)
        DbSelectArea("SA1")
        SA1->(DbSetOrder(1))
        If !SA1->(DbSeek(xFilial("SA1") + cCli + IIf(Empty(cLoja), "", cLoja)))
            CAVHelp("Cliente " + AllTrim(cCli) + "/" + AllTrim(cLoja) + " não encontrado.", "Informe um cliente cadastrado (SA1).")
            Return .F.
        EndIf
    EndIf

    If !Empty(oGrid:GetValue("ZT2_PRODDE")) .And. !Empty(oGrid:GetValue("ZT2_PRODAT")) .And. ;
       oGrid:GetValue("ZT2_PRODDE") > oGrid:GetValue("ZT2_PRODAT")
        CAVHelp("Faixa de produtos inválida (De > Até).", "Corrija os campos Produto De / Produto Até.")
        Return .F.
    EndIf

    If !Empty(oGrid:GetValue("ZT2_GRPDE")) .And. !Empty(oGrid:GetValue("ZT2_GRPATE")) .And. ;
       oGrid:GetValue("ZT2_GRPDE") > oGrid:GetValue("ZT2_GRPATE")
        CAVHelp("Faixa de grupos inválida (De > Até).", "Corrija os campos Grupo De / Grupo Até.")
        Return .F.
    EndIf

    If !(cTp $ "1234")
        CAVHelp("Tipo de ajuste inválido.", "Use 1=Acréscimo %, 2=Desconto %, 3=Fator multiplicador, 4=Acréscimo em valor.")
        Return .F.
    EndIf

    If cTp $ "23" .And. nFator <= 0
        CAVHelp("O fator deve ser maior que zero para este tipo de ajuste.", "Informe um fator maior que zero.")
        Return .F.
    EndIf

    If cTp == "2" .And. nFator >= 100
        CAVHelp("Desconto igual ou superior a 100% zeraria o preço.", "Informe um percentual menor que 100.")
        Return .F.
    EndIf

    If oGrid:GetValue("ZT2_CASDEC") < 0 .Or. oGrid:GetValue("ZT2_CASDEC") > 6
        CAVHelp("Casas decimais inválidas.", "Informe um valor entre 0 e 6.")
        Return .F.
    EndIf
Return .T.

//-------------------------------------------------------------------
Static Function CAVHelp(cProblema, cSolucao)
    Help(" ", 1, "CAVTB01", Nil, cProblema, 1, 0, Nil, Nil, Nil, Nil, Nil, {cSolucao})
Return Nil
