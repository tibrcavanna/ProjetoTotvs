#Include "protheus.ch"
#Include "fwmvcdef.ch"

#Define c_Titulo "Apontamento do Técnico"

/*/{Protheus.doc} FSTECM01
    Apontamento do Técnico: o técnico (AA1) informa numa única tela as horas
    trabalhadas em projetos e ordens de serviço. Cada linha gera um atendimento
    na AB9 pelo TECA460. Bloqueia horários sobrepostos (na grade e na AB9),
    exige agenda (ABB) e mostra o resumo da jornada, com as horas ociosas, antes
    de gravar. Usuários do parâmetro FS_OPMASTR podem apontar por outro técnico.
    Uma segunda grade, só de consulta, lista os apontamentos já gravados do
    operador na data de consulta informada no cabeçalho.
    @type  function
    @author Lucas
    @since 02/12/2026
    @version 1.0
/*/
User Function FSTECM01()
    Local a_Area   := GetArea()
    Local c_FunBkp := FunName()
    Local a_Def    := {}
    Local a_Campos := {}
    Local n_X      := 0

    Private c_AliasTmp := GetNextAlias()
    Private o_TmpTab   := Nil
    Private c_UltOper  := ""
    Private d_UltCons  := CToD("")

    If !EhMaster() .And. Empty(TecUsuario())
        FWAlertError("O usuário " + AllTrim(UsrRetName(__cUserID)) + " não está vinculado a um atendente (AA1). " + ;
                     "Acesso não permitido.", c_Titulo)
        RestArea(a_Area)
        Return Nil
    EndIf

    a_Def := DefCampos()
    For n_X := 1 To Len(a_Def)
        AAdd(a_Campos, {a_Def[n_X][1], a_Def[n_X][3], a_Def[n_X][4], 0})
    Next n_X

    o_TmpTab := FWTemporaryTable():New(c_AliasTmp)
    o_TmpTab:SetFields(a_Campos)
    o_TmpTab:AddIndex("1", {"TMP_OPER"})
    o_TmpTab:Create()

    SetFunName("FSTECM01")
    FWExecView(c_Titulo, "VIEWDEF.FSTECM01", MODEL_OPERATION_INSERT, Nil, {|| .F.}, {|| ConfTela()}, 0)
    SetFunName(c_FunBkp)

    o_TmpTab:Delete()

    RestArea(a_Area)
Return Nil

/*/{Protheus.doc} DefCampos
    Campos da tela, usados na tabela temporária, no modelo e na view.
    Estrutura: {id, título, tipo, tamanho, parte (C=cabeçalho, G=grade de
    apontamentos, V=grade de consulta dos gravados), editável, consulta F3,
    picture, exibe na tela}
    @type  function
    @author Lucas
    @since 02/12/2026
    @return a_Def, array, definição dos campos
/*/
Static Function DefCampos()
    Local a_Def    := {}
    Local l_Master := EhMaster()

    AAdd(a_Def, {"TMP_OPER"  , "Operador"           , "C", TamCpo("AA1_CODTEC"), "C", l_Master, "AA1"  , "@!"   , .T.})
    AAdd(a_Def, {"TMP_NOMOPE", "Nome Operador"      , "C", TamCpo("AA1_NOMTEC"), "C", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_DTCONS", "Data Consulta"      , "D", 8                   , "C", .T.     , ""     , ""     , .T.})

    AAdd(a_Def, {"TMP_PROJ"  , "Projeto"            , "C", TamCpo("ABH_PROJET"), "G", .T.     , "FSABH", "@!"   , .T.})
    AAdd(a_Def, {"TMP_PROJET", "Cód. Projeto"       , "C", TamCpo("ABH_PROJET"), "G", .F.     , ""     , ""     , .F.})
    AAdd(a_Def, {"TMP_CODCLI", "Cód. Cliente"       , "C", TamCpo("A1_COD")    , "G", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_LOJA"  , "Loja"               , "C", TamCpo("A1_LOJA")   , "G", .F.     , ""     , ""     , .F.})
    AAdd(a_Def, {"TMP_NOMCLI", "Nome Cliente"       , "C", TamCpo("A1_NOME")   , "G", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_NUMOS" , "Ordem de Serviço"   , "C", TamCpo("AB6_NUMOS") , "G", .T.     , "FSAB6", "@!"   , .T.})
    AAdd(a_Def, {"TMP_TAREFA", "Tarefa"             , "C", TamCpo("Z11_CODIGO"), "G", .T.     , "Z11"  , "@!"   , .T.})
    AAdd(a_Def, {"TMP_DESTAR", "Descrição da Tarefa", "C", TamCpo("Z11_DESCRI"), "G", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_TPHOR" , "Tipo de Hora"       , "C", TamCpo("Z12_CODIGO"), "G", .T.     , "Z12"  , "@!"   , .T.})
    AAdd(a_Def, {"TMP_DTINI" , "Data Inicial"       , "D", 8                   , "G", .T.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_HRINI" , "Hora Inicial"       , "C", 5                   , "G", .T.     , ""     , "99:99", .T.})
    AAdd(a_Def, {"TMP_DTFIM" , "Data Final"         , "D", 8                   , "G", .T.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_HRFIM" , "Hora Final"         , "C", 5                   , "G", .T.     , ""     , "99:99", .T.})

    AAdd(a_Def, {"TMP_GNUMOS", "O.S./Item"          , "C", TamCpo("AB9_NUMOS") , "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GSEQ"  , "Sequência"          , "C", TamCpo("AB9_SEQ")   , "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GPROJ" , "Projeto"            , "C", TamCpo("AB6_PROJET"), "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GTAREF", "Tarefa"             , "C", TamCpo("Z11_CODIGO"), "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GDESTA", "Descrição da Tarefa", "C", TamCpo("Z11_DESCRI"), "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GTPHOR", "Tipo de Hora"       , "C", TamCpo("Z12_CODIGO"), "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GDESTP", "Descrição do Tipo"  , "C", TamCpo("Z12_DESCRI"), "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GDTINI", "Data Inicial"       , "D", 8                   , "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GHRINI", "Hora Inicial"       , "C", 5                   , "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GDTFIM", "Data Final"         , "D", 8                   , "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GHRFIM", "Hora Final"         , "C", 5                   , "V", .F.     , ""     , ""     , .T.})
    AAdd(a_Def, {"TMP_GTOTAL", "Horas"              , "C", TamCpo("AB9_TOTFAT"), "V", .F.     , ""     , ""     , .T.})
Return a_Def

/*/{Protheus.doc} ModelDef
    Modelo da tela: cabeçalho do operador (CABID), grade de apontamentos (GRIDID)
    e grade de consulta dos apontamentos já gravados (GRAVID), sobre a tabela
    temporária. A gravação na AB9 é feita no commit (GravaAB9) e usa só a GRIDID.
    @type  function
    @author Lucas
    @since 02/12/2026
    @return o_Model, object, modelo MVC
/*/
Static Function ModelDef()
    Local a_Def    := DefCampos()
    Local o_StCab  := FWFormModelStruct():New()
    Local o_StGrid := FWFormModelStruct():New()
    Local o_StGrav := FWFormModelStruct():New()
    Local o_Struct := Nil
    Local o_Model  := Nil
    Local a_Gat    := {}
    Local n_X      := 0

    o_StCab:AddTable(c_AliasTmp, {"TMP_OPER"}, "Operador", {|| ""})
    o_StGrid:AddTable(c_AliasTmp, {"TMP_PROJ", "TMP_NUMOS"}, "Apontamentos")
    o_StGrav:AddTable(c_AliasTmp, {"TMP_GNUMOS", "TMP_GSEQ"}, "Apontamentos gravados")

    For n_X := 1 To Len(a_Def)
        o_Struct := EstrParte(a_Def[n_X][5], o_StCab, o_StGrid, o_StGrav)
        o_Struct:AddField( ;
            a_Def[n_X][2]          , ; // [01] Título
            a_Def[n_X][2]          , ; // [02] Tooltip
            a_Def[n_X][1]          , ; // [03] Id do campo
            a_Def[n_X][3]          , ; // [04] Tipo
            a_Def[n_X][4]          , ; // [05] Tamanho
            0                      , ; // [06] Decimal
            BlocoValid(a_Def[n_X][1]), ; // [07] Validação
            Nil                    , ; // [08] When
            {}                     , ; // [09] Lista de valores
            .F.                    , ; // [10] Obrigatório (validado na linha e na confirmação)
            If(a_Def[n_X][1] == "TMP_DTCONS", {|| dDataBase}, Nil), ; // [11] Inicializador
            .F.                    , ; // [12] Chave
            .F.                    , ; // [13] Não atualiza
            .F.)                       // [14] Virtual
    Next n_X

    a_Gat := FWStruTriggger("TMP_DTINI", "TMP_DTFIM", "FwFldGet('TMP_DTINI')", .F., "", 0, "", "Empty(FwFldGet('TMP_DTFIM'))", "01")
    o_StGrid:AddTrigger(a_Gat[1], a_Gat[2], a_Gat[3], a_Gat[4])

    o_Model := MPFormModel():New("MODEL_FSTECM01", /*bPre*/, /*bPos*/, {|o_Mdl| GravaAB9(o_Mdl)})
    o_Model:AddFields("CABID", Nil, o_StCab, Nil, Nil, {|o_Sub| CarrTmp(o_Sub)})
    o_Model:AddGrid("GRIDID", "CABID", o_StGrid, Nil, {|o_Grd| LinhaOk(o_Grd)}, Nil, Nil, {|o_Sub| CarrTmp(o_Sub)})
    o_Model:AddGrid("GRAVID", "CABID", o_StGrav, Nil, Nil, Nil, Nil, {|o_Sub| CarrTmp(o_Sub)})
    o_Model:SetDescription(c_Titulo)
    o_Model:GetModel("CABID"):SetDescription("Operador")
    o_Model:GetModel("GRIDID"):SetDescription("Apontamentos")
    o_Model:GetModel("GRAVID"):SetDescription("Apontamentos gravados")
    o_Model:GetModel("GRAVID"):SetOnlyQuery(.T.)
    o_Model:GetModel("GRAVID"):SetOptional(.T.)
    o_Model:GetModel("GRAVID"):SetNoInsertLine(.T.)
    o_Model:GetModel("GRAVID"):SetNoUpdateLine(.T.)
    o_Model:GetModel("GRAVID"):SetNoDeleteLine(.T.)
    o_Model:SetActivate({|o_Mdl| AtivaMod(o_Mdl)})
Return o_Model

/*/{Protheus.doc} ViewDef
    View da tela: cabeçalho do operador, grade de apontamentos e, abaixo, a
    grade de consulta dos apontamentos já gravados na data de consulta.
    @type  function
    @author Lucas
    @since 02/12/2026
    @return o_View, object, view MVC
/*/
Static Function ViewDef()
    Local o_Model  := FWLoadModel("FSTECM01")
    Local a_Def    := DefCampos()
    Local o_StCab  := FWFormViewStruct():New()
    Local o_StGrid := FWFormViewStruct():New()
    Local o_StGrav := FWFormViewStruct():New()
    Local o_Struct := Nil
    Local o_View   := FWFormView():New()
    Local n_X      := 0

    For n_X := 1 To Len(a_Def)
        If !a_Def[n_X][9]
            Loop
        EndIf

        o_Struct := EstrParte(a_Def[n_X][5], o_StCab, o_StGrid, o_StGrav)
        o_Struct:AddField( ;
            a_Def[n_X][1]    , ; // Id do campo
            StrZero(n_X, 2)  , ; // Ordem
            a_Def[n_X][2]    , ; // Título
            a_Def[n_X][2]    , ; // Descrição
            Nil              , ; // Help
            a_Def[n_X][3]    , ; // Tipo
            a_Def[n_X][8]    , ; // Picture
            Nil              , ; // Bloco de picture variável
            a_Def[n_X][7]    , ; // Consulta F3
            a_Def[n_X][6]    , ; // Editável
            Nil, Nil, Nil, Nil, Nil, Nil, Nil, Nil)
    Next n_X

    o_View:SetModel(o_Model)
    o_View:AddField("VIEW_CAB", o_StCab, "CABID")
    o_View:AddGrid("VIEW_GRID", o_StGrid, "GRIDID")
    o_View:AddGrid("VIEW_GRAV", o_StGrav, "GRAVID")
    o_View:CreateHorizontalBox("BOX_CAB", 15)
    o_View:CreateHorizontalBox("BOX_GRID", 50)
    o_View:CreateHorizontalBox("BOX_GRAV", 35)
    o_View:SetOwnerView("VIEW_CAB", "BOX_CAB")
    o_View:SetOwnerView("VIEW_GRID", "BOX_GRID")
    o_View:SetOwnerView("VIEW_GRAV", "BOX_GRAV")
    o_View:EnableTitleView("VIEW_GRID", "Apontamentos")
    o_View:EnableTitleView("VIEW_GRAV", "Apontamentos já gravados na data de consulta")
    o_View:AddUserButton("Limpar tela", "", {|o_Vw| LimpaTela(o_Vw)})
    o_View:SetCloseOnOk({|| .F.})
    o_View:SetDescription(c_Titulo)
Return o_View

/*/{Protheus.doc} EstrParte
    Estrutura (de modelo ou de view) correspondente à parte do campo.
    @type  function
    @author Lucas
    @since 03/12/2026
    @param c_Parte, character, parte do campo (C, G ou V)
    @param o_StCab, object, estrutura do cabeçalho
    @param o_StGrid, object, estrutura da grade de apontamentos
    @param o_StGrav, object, estrutura da grade de consulta dos gravados
    @return o_Struct, object, estrutura da parte
/*/
Static Function EstrParte(c_Parte, o_StCab, o_StGrid, o_StGrav)
    Local o_Struct := o_StGrid

    If c_Parte == "C"
        o_Struct := o_StCab
    ElseIf c_Parte == "V"
        o_Struct := o_StGrav
    EndIf
Return o_Struct

/*/{Protheus.doc} CarrTmp
    Carga do submodelo a partir da tabela temporária.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Sub, object, submodelo
    @return a_Reg, array, registros carregados
/*/
Static Function CarrTmp(o_Sub)
Return FWLoadByAlias(o_Sub, o_TmpTab:GetAlias(), o_TmpTab:GetRealName())

/*/{Protheus.doc} AtivaMod
    Na abertura da tela, preenche o operador com o técnico vinculado ao usuário.
    Depois de uma gravação, a tela reabre limpa mantendo o operador e a data de
    consulta usados (c_UltOper e d_UltCons).
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Model, object, modelo ativo
/*/
Static Function AtivaMod(o_Model)
    Local a_Tec := {}

    If !Empty(d_UltCons)
        o_Model:SetValue("CABID", "TMP_DTCONS", d_UltCons)
    EndIf

    If !Empty(c_UltOper)
        o_Model:SetValue("CABID", "TMP_OPER", c_UltOper)
    Else
        a_Tec := TecUsuario()
        If !Empty(a_Tec)
            o_Model:SetValue("CABID", "TMP_OPER", a_Tec[1])
        EndIf
    EndIf
Return Nil

/*/{Protheus.doc} BlocoValid
    Retorna o bloco de validação do campo, quando houver.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param c_Id, character, id do campo
    @return b_Valid, codeblock, bloco de validação ou Nil
/*/
Static Function BlocoValid(c_Id)
    Local b_Valid := Nil

    Do Case
        Case c_Id == "TMP_OPER"
            b_Valid := {|o_Sub, c_Cpo, x_Val| VldOper(o_Sub, x_Val) .And. CarrGrav(o_Sub:GetModel(), x_Val, o_Sub:GetValue("TMP_DTCONS"))}
        Case c_Id == "TMP_DTCONS"
            b_Valid := {|o_Sub, c_Cpo, x_Val| CarrGrav(o_Sub:GetModel(), o_Sub:GetValue("TMP_OPER"), x_Val)}
        Case c_Id == "TMP_PROJ"
            b_Valid := {|o_Sub, c_Cpo, x_Val| VldProj(o_Sub, x_Val)}
        Case c_Id == "TMP_NUMOS"
            b_Valid := {|o_Sub, c_Cpo, x_Val| VldOS(o_Sub, x_Val)}
        Case c_Id == "TMP_TAREFA"
            b_Valid := {|o_Sub, c_Cpo, x_Val| VldTarefa(o_Sub, x_Val)}
        Case c_Id == "TMP_TPHOR"
            b_Valid := {|o_Sub, c_Cpo, x_Val| VldTpHor(o_Sub, x_Val)}
        Case c_Id $ "TMP_DTINI/TMP_HRINI/TMP_DTFIM/TMP_HRFIM"
            b_Valid := {|o_Sub, c_Cpo, x_Val| VldPeriodo(o_Sub, c_Cpo, x_Val)}
    EndCase
Return b_Valid

/*/{Protheus.doc} VldOper
    Valida o operador (AA1) e carrega o nome. Operador inexistente limpa o
    nome e a grade de consulta.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Sub, object, submodelo do cabeçalho
    @param c_Oper, character, código do técnico
    @return l_Ret, logical, .T. quando válido
/*/
Static Function VldOper(o_Sub, c_Oper)
    Local a_Area := GetArea()
    Local l_Ret  := .T.

    If Empty(c_Oper)
        o_Sub:LoadValue("TMP_NOMOPE", "")
        RestArea(a_Area)
        Return l_Ret
    EndIf

    AA1->(DbSetOrder(1))
    If !AA1->(MsSeek(xFilial("AA1") + c_Oper))
        o_Sub:LoadValue("TMP_NOMOPE", "")
        CarrGrav(o_Sub:GetModel(), "", CToD(""))
        l_Ret := Erro(o_Sub, "Operador " + AllTrim(c_Oper) + " não encontrado.", ;
                      "Use a consulta (F3) para selecionar o atendente.")
    Else
        o_Sub:LoadValue("TMP_NOMOPE", AA1->AA1_NOMTEC)
    EndIf

    RestArea(a_Area)
Return l_Ret

/*/{Protheus.doc} VldProj
    Valida o projeto (ABH_PROJET) e carrega o cliente.
    Se a O.S. da linha não pertencer ao novo projeto, ela é limpa e o usuário
    é avisado.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Sub, object, submodelo da grade
    @param c_Proj, character, projeto informado
    @return l_Ret, logical, .T. quando válido
/*/
Static Function VldProj(o_Sub, c_Proj)
    Local a_Area  := GetArea()
    Local l_Ret   := .T.
    Local c_Alias := ""
    Local c_NumOS := o_Sub:GetValue("TMP_NUMOS")

    If Empty(c_Proj)
        o_Sub:LoadValue("TMP_PROJET", "")
        o_Sub:LoadValue("TMP_CODCLI", "")
        o_Sub:LoadValue("TMP_LOJA"  , "")
        o_Sub:LoadValue("TMP_NOMCLI", "")
        If !Empty(c_NumOS)
            o_Sub:LoadValue("TMP_NUMOS", "")
            FWAlertWarning("O projeto foi apagado e a O.S. " + AllTrim(c_NumOS) + " também. Informe o projeto e a O.S. novamente.", c_Titulo)
        EndIf
        RestArea(a_Area)
        Return l_Ret
    EndIf

    c_Alias := GetNextAlias()
    BeginSQL Alias c_Alias
        SELECT ABH.ABH_PROJET, ABH.ABH_CODCLI, ABH.ABH_LOJA
        FROM %table:ABH% ABH
        WHERE ABH.ABH_FILIAL = %xfilial:ABH%
        AND ABH.ABH_PROJET = %exp:c_Proj%
        AND ABH.%notDel%
    EndSQL

    If (c_Alias)->(EOF())
        l_Ret := Erro(o_Sub, "Projeto " + AllTrim(c_Proj) + " não encontrado.", ;
                      "Informe o código completo do projeto ou use a consulta (F3).")
    Else
        o_Sub:LoadValue("TMP_PROJET", (c_Alias)->ABH_PROJET)
        o_Sub:LoadValue("TMP_CODCLI", (c_Alias)->ABH_CODCLI)
        o_Sub:LoadValue("TMP_LOJA"  , (c_Alias)->ABH_LOJA)
        o_Sub:LoadValue("TMP_NOMCLI", Posicione("SA1", 1, xFilial("SA1") + (c_Alias)->ABH_CODCLI + (c_Alias)->ABH_LOJA, "A1_NOME"))

        If !Empty(c_NumOS) .And. !OSDoProj(c_NumOS, (c_Alias)->ABH_PROJET)
            o_Sub:LoadValue("TMP_NUMOS", "")
            FWAlertWarning("A O.S. " + AllTrim(c_NumOS) + " não pertence ao projeto " + AllTrim(c_Proj) + ;
                           " e foi apagada. Informe a O.S. novamente.", c_Titulo)
        EndIf
    EndIf

    (c_Alias)->(DbCloseArea())

    RestArea(a_Area)
Return l_Ret

/*/{Protheus.doc} VldOS
    Valida a O.S.: exige o projeto informado antes, e a O.S. deve pertencer ao
    projeto da linha e não estar encerrada.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Sub, object, submodelo da grade
    @param c_NumOS, character, número da O.S.
    @return l_Ret, logical, .T. quando válida
/*/
Static Function VldOS(o_Sub, c_NumOS)
    Local l_Ret := .T.

    If Empty(c_NumOS)
        Return l_Ret
    EndIf

    If Empty(o_Sub:GetValue("TMP_PROJ"))
        l_Ret := Erro(o_Sub, "Informe o Projeto antes da Ordem de Serviço.", ;
                      "Preencha a coluna Projeto da linha e depois a O.S.")
    ElseIf !OSDoProj(c_NumOS, o_Sub:GetValue("TMP_PROJET"))
        l_Ret := Erro(o_Sub, "O.S. " + AllTrim(c_NumOS) + " não encontrada, encerrada ou de outro projeto (" + ;
                      AllTrim(o_Sub:GetValue("TMP_PROJ")) + ").", ;
                      "Use a consulta (F3) para ver as O.S. abertas do projeto.")
    EndIf
Return l_Ret

/*/{Protheus.doc} OSDoProj
    Indica se a O.S. existe, pertence ao projeto e não está encerrada.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param c_NumOS, character, número da O.S.
    @param c_Projet, character, código nativo do projeto (ABH_PROJET)
    @return l_Ret, logical, .T. quando a O.S. é do projeto e está aberta
/*/
Static Function OSDoProj(c_NumOS, c_Projet)
    Local a_Area := GetArea()
    Local l_Ret  := .F.

    AB6->(DbSetOrder(1))
    If AB6->(MsSeek(xFilial("AB6") + c_NumOS))
        l_Ret := AllTrim(AB6->AB6_PROJET) == AllTrim(c_Projet) .And. AB6->AB6_STATUS <> "E"
    EndIf

    RestArea(a_Area)
Return l_Ret

/*/{Protheus.doc} VldTarefa
    Valida a tarefa (Z11 ativa) e carrega a descrição.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Sub, object, submodelo da grade
    @param c_Tarefa, character, código da tarefa
    @return l_Ret, logical, .T. quando válida
/*/
Static Function VldTarefa(o_Sub, c_Tarefa)
    Local a_Area := GetArea()
    Local l_Ret  := .T.

    If Empty(c_Tarefa)
        o_Sub:LoadValue("TMP_DESTAR", "")
        RestArea(a_Area)
        Return l_Ret
    EndIf

    Z11->(DbSetOrder(1))
    If !Z11->(MsSeek(xFilial("Z11") + c_Tarefa)) .Or. Z11->Z11_MSBLQL == "1"
        l_Ret := Erro(o_Sub, "Tarefa " + AllTrim(c_Tarefa) + " não encontrada ou bloqueada.", ;
                      "Use a consulta (F3) para selecionar uma tarefa ativa.")
    Else
        o_Sub:LoadValue("TMP_DESTAR", Z11->Z11_DESCRI)
    EndIf

    RestArea(a_Area)
Return l_Ret

/*/{Protheus.doc} VldTpHor
    Valida o tipo de hora (Z12 ativo).
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Sub, object, submodelo da grade
    @param c_Tipo, character, código do tipo de hora
    @return l_Ret, logical, .T. quando válido
/*/
Static Function VldTpHor(o_Sub, c_Tipo)
    Local a_Area := GetArea()
    Local l_Ret  := .T.

    If !Empty(c_Tipo)
        Z12->(DbSetOrder(1))
        If !Z12->(MsSeek(xFilial("Z12") + c_Tipo)) .Or. Z12->Z12_MSBLQL == "1"
            l_Ret := Erro(o_Sub, "Tipo de hora " + AllTrim(c_Tipo) + " não encontrado ou bloqueado.", ;
                          "Use a consulta (F3) para selecionar um tipo de hora ativo.")
        EndIf
    EndIf

    RestArea(a_Area)
Return l_Ret

/*/{Protheus.doc} VldPeriodo
    Validação ao sair dos campos de data e hora da grade. Confere o formato da
    hora e, com o período completo, a regra de final maior que o inicial (só nos
    campos finais) e a sobreposição com outras linhas e com a AB9. O valor
    recusado não é aceito no campo.
    @type  function
    @author Lucas
    @since 04/12/2026
    @param o_Sub, object, submodelo da grade
    @param c_Cpo, character, campo validado
    @param x_Val, variant, valor informado
    @return l_Ret, logical, .T. quando válido
/*/
Static Function VldPeriodo(o_Sub, c_Cpo, x_Val)
    Local l_Ret   := .T.
    Local c_Msg   := ""
    Local c_Sol   := ""
    Local d_Ini   := If(c_Cpo == "TMP_DTINI", x_Val, o_Sub:GetValue("TMP_DTINI"))
    Local c_HrIni := If(c_Cpo == "TMP_HRINI", x_Val, o_Sub:GetValue("TMP_HRINI"))
    Local d_Fim   := If(c_Cpo == "TMP_DTFIM", x_Val, o_Sub:GetValue("TMP_DTFIM"))
    Local c_HrFim := If(c_Cpo == "TMP_HRFIM", x_Val, o_Sub:GetValue("TMP_HRFIM"))
    Local c_Oper  := o_Sub:GetModel():GetValue("CABID", "TMP_OPER")

    If c_Cpo $ "TMP_HRINI/TMP_HRFIM" .And. !Empty(StrTran(x_Val, ":", "")) .And. !HoraOk(x_Val)
        l_Ret := Erro(o_Sub, "Hora inválida: " + x_Val + ".", "Informe a hora de 00:00 a 23:59.")
        Return l_Ret
    EndIf

    If c_Cpo == "TMP_DTINI" .And. Empty(d_Fim)
        d_Fim := d_Ini
    EndIf

    If !Empty(d_Ini) .And. !Empty(d_Fim) .And. HoraOk(c_HrIni) .And. HoraOk(c_HrFim)
        If !ChecaPer(o_Sub, o_Sub:GetLine(), c_Oper, d_Ini, c_HrIni, d_Fim, c_HrFim, c_Cpo $ "TMP_DTFIM/TMP_HRFIM", @c_Msg, @c_Sol)
            l_Ret := Erro(o_Sub, c_Msg, c_Sol)
        EndIf
    EndIf
Return l_Ret

/*/{Protheus.doc} Erro
    Registra o erro de validação no modelo, para o MVC mostrar uma única
    mensagem com problema e solução.
    @type  function
    @author Lucas
    @since 04/12/2026
    @param o_Sub, object, submodelo validado
    @param c_Msg, character, problema
    @param c_Sol, character, solução
    @return l_Ret, logical, sempre .F.
/*/
Static Function Erro(o_Sub, c_Msg, c_Sol)
    Local l_Ret := .F.

    o_Sub:GetModel():SetErrorMessage(o_Sub:GetId(), Nil, o_Sub:GetId(), Nil, "FSTECM01", c_Msg, c_Sol)
Return l_Ret

/*/{Protheus.doc} LinhaOk
    Validação da linha da grade: campos completos, período válido e sem
    sobreposição com outras linhas ou com apontamentos gravados na AB9.
    Linhas em branco são ignoradas.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Grd, object, submodelo da grade
    @return l_Ret, logical, .T. quando a linha é válida
/*/
Static Function LinhaOk(o_Grd)
    Local l_Ret  := .T.
    Local n_Lin  := o_Grd:GetLine()
    Local c_Oper := o_Grd:GetModel():GetValue("CABID", "TMP_OPER")
    Local c_Msg  := ""
    Local c_Sol  := ""

    If !o_Grd:IsDeleted(n_Lin) .And. !LinhaVazia(o_Grd, n_Lin)
        If !ValidaLin(o_Grd, n_Lin, c_Oper, @c_Msg, @c_Sol)
            l_Ret := Erro(o_Grd, c_Msg, c_Sol)
        EndIf
    EndIf
Return l_Ret

/*/{Protheus.doc} LinhaVazia
    Indica se a linha da grade está totalmente em branco.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Grd, object, submodelo da grade
    @param n_Lin, numeric, linha
    @return l_Ret, logical, .T. quando nenhum campo editável foi preenchido
/*/
Static Function LinhaVazia(o_Grd, n_Lin)
    Local l_Ret := .T.
    Local a_Cpo := {"TMP_PROJ", "TMP_NUMOS", "TMP_TAREFA", "TMP_TPHOR", "TMP_DTINI", "TMP_HRINI", "TMP_DTFIM", "TMP_HRFIM"}
    Local n_X   := 0

    For n_X := 1 To Len(a_Cpo)
        If !Empty(StrTran(cValToChar(o_Grd:GetValue(a_Cpo[n_X], n_Lin)), ":", ""))
            l_Ret := .F.
            Exit
        EndIf
    Next n_X
Return l_Ret

/*/{Protheus.doc} ValidaLin
    Valida uma linha preenchida da grade: campos completos e período (ChecaPer).
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Grd, object, submodelo da grade
    @param n_Lin, numeric, linha
    @param c_Oper, character, técnico do cabeçalho
    @param c_Msg, character, problema (por referência)
    @param c_Sol, character, solução (por referência)
    @return l_Ret, logical, .T. quando válida
/*/
Static Function ValidaLin(o_Grd, n_Lin, c_Oper, c_Msg, c_Sol)
    Local l_Ret   := .T.
    Local d_Ini   := o_Grd:GetValue("TMP_DTINI", n_Lin)
    Local c_HrIni := o_Grd:GetValue("TMP_HRINI", n_Lin)
    Local d_Fim   := o_Grd:GetValue("TMP_DTFIM", n_Lin)
    Local c_HrFim := o_Grd:GetValue("TMP_HRFIM", n_Lin)

    If Empty(o_Grd:GetValue("TMP_PROJ", n_Lin)) .Or. Empty(o_Grd:GetValue("TMP_NUMOS", n_Lin)) .Or. ;
       Empty(o_Grd:GetValue("TMP_TAREFA", n_Lin)) .Or. Empty(o_Grd:GetValue("TMP_TPHOR", n_Lin)) .Or. ;
       Empty(d_Ini) .Or. Empty(d_Fim) .Or. !HoraOk(c_HrIni) .Or. !HoraOk(c_HrFim)
        c_Msg := "Linha " + cValToChar(n_Lin) + ": preencha todos os campos."
        c_Sol := "Informe projeto, O.S., tarefa, tipo de hora e as datas e horas inicial e final."
        l_Ret := .F.
        Return l_Ret
    EndIf

    l_Ret := ChecaPer(o_Grd, n_Lin, c_Oper, d_Ini, c_HrIni, d_Fim, c_HrFim, .T., @c_Msg, @c_Sol)
Return l_Ret

/*/{Protheus.doc} ChecaPer
    Regras do período de uma linha: final maior que o inicial e sem sobreposição
    com as outras linhas da grade nem com apontamentos já gravados na AB9.
    @type  function
    @author Lucas
    @since 04/12/2026
    @param o_Grd, object, submodelo da grade
    @param n_Lin, numeric, linha validada (ignorada na comparação entre linhas)
    @param c_Oper, character, técnico do cabeçalho
    @param d_Ini, date, data inicial
    @param c_HrIni, character, hora inicial
    @param d_Fim, date, data final
    @param c_HrFim, character, hora final
    @param l_Ordem, logical, .T. para exigir final maior que o inicial
    @param c_Msg, character, problema (por referência)
    @param c_Sol, character, solução (por referência)
    @return l_Ret, logical, .T. quando o período é válido
/*/
Static Function ChecaPer(o_Grd, n_Lin, c_Oper, d_Ini, c_HrIni, d_Fim, c_HrFim, l_Ordem, c_Msg, c_Sol)
    Local l_Ret  := .T.
    Local n_Ini  := MinAbs(d_Ini, c_HrIni)
    Local n_Fim  := MinAbs(d_Fim, c_HrFim)
    Local n_Out  := 0
    Local a_Grav := {}
    Local n_X    := 0

    If n_Fim <= n_Ini
        If l_Ordem
            c_Msg := "Linha " + cValToChar(n_Lin) + ": data/hora final deve ser maior que a inicial."
            c_Sol := "Informe data e hora finais posteriores a " + DToC(d_Ini) + " " + c_HrIni + "."
            l_Ret := .F.
        EndIf
        Return l_Ret
    EndIf

    For n_Out := 1 To o_Grd:Length()
        If n_Out == n_Lin .Or. o_Grd:IsDeleted(n_Out) .Or. Empty(o_Grd:GetValue("TMP_DTINI", n_Out)) .Or. ;
           Empty(o_Grd:GetValue("TMP_DTFIM", n_Out)) .Or. !HoraOk(o_Grd:GetValue("TMP_HRINI", n_Out)) .Or. ;
           !HoraOk(o_Grd:GetValue("TMP_HRFIM", n_Out))
            Loop
        EndIf

        If n_Ini < MinAbs(o_Grd:GetValue("TMP_DTFIM", n_Out), o_Grd:GetValue("TMP_HRFIM", n_Out)) .And. ;
           MinAbs(o_Grd:GetValue("TMP_DTINI", n_Out), o_Grd:GetValue("TMP_HRINI", n_Out)) < n_Fim
            c_Msg := "Bloqueado: o período da linha " + cValToChar(n_Lin) + " conflita com a linha " + cValToChar(n_Out) + ;
                     " (" + DToC(o_Grd:GetValue("TMP_DTINI", n_Out)) + " " + o_Grd:GetValue("TMP_HRINI", n_Out) + " a " + ;
                     DToC(o_Grd:GetValue("TMP_DTFIM", n_Out)) + " " + o_Grd:GetValue("TMP_HRFIM", n_Out) + ")."
            c_Sol := "Ajuste o período para não coincidir com a linha " + cValToChar(n_Out) + "."
            l_Ret := .F.
            Return l_Ret
        EndIf
    Next n_Out

    a_Grav := BuscaAB9(c_Oper, d_Ini, d_Fim)
    For n_X := 1 To Len(a_Grav)
        If n_Ini < a_Grav[n_X][2] .And. a_Grav[n_X][1] < n_Fim
            c_Msg := "Bloqueado: a linha " + cValToChar(n_Lin) + " conflita com apontamento já gravado de " + ;
                     DToC(a_Grav[n_X][3]) + " " + a_Grav[n_X][4] + " a " + DToC(a_Grav[n_X][5]) + " " + a_Grav[n_X][6] + ;
                     " (O.S. " + AllTrim(a_Grav[n_X][7]) + ")."
            c_Sol := "Ajuste o período. Os apontamentos já gravados aparecem na grade de consulta."
            l_Ret := .F.
            Exit
        EndIf
    Next n_X
Return l_Ret

/*/{Protheus.doc} BuscaAB9
    Apontamentos já gravados na AB9 para o técnico que tocam o intervalo de datas.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param c_Oper, character, técnico (AB9_CODTEC)
    @param d_Ini, date, data inicial do intervalo
    @param d_Fim, date, data final do intervalo
    @return a_Grav, array, {minuto inicial, minuto final, data ini, hora ini, data fim, hora fim, O.S., tipo de hora}
/*/
Static Function BuscaAB9(c_Oper, d_Ini, d_Fim)
    Local a_Area  := GetArea()
    Local a_Grav  := {}
    Local c_Alias := GetNextAlias()
    Local c_DtIni := DToS(d_Ini)
    Local c_DtFim := DToS(d_Fim)

    BeginSQL Alias c_Alias
        column AB9_DTINI as Date
        column AB9_DTFIM as Date
        SELECT AB9.AB9_NUMOS, AB9.AB9_DTINI, AB9.AB9_HRINI, AB9.AB9_DTFIM, AB9.AB9_HRFIM, AB9.AB9_XTPHOR
        FROM %table:AB9% AB9
        WHERE AB9.AB9_FILIAL = %xfilial:AB9%
        AND AB9.AB9_CODTEC = %exp:c_Oper%
        AND AB9.AB9_DTINI <= %exp:c_DtFim%
        AND AB9.AB9_DTFIM >= %exp:c_DtIni%
        AND AB9.%notDel%
    EndSQL

    While !(c_Alias)->(EOF())
        If HoraOk((c_Alias)->AB9_HRINI) .And. HoraOk((c_Alias)->AB9_HRFIM)
            AAdd(a_Grav, {MinAbs((c_Alias)->AB9_DTINI, (c_Alias)->AB9_HRINI), ;
                          MinAbs((c_Alias)->AB9_DTFIM, (c_Alias)->AB9_HRFIM), ;
                          (c_Alias)->AB9_DTINI, (c_Alias)->AB9_HRINI, ;
                          (c_Alias)->AB9_DTFIM, (c_Alias)->AB9_HRFIM, ;
                          (c_Alias)->AB9_NUMOS, (c_Alias)->AB9_XTPHOR})
        EndIf
        (c_Alias)->(DbSkip())
    EndDo

    (c_Alias)->(DbCloseArea())

    RestArea(a_Area)
Return a_Grav

/*/{Protheus.doc} CarrGrav
    Recarrega a grade de consulta (GRAVID) com os apontamentos já gravados do
    operador na data de consulta. Chamada ao alterar o operador ou a data.
    @type  function
    @author Lucas
    @since 03/12/2026
    @param o_Model, object, modelo ativo
    @param c_Oper, character, técnico (AB9_CODTEC)
    @param d_Data, date, data de consulta
    @return l_Ret, logical, sempre .T. (a consulta não bloqueia o campo)
/*/
Static Function CarrGrav(o_Model, c_Oper, d_Data)
    Local l_Ret  := .T.
    Local o_Grv  := o_Model:GetModel("GRAVID")
    Local o_View := FWViewActive()
    Local a_Cpo  := {"TMP_GNUMOS", "TMP_GSEQ", "TMP_GPROJ", "TMP_GTAREF", "TMP_GDESTA", "TMP_GTPHOR", ;
                     "TMP_GDESTP", "TMP_GDTINI", "TMP_GHRINI", "TMP_GDTFIM", "TMP_GHRFIM", "TMP_GTOTAL"}
    Local a_Reg  := {}
    Local n_X    := 0
    Local n_Y    := 0

    If !Empty(c_Oper) .And. !Empty(d_Data)
        a_Reg := ListaAB9(c_Oper, d_Data)
    EndIf

    o_Grv:SetNoInsertLine(.F.)
    o_Grv:SetNoUpdateLine(.F.)
    o_Grv:ClearData(.F., .T.)

    For n_X := 1 To Len(a_Reg)
        If n_X > 1
            o_Grv:AddLine()
        EndIf
        For n_Y := 1 To Len(a_Cpo)
            o_Grv:LoadValue(a_Cpo[n_Y], a_Reg[n_X][n_Y])
        Next n_Y
    Next n_X

    o_Grv:GoLine(1)
    o_Grv:SetNoInsertLine(.T.)
    o_Grv:SetNoUpdateLine(.T.)

    If o_View <> Nil .And. o_View:IsActive()
        o_View:Refresh("VIEW_GRAV")
    EndIf
Return l_Ret

/*/{Protheus.doc} ListaAB9
    Apontamentos (AB9) do técnico que tocam a data informada, com projeto da
    O.S. e descrições da tarefa e do tipo de hora, para a grade de consulta.
    @type  function
    @author Lucas
    @since 03/12/2026
    @param c_Oper, character, técnico (AB9_CODTEC)
    @param d_Data, date, data de consulta
    @return a_Reg, array, registros na ordem dos campos TMP_G* da grade de consulta
/*/
Static Function ListaAB9(c_Oper, d_Data)
    Local a_Area  := GetArea()
    Local a_Reg   := {}
    Local c_Alias := GetNextAlias()
    Local c_Data  := DToS(d_Data)

    BeginSQL Alias c_Alias
        column AB9_DTINI as Date
        column AB9_DTFIM as Date
        SELECT AB9.AB9_NUMOS, AB9.AB9_SEQ, AB9.AB9_DTINI, AB9.AB9_HRINI, AB9.AB9_DTFIM, AB9.AB9_HRFIM,
               AB9.AB9_TOTFAT, AB9.AB9_XTAREF, AB9.AB9_XTPHOR,
               COALESCE(AB6.AB6_PROJET, ' ') AB6_PROJET,
               COALESCE(Z11.Z11_DESCRI, ' ') Z11_DESCRI,
               COALESCE(Z12.Z12_DESCRI, ' ') Z12_DESCRI
        FROM %table:AB9% AB9
        LEFT JOIN %table:AB6% AB6
               ON AB6.AB6_FILIAL = %xfilial:AB6%
              AND AB6.AB6_NUMOS  = SUBSTRING(AB9.AB9_NUMOS, 1, 6)
              AND AB6.%notDel%
        LEFT JOIN %table:Z11% Z11
               ON Z11.Z11_FILIAL = %xfilial:Z11%
              AND Z11.Z11_CODIGO = AB9.AB9_XTAREF
              AND Z11.%notDel%
        LEFT JOIN %table:Z12% Z12
               ON Z12.Z12_FILIAL = %xfilial:Z12%
              AND Z12.Z12_CODIGO = AB9.AB9_XTPHOR
              AND Z12.%notDel%
        WHERE AB9.AB9_FILIAL = %xfilial:AB9%
        AND AB9.AB9_CODTEC = %exp:c_Oper%
        AND AB9.AB9_DTINI <= %exp:c_Data%
        AND AB9.AB9_DTFIM >= %exp:c_Data%
        AND AB9.%notDel%
        ORDER BY AB9.AB9_DTINI, AB9.AB9_HRINI
    EndSQL

    While !(c_Alias)->(EOF())
        AAdd(a_Reg, {(c_Alias)->AB9_NUMOS, (c_Alias)->AB9_SEQ, (c_Alias)->AB6_PROJET, ;
                     (c_Alias)->AB9_XTAREF, (c_Alias)->Z11_DESCRI, ;
                     (c_Alias)->AB9_XTPHOR, (c_Alias)->Z12_DESCRI, ;
                     (c_Alias)->AB9_DTINI, (c_Alias)->AB9_HRINI, ;
                     (c_Alias)->AB9_DTFIM, (c_Alias)->AB9_HRFIM, (c_Alias)->AB9_TOTFAT})
        (c_Alias)->(DbSkip())
    EndDo

    (c_Alias)->(DbCloseArea())

    RestArea(a_Area)
Return a_Reg

/*/{Protheus.doc} ConfTela
    Confirmação da tela: valida todas as linhas, exige agenda do técnico para
    a O.S. em cada dia do período (PETEC01) e mostra o resumo da jornada.
    @type  function
    @author Lucas
    @since 02/12/2026
    @return l_Ret, logical, .T. quando o usuário confirma o resumo
/*/
Static Function ConfTela()
    Local o_Model := FWModelActive()
    Local o_Grd   := o_Model:GetModel("GRIDID")
    Local c_Oper  := o_Model:GetValue("CABID", "TMP_OPER")
    Local a_Itens := {}
    Local c_Msg   := ""
    Local c_Sol   := ""
    Local n_Lin   := 0
    Local n_Dia   := 0
    Local d_Ini   := CToD("")
    Local d_Fim   := CToD("")
    Local c_NumOS := ""
    Local l_Ret   := .T.

    If Empty(c_Oper)
        FWAlertError("Informe o Operador.", c_Titulo)
        l_Ret := .F.
        Return l_Ret
    EndIf

    For n_Lin := 1 To o_Grd:Length()
        If o_Grd:IsDeleted(n_Lin) .Or. LinhaVazia(o_Grd, n_Lin)
            Loop
        EndIf

        If !ValidaLin(o_Grd, n_Lin, c_Oper, @c_Msg, @c_Sol)
            FWAlertError(c_Msg + CRLF + c_Sol, c_Titulo)
            l_Ret := .F.
            Return l_Ret
        EndIf

        d_Ini   := o_Grd:GetValue("TMP_DTINI", n_Lin)
        d_Fim   := o_Grd:GetValue("TMP_DTFIM", n_Lin)
        c_NumOS := o_Grd:GetValue("TMP_NUMOS", n_Lin)

        For n_Dia := 0 To d_Fim - d_Ini
            If !U_PETEC01(c_NumOS, c_Oper, d_Ini + n_Dia, @c_Msg)
                FWAlertError("Linha " + cValToChar(n_Lin) + ": " + c_Msg, "Tecnico Divergente da Agenda")
                l_Ret := .F.
                Return l_Ret
            EndIf
        Next n_Dia

        AAdd(a_Itens, {MinAbs(d_Ini, o_Grd:GetValue("TMP_HRINI", n_Lin)), ;
                       MinAbs(d_Fim, o_Grd:GetValue("TMP_HRFIM", n_Lin)), ;
                       d_Ini, d_Fim, o_Grd:GetValue("TMP_TPHOR", n_Lin)})
    Next n_Lin

    If Empty(a_Itens)
        FWAlertError("Informe ao menos um apontamento.", c_Titulo)
        l_Ret := .F.
        Return l_Ret
    EndIf

    l_Ret := Resumo(c_Oper, o_Model:GetValue("CABID", "TMP_NOMOPE"), a_Itens)
Return l_Ret

/*/{Protheus.doc} Resumo
    Mostra, por dia, a jornada (calendário MV_XCALPAD), as horas por tipo de hora,
    as horas ociosas e a situação, somando os apontamentos da tela com os já
    gravados do técnico nos mesmos dias. Horas ociosas = jornada menos as horas
    dos tipos que contam para a jornada (Z12_JORNAD = 1).
    @type  function
    @author Lucas
    @since 02/12/2026
    @param c_Oper, character, técnico
    @param c_NomOper, character, nome do técnico
    @param a_Itens, array, apontamentos da tela {min ini, min fim, data ini, data fim, tipo}
    @return l_Ret, logical, .T. quando o usuário confirma
/*/
Static Function Resumo(c_Oper, c_NomOper, a_Itens)
    Local a_Area    := GetArea()
    Local l_Ret     := .F.
    Local c_CalPad  := SuperGetMv("MV_XCALPAD", .F., "001")
    Local a_Tipos   := TiposHora()
    Local a_Dias    := {}
    Local a_Grav    := {}
    Local a_Cabec   := {}
    Local a_Linhas  := {}
    Local a_Total   := {}
    Local a_Lin     := {}
    Local d_Menor   := a_Itens[1][3]
    Local d_Maior   := a_Itens[1][4]
    Local n_Ocio    := 0
    Local n_X       := 0
    Local n_Y       := 0
    Local c_Situac  := ""
    Local c_Info    := ""
    Local c_Obs     := ""
    Local o_Modal   := Nil
    Local o_PnlTop  := Nil
    Local o_PnlGrd  := Nil
    Local o_Lbx     := Nil

    AAdd(a_Tipos, {"", "SEM TIPO / OUTROS", .T.})

    For n_X := 1 To Len(a_Itens)
        d_Menor := Min(d_Menor, a_Itens[n_X][3])
        d_Maior := Max(d_Maior, a_Itens[n_X][4])
        SomaDias(@a_Dias, a_Tipos, a_Itens[n_X][1], a_Itens[n_X][2], a_Itens[n_X][3], a_Itens[n_X][4], a_Itens[n_X][5], .F., .T.)
    Next n_X

    a_Grav := BuscaAB9(c_Oper, d_Menor, d_Maior)
    For n_X := 1 To Len(a_Grav)
        SomaDias(@a_Dias, a_Tipos, a_Grav[n_X][1], a_Grav[n_X][2], a_Grav[n_X][3], a_Grav[n_X][5], a_Grav[n_X][8], .T., .F.)
    Next n_X

    ASort(a_Dias, Nil, Nil, {|x, y| x[1] < y[1]})

    AAdd(a_Cabec, "Data")
    AAdd(a_Cabec, "Jornada")
    For n_Y := 1 To Len(a_Tipos)
        AAdd(a_Cabec, AllTrim(a_Tipos[n_Y][2]))
    Next n_Y
    AAdd(a_Cabec, "Horas Ociosas")
    AAdd(a_Cabec, "Situação")

    a_Total := Array(Len(a_Tipos) + 2)
    AFill(a_Total, 0)

    For n_X := 1 To Len(a_Dias)
        a_Dias[n_X][2] := Round(U_CalcHr(c_CalPad, {a_Dias[n_X][1]}) * 60, 0)
        n_Ocio := Max(0, a_Dias[n_X][2] - a_Dias[n_X][4])

        a_Lin := {DToC(a_Dias[n_X][1]) + " (" + DiaSemana(a_Dias[n_X][1]) + ")", FmtHHMM(a_Dias[n_X][2])}
        For n_Y := 1 To Len(a_Tipos)
            AAdd(a_Lin, FmtHHMM(a_Dias[n_X][3][n_Y]))
            a_Total[n_Y + 1] += a_Dias[n_X][3][n_Y]
        Next n_Y
        AAdd(a_Lin, FmtHHMM(n_Ocio))

        c_Situac := FmtHHMM(a_Dias[n_X][4]) + " apontadas"
        If a_Dias[n_X][4] > a_Dias[n_X][2]
            c_Situac += ", excedeu a jornada em " + FmtHHMM(a_Dias[n_X][4] - a_Dias[n_X][2])
        ElseIf n_Ocio > 0
            c_Situac += ", " + FmtHHMM(n_Ocio) + " ociosas"
        Else
            c_Situac += ", jornada completa"
        EndIf
        If a_Dias[n_X][5] > 0
            c_Situac += " (inclui " + FmtHHMM(a_Dias[n_X][5]) + " já gravadas)"
        EndIf
        AAdd(a_Lin, c_Situac)

        a_Total[1] += a_Dias[n_X][2]
        a_Total[Len(a_Total)] += n_Ocio
        AAdd(a_Linhas, a_Lin)
    Next n_X

    a_Lin := {"Total", FmtHHMM(a_Total[1])}
    For n_Y := 1 To Len(a_Tipos)
        AAdd(a_Lin, FmtHHMM(a_Total[n_Y + 1]))
    Next n_Y
    AAdd(a_Lin, FmtHHMM(a_Total[Len(a_Total)]))
    AAdd(a_Lin, "")
    AAdd(a_Linhas, a_Lin)

    c_Info := "Operador: " + AllTrim(c_Oper) + " - " + AllTrim(c_NomOper) + "   |   Apontamentos: " + cValToChar(Len(a_Itens)) + ;
              "   |   Calendário: " + If(Empty(c_CalPad), "MV_XCALPAD não informado", c_CalPad)
    c_Obs  := "Horas Ociosas = Jornada - horas dos tipos que contam para a jornada, incluindo os apontamentos já gravados do operador na mesma data."

    o_Modal := FWDialogModal():New()
    o_Modal:SetEscClose(.T.)
    o_Modal:SetTitle("Resumo do Apontamento")
    o_Modal:SetSize(260, 620)
    o_Modal:CreateDialog()
    o_Modal:AddCloseButton({|| l_Ret := .F., o_Modal:oOwner:End()}, "Voltar")
    o_Modal:AddOkButton({|| l_Ret := .T., o_Modal:oOwner:End()}, "Confirmar")

    o_PnlTop := TPanel():New(0, 0, "", o_Modal:GetPanelMain(), Nil, .F., .F., Nil, Nil, 0, 30)
    o_PnlTop:Align := CONTROL_ALIGN_TOP
    TSay():New(004, 005, {|| c_Info}, o_PnlTop, Nil, Nil, Nil, Nil, Nil, .T., Nil, Nil, 600, 10)
    TSay():New(016, 005, {|| c_Obs} , o_PnlTop, Nil, Nil, Nil, Nil, Nil, .T., Nil, Nil, 600, 10)

    o_PnlGrd := TPanel():New(0, 0, "", o_Modal:GetPanelMain(), Nil, .F., .F., Nil, Nil, 0, 0)
    o_PnlGrd:Align := CONTROL_ALIGN_ALLCLIENT

    o_Lbx := TWBrowse():New(0, 0, 0, 0, Nil, a_Cabec, Nil, o_PnlGrd, Nil, Nil, Nil, Nil, Nil, Nil, Nil, Nil, Nil, Nil, Nil, .F., Nil, .T.)
    o_Lbx:Align := CONTROL_ALIGN_ALLCLIENT
    o_Lbx:SetArray(a_Linhas)
    o_Lbx:bLine := {|| a_Linhas[o_Lbx:nAt]}

    o_Modal:Activate()

    RestArea(a_Area)
Return l_Ret

/*/{Protheus.doc} SomaDias
    Distribui os minutos de um período pelos dias e acumula por tipo de hora.
    Estrutura de cada dia: {data, jornada, {minutos por tipo}, minutos que contam
    para a jornada, minutos já gravados que contam para a jornada}
    @type  function
    @author Lucas
    @since 02/12/2026
    @param a_Dias, array, acumulado por dia (por referência)
    @param a_Tipos, array, tipos de hora {código, descrição, conta jornada}; o último
    é a coluna "SEM TIPO / OUTROS", que recebe atendimentos sem tipo ou de tipo bloqueado
    @param n_Ini, numeric, minuto inicial
    @param n_Fim, numeric, minuto final
    @param d_Ini, date, data inicial
    @param d_Fim, date, data final
    @param c_Tipo, character, tipo de hora
    @param l_Gravado, logical, .T. para apontamento já gravado na AB9
    @param l_NovoDia, logical, .T. para incluir dias que ainda não estão no resumo
/*/
Static Function SomaDias(a_Dias, a_Tipos, n_Ini, n_Fim, d_Ini, d_Fim, c_Tipo, l_Gravado, l_NovoDia)
    Local n_Dia   := 0
    Local d_Dia   := CToD("")
    Local n_DIni  := 0
    Local n_Min   := 0
    Local n_Pos   := 0
    Local n_PosTp := AScan(a_Tipos, {|x| !Empty(x[1]) .And. x[1] == c_Tipo})
    Local l_Conta := ContaJorn(c_Tipo)
    Local a_PorTp := {}

    If n_PosTp == 0
        n_PosTp := Len(a_Tipos)
    EndIf

    For n_Dia := 0 To d_Fim - d_Ini
        d_Dia  := d_Ini + n_Dia
        n_DIni := MinAbs(d_Dia, "00:00")
        n_Min  := Min(n_Fim, n_DIni + 1440) - Max(n_Ini, n_DIni)

        If n_Min <= 0
            Loop
        EndIf

        n_Pos := AScan(a_Dias, {|x| x[1] == d_Dia})
        If n_Pos == 0
            If !l_NovoDia
                Loop
            EndIf
            a_PorTp := Array(Len(a_Tipos))
            AFill(a_PorTp, 0)
            AAdd(a_Dias, {d_Dia, 0, a_PorTp, 0, 0})
            n_Pos := Len(a_Dias)
        EndIf

        a_Dias[n_Pos][3][n_PosTp] += n_Min

        If l_Conta
            a_Dias[n_Pos][4] += n_Min
            If l_Gravado
                a_Dias[n_Pos][5] += n_Min
            EndIf
        EndIf
    Next n_Dia
Return Nil

/*/{Protheus.doc} TiposHora
    Tipos de hora ativos (Z12) para as colunas do resumo.
    @type  function
    @author Lucas
    @since 02/12/2026
    @return a_Tipos, array, {código, descrição, conta para a jornada}
/*/
Static Function TiposHora()
    Local a_Area  := GetArea()
    Local a_Tipos := {}
    Local c_Alias := GetNextAlias()

    BeginSQL Alias c_Alias
        SELECT Z12.Z12_CODIGO, Z12.Z12_DESCRI, Z12.Z12_JORNAD
        FROM %table:Z12% Z12
        WHERE Z12.Z12_FILIAL = %xfilial:Z12%
        AND Z12.Z12_MSBLQL <> '1'
        AND Z12.%notDel%
        ORDER BY Z12.Z12_CODIGO
    EndSQL

    While !(c_Alias)->(EOF())
        AAdd(a_Tipos, {(c_Alias)->Z12_CODIGO, (c_Alias)->Z12_DESCRI, (c_Alias)->Z12_JORNAD == "1"})
        (c_Alias)->(DbSkip())
    EndDo

    (c_Alias)->(DbCloseArea())

    RestArea(a_Area)
Return a_Tipos

/*/{Protheus.doc} ContaJorn
    Indica se o tipo de hora conta para a jornada. Atendimento sem tipo de hora
    (lançado direto no TECA460) é considerado hora de jornada.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param c_Tipo, character, tipo de hora
    @return l_Ret, logical, .T. quando conta para a jornada
/*/
Static Function ContaJorn(c_Tipo)
    Local l_Ret := .T.

    If !Empty(c_Tipo)
        l_Ret := Posicione("Z12", 1, xFilial("Z12") + c_Tipo, "Z12_JORNAD") == "1"
    EndIf
Return l_Ret

/*/{Protheus.doc} GravaAB9
    Commit do modelo: grava um atendimento (AB9) por linha pelo TECA460, no
    primeiro item (AB7) da O.S., como atendimento em aberto. Tudo numa única
    transação: se uma linha falhar, nenhuma é gravada. Depois de gravar, a tela
    reabre limpa com o mesmo operador e data de consulta.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Model, object, modelo ativo
    @return l_Ret, logical, .T. quando todas as linhas foram gravadas
/*/
Static Function GravaAB9(o_Model)
    Local a_Area   := GetArea()
    Local l_Ret    := .T.
    Local o_Grd    := o_Model:GetModel("GRIDID")
    Local c_Oper   := o_Model:GetValue("CABID", "TMP_OPER")
    Local n_ModBkp := nModulo
    Local n_Lin    := 0
    Local n_Grav   := 0
    Local a_Cab    := {}
    Local a_Item   := {}
    Local a_Log    := {}
    Local c_Erro   := ""
    Local c_NumOS  := ""
    Local c_OSItem := ""
    Local d_Ini    := CToD("")
    Local d_Fim    := CToD("")
    Local c_HrIni  := ""
    Local c_HrFim  := ""
    Local n_X      := 0

    Private lMsErroAuto    := .F.
    Private lMsHelpAuto    := .T.
    Private lAutoErrNoFile := .T.

    Begin Transaction
        For n_Lin := 1 To o_Grd:Length()
            If o_Grd:IsDeleted(n_Lin) .Or. LinhaVazia(o_Grd, n_Lin)
                Loop
            EndIf

            c_NumOS := o_Grd:GetValue("TMP_NUMOS", n_Lin)
            d_Ini   := o_Grd:GetValue("TMP_DTINI", n_Lin)
            d_Fim   := o_Grd:GetValue("TMP_DTFIM", n_Lin)
            c_HrIni := o_Grd:GetValue("TMP_HRINI", n_Lin)
            c_HrFim := o_Grd:GetValue("TMP_HRFIM", n_Lin)
            a_Item  := ItemOS(c_NumOS)

            If Empty(a_Item)
                c_Erro := "Linha " + cValToChar(n_Lin) + ": a O.S. " + AllTrim(c_NumOS) + " não possui itens (AB7)."
                l_Ret  := .F.
                DisarmTransaction()
                Exit
            EndIf

            c_OSItem := c_NumOS + a_Item[1]

            a_Cab := {}
            AAdd(a_Cab, {"AB9_NUMOS" , c_OSItem         , Nil})
            AAdd(a_Cab, {"AB9_SEQ"   , ProxSeq(c_OSItem), Nil})
            AAdd(a_Cab, {"AB9_CODTEC", c_Oper           , Nil})
            AAdd(a_Cab, {"AB9_DTCHEG", d_Ini            , Nil})
            AAdd(a_Cab, {"AB9_HRCHEG", c_HrIni          , Nil})
            AAdd(a_Cab, {"AB9_DTSAID", d_Fim            , Nil})
            AAdd(a_Cab, {"AB9_HRSAID", c_HrFim          , Nil})
            AAdd(a_Cab, {"AB9_DTINI" , d_Ini            , Nil})
            AAdd(a_Cab, {"AB9_HRINI" , c_HrIni          , Nil})
            AAdd(a_Cab, {"AB9_DTFIM" , d_Fim            , Nil})
            AAdd(a_Cab, {"AB9_HRFIM" , c_HrFim          , Nil})
            AAdd(a_Cab, {"AB9_CODPRB", a_Item[2]        , Nil})
            AAdd(a_Cab, {"AB9_TIPO"  , "2"              , Nil})
            AAdd(a_Cab, {"AB9_TOTFAT", FmtHHMM(MinAbs(d_Fim, c_HrFim) - MinAbs(d_Ini, c_HrIni)), Nil})
            AAdd(a_Cab, {"AB9_XTAREF", o_Grd:GetValue("TMP_TAREFA", n_Lin), Nil})
            AAdd(a_Cab, {"AB9_XTPHOR", o_Grd:GetValue("TMP_TPHOR", n_Lin) , Nil})

            lMsErroAuto := .F.
            nModulo     := 28
            MSExecAuto({|x, y, z| TECA460(x, y, z)}, a_Cab, {}, 3)
            nModulo     := n_ModBkp

            If lMsErroAuto
                a_Log  := GetAutoGRLog()
                c_Erro := "Linha " + cValToChar(n_Lin) + " (O.S. " + AllTrim(c_NumOS) + "):" + CRLF
                For n_X := 1 To Len(a_Log)
                    c_Erro += a_Log[n_X] + CRLF
                Next n_X
                l_Ret := .F.
                DisarmTransaction()
                Exit
            EndIf

            n_Grav++
        Next n_Lin
    End Transaction

    If l_Ret
        c_UltOper := c_Oper
        d_UltCons := o_Model:GetValue("CABID", "TMP_DTCONS")
    Else
        o_Model:SetErrorMessage("GRIDID", Nil, Nil, Nil, "FSTECM01", c_Erro, "Nenhum apontamento foi gravado. Corrija e confirme novamente.")
    EndIf

    RestArea(a_Area)
Return l_Ret

/*/{Protheus.doc} ItemOS
    Primeiro item (AB7) da O.S., onde o atendimento é gravado.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param c_NumOS, character, número da O.S.
    @return a_Item, array, {item, ocorrência} ou vazio se não houver item
/*/
Static Function ItemOS(c_NumOS)
    Local a_Area := GetArea()
    Local a_Item := {}

    AB7->(DbSetOrder(1))
    If AB7->(MsSeek(xFilial("AB7") + c_NumOS))
        a_Item := {AB7->AB7_ITEM, AB7->AB7_CODPRB}
    EndIf

    RestArea(a_Area)
Return a_Item

/*/{Protheus.doc} ProxSeq
    Próxima sequência de atendimento (AB9_SEQ) da O.S. + item.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param c_OSItem, character, O.S. + item (AB9_NUMOS)
    @return c_Seq, character, próxima sequência
/*/
Static Function ProxSeq(c_OSItem)
    Local a_Area  := GetArea()
    Local c_Seq   := StrZero(0, TamCpo("AB9_SEQ"))
    Local c_Alias := GetNextAlias()

    BeginSQL Alias c_Alias
        SELECT MAX(AB9.AB9_SEQ) AB9_SEQ
        FROM %table:AB9% AB9
        WHERE AB9.AB9_FILIAL = %xfilial:AB9%
        AND AB9.AB9_NUMOS = %exp:c_OSItem%
        AND AB9.%notDel%
    EndSQL

    If !(c_Alias)->(EOF()) .And. !Empty((c_Alias)->AB9_SEQ)
        c_Seq := (c_Alias)->AB9_SEQ
    EndIf

    (c_Alias)->(DbCloseArea())

    RestArea(a_Area)
Return Soma1(c_Seq)

/*/{Protheus.doc} LimpaTela
    Ação "Limpar tela": remove todas as linhas da grade.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_View, object, view ativa
/*/
Static Function LimpaTela(o_View)
    o_View:GetModel():GetModel("GRIDID"):ClearData(.F., .T.)
    o_View:Refresh()
Return Nil

/*/{Protheus.doc} EhMaster
    Indica se o usuário logado está no parâmetro FS_OPMASTR (IDs separados por /).
    @type  function
    @author Lucas
    @since 02/12/2026
    @return l_Ret, logical, .T. quando o usuário pode apontar por outro técnico
/*/
Static Function EhMaster()
    Local c_Lista := "/" + StrTran(StrTran(AllTrim(SuperGetMv("FS_OPMASTR", .F., "")), ";", "/"), " ", "") + "/"
Return ("/" + AllTrim(__cUserID) + "/") $ c_Lista

/*/{Protheus.doc} TecUsuario
    Técnico (AA1) vinculado ao usuário logado (AA1_CODUSR).
    @type  function
    @author Lucas
    @since 02/12/2026
    @return a_Tec, array, {código, nome} ou vazio quando não há vínculo
/*/
Static Function TecUsuario()
    Local a_Area  := GetArea()
    Local a_Tec   := {}
    Local c_Alias := GetNextAlias()
    Local c_User  := __cUserID

    BeginSQL Alias c_Alias
        SELECT AA1.AA1_CODTEC, AA1.AA1_NOMTEC
        FROM %table:AA1% AA1
        WHERE AA1.AA1_FILIAL = %xfilial:AA1%
        AND AA1.AA1_CODUSR = %exp:c_User%
        AND AA1.%notDel%
    EndSQL

    If !(c_Alias)->(EOF())
        a_Tec := {(c_Alias)->AA1_CODTEC, (c_Alias)->AA1_NOMTEC}
    EndIf

    (c_Alias)->(DbCloseArea())

    RestArea(a_Area)
Return a_Tec

/*/{Protheus.doc} HoraOk
    Indica se a hora está no formato hh:mm válido.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param c_Hora, character, hora
    @return l_Ret, logical, .T. quando válida
/*/
Static Function HoraOk(c_Hora)
    Local l_Ret := .F.

    If ValType(c_Hora) == "C" .And. Len(AllTrim(c_Hora)) == 5 .And. SubStr(c_Hora, 3, 1) == ":" .And. ;
       IsDigit(SubStr(c_Hora, 1, 1)) .And. IsDigit(SubStr(c_Hora, 2, 1)) .And. ;
       IsDigit(SubStr(c_Hora, 4, 1)) .And. IsDigit(SubStr(c_Hora, 5, 1))
        l_Ret := Val(Left(c_Hora, 2)) <= 23 .And. Val(Right(c_Hora, 2)) <= 59
    EndIf
Return l_Ret

/*/{Protheus.doc} MinAbs
    Converte data + hora em minutos corridos, para comparar períodos.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param d_Data, date, data
    @param c_Hora, character, hora hh:mm
    @return n_Min, numeric, minutos desde 01/01/2000 00:00
/*/
Static Function MinAbs(d_Data, c_Hora)
Return (d_Data - SToD("20000101")) * 1440 + Val(Left(c_Hora, 2)) * 60 + Val(Right(c_Hora, 2))

/*/{Protheus.doc} FmtHHMM
    Formata minutos como hh:mm.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param n_Min, numeric, minutos
    @return c_Ret, character, horas no formato hh:mm
/*/
Static Function FmtHHMM(n_Min)
    Local c_Hor := cValToChar(Int(n_Min / 60))
Return If(Len(c_Hor) < 2, "0" + c_Hor, c_Hor) + ":" + StrZero(Mod(n_Min, 60), 2)

/*/{Protheus.doc} DiaSemana
    Abreviatura do dia da semana.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param d_Data, date, data
    @return c_Dia, character, dia da semana abreviado
/*/
Static Function DiaSemana(d_Data)
    Local a_Dias := {"dom", "seg", "ter", "qua", "qui", "sex", "sáb"}
Return a_Dias[Dow(d_Data)]

/*/{Protheus.doc} TamCpo
    Tamanho do campo no dicionário.
    @type  function
    @author Lucas
    @since 02/12/2026
    @param c_Campo, character, nome do campo
    @return n_Tam, numeric, tamanho
/*/
Static Function TamCpo(c_Campo)
Return TamSX3(c_Campo)[1]
