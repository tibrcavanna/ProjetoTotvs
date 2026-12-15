#Include "protheus.ch"
#Include "fwmvcdef.ch"

#Define c_Titulo "Tipos de Hora - Apontamento do Técnico"

/*/{Protheus.doc} FSTECM03
    Cadastro de Tipos de Hora (tabela Z12) usados no Apontamento do Técnico (FSTECM01).
    O campo Z12_JORNAD indica se as horas do tipo contam para a jornada do dia
    (cálculo das horas ociosas). Tipo bloqueado (Z12_MSBLQL = "1") não aparece na
    consulta do apontamento. Tipo já usado em atendimento (AB9) não pode ser excluído.
    @type  function
    @author Lucas
    @since 02/12/2026
    @version 1.0
/*/
User Function FSTECM03()
    Local a_Area   := GetArea()
    Local c_FunBkp := FunName()
    Local o_Browse := Nil

    SetFunName("FSTECM03")

    o_Browse := FWMBrowse():New()
    o_Browse:SetAlias("Z12")
    o_Browse:SetDescription(c_Titulo)

    o_Browse:AddLegend("Z12_MSBLQL <> '1'", "GREEN", "Ativo")
    o_Browse:AddLegend("Z12_MSBLQL == '1'", "RED"  , "Bloqueado")

    o_Browse:Activate()

    SetFunName(c_FunBkp)
    RestArea(a_Area)
Return Nil

/*/{Protheus.doc} MenuDef
    Define as operações da rotina: Visualizar, Incluir, Alterar e Excluir.
    O bloqueio do tipo de hora é feito pelo campo Z12_MSBLQL na alteração.
    @type  function
    @author Lucas
    @since 02/12/2026
    @return a_Rot, array, opções do menu MVC
/*/
Static Function MenuDef()
    Local a_Rot := {}

    ADD OPTION a_Rot TITLE 'Visualizar' ACTION 'VIEWDEF.FSTECM03' OPERATION MODEL_OPERATION_VIEW   ACCESS 0
    ADD OPTION a_Rot TITLE 'Incluir'    ACTION 'VIEWDEF.FSTECM03' OPERATION MODEL_OPERATION_INSERT ACCESS 0
    ADD OPTION a_Rot TITLE 'Alterar'    ACTION 'VIEWDEF.FSTECM03' OPERATION MODEL_OPERATION_UPDATE ACCESS 0
    ADD OPTION a_Rot TITLE 'Excluir'    ACTION 'VIEWDEF.FSTECM03' OPERATION MODEL_OPERATION_DELETE ACCESS 0
Return a_Rot

/*/{Protheus.doc} ModelDef
    Modelo de dados da Z12, com a validação que impede excluir tipo de hora
    já usado em atendimento.
    @type  function
    @author Lucas
    @since 02/12/2026
    @return o_Model, object, modelo MVC da Z12
/*/
Static Function ModelDef()
    Local o_StZ12 := FWFormStruct(1, "Z12")
    Local o_Model := Nil

    o_StZ12:SetProperty('Z12_FILIAL', MODEL_FIELD_INIT, FwBuildFeature(STRUCT_FEATURE_INIPAD, 'xFilial("Z12")'))
    o_StZ12:SetProperty('Z12_CODIGO', MODEL_FIELD_OBRIGAT, .T.)
    o_StZ12:SetProperty('Z12_DESCRI', MODEL_FIELD_OBRIGAT, .T.)
    o_StZ12:SetProperty('Z12_JORNAD', MODEL_FIELD_OBRIGAT, .T.)

    o_Model := MPFormModel():New("MODEL_FSTECM03", /*bPre*/, {|o_Mdl| VldModelo(o_Mdl)})
    o_Model:AddFields('FORMZ12', Nil, o_StZ12)
    o_Model:SetPrimaryKey({'Z12_FILIAL', 'Z12_CODIGO'})
    o_Model:SetDescription("Modelo - " + c_Titulo)
    o_Model:GetModel("FORMZ12"):SetDescription("Formulário - " + c_Titulo)
Return o_Model

/*/{Protheus.doc} ViewDef
    Interface da Z12.
    @type  function
    @author Lucas
    @since 02/12/2026
    @return o_View, object, view MVC da Z12
/*/
Static Function ViewDef()
    Local o_Model := FWLoadModel("FSTECM03")
    Local o_StZ12 := FWFormStruct(2, "Z12")
    Local o_View  := FWFormView():New()

    o_View:SetModel(o_Model)
    o_View:AddField("VIEW_Z12", o_StZ12, "FORMZ12")
    o_View:CreateHorizontalBox("TELA", 100)
    o_View:EnableTitleView('VIEW_Z12', 'Dados - ' + c_Titulo)
    o_View:SetCloseOnOk({|| .T.})
    o_View:SetOwnerView("VIEW_Z12", "TELA")
Return o_View

/*/{Protheus.doc} VldModelo
    Pós-validação do modelo. Na exclusão, impede apagar tipo de hora já gravado
    em algum atendimento (AB9_XTPHOR).
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Model, object, modelo MVC ativo
    @return l_Ret, logical, .T. quando a operação pode ser confirmada
/*/
Static Function VldModelo(o_Model)
    Local a_Area  := GetArea()
    Local l_Ret   := .T.
    Local c_Tipo  := ""
    Local c_Alias := ""

    If o_Model:GetOperation() == MODEL_OPERATION_DELETE
        c_Tipo  := o_Model:GetValue("FORMZ12", "Z12_CODIGO")
        c_Alias := GetNextAlias()

        BeginSQL Alias c_Alias
            SELECT TOP 1 AB9.AB9_NUMOS
            FROM %table:AB9% AB9
            WHERE AB9.AB9_FILIAL = %xfilial:AB9%
            AND AB9.AB9_XTPHOR = %exp:c_Tipo%
            AND AB9.%notDel%
        EndSQL

        If !(c_Alias)->(EOF())
            l_Ret := .F.
            Help(Nil, Nil, "FSTECM03", Nil, ;
                "O tipo de hora " + AllTrim(c_Tipo) + " já foi usado no atendimento da O.S. " + ;
                AllTrim((c_Alias)->AB9_NUMOS) + " e não pode ser excluído.", 1, 0, Nil, Nil, Nil, Nil, Nil, ;
                {"Bloqueie o tipo de hora (campo Bloqueado = Sim) em vez de excluí-lo."})
        EndIf

        (c_Alias)->(DbCloseArea())
    EndIf

    RestArea(a_Area)
Return l_Ret
