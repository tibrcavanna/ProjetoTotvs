#Include "protheus.ch"
#Include "fwmvcdef.ch"

#Define c_Titulo "Tarefas - Apontamento do Técnico"

/*/{Protheus.doc} FSTECM02
    Cadastro de Tarefas (tabela Z11) usadas no Apontamento do Técnico (FSTECM01).
    Tarefa bloqueada (Z11_MSBLQL = "1") não aparece na consulta do apontamento.
    Tarefa já usada em atendimento (AB9) não pode ser excluída.
    @type  function
    @author Lucas
    @since 02/12/2026
    @version 1.0
/*/
User Function FSTECM02()
    Local a_Area   := GetArea()
    Local c_FunBkp := FunName()
    Local o_Browse := Nil

    SetFunName("FSTECM02")

    o_Browse := FWMBrowse():New()
    o_Browse:SetAlias("Z11")
    o_Browse:SetDescription(c_Titulo)

    o_Browse:AddLegend("Z11_MSBLQL <> '1'", "GREEN", "Ativo")
    o_Browse:AddLegend("Z11_MSBLQL == '1'", "RED"  , "Bloqueado")

    o_Browse:Activate()

    SetFunName(c_FunBkp)
    RestArea(a_Area)
Return Nil

/*/{Protheus.doc} MenuDef
    Define as operações da rotina: Visualizar, Incluir, Alterar e Excluir.
    O bloqueio da tarefa é feito pelo campo Z11_MSBLQL na alteração.
    @type  function
    @author Lucas
    @since 02/12/2026
    @return a_Rot, array, opções do menu MVC
/*/
Static Function MenuDef()
    Local a_Rot := {}

    ADD OPTION a_Rot TITLE 'Visualizar' ACTION 'VIEWDEF.FSTECM02' OPERATION MODEL_OPERATION_VIEW   ACCESS 0
    ADD OPTION a_Rot TITLE 'Incluir'    ACTION 'VIEWDEF.FSTECM02' OPERATION MODEL_OPERATION_INSERT ACCESS 0
    ADD OPTION a_Rot TITLE 'Alterar'    ACTION 'VIEWDEF.FSTECM02' OPERATION MODEL_OPERATION_UPDATE ACCESS 0
    ADD OPTION a_Rot TITLE 'Excluir'    ACTION 'VIEWDEF.FSTECM02' OPERATION MODEL_OPERATION_DELETE ACCESS 0
Return a_Rot

/*/{Protheus.doc} ModelDef
    Modelo de dados da Z11, com a validação que impede excluir tarefa
    já usada em atendimento.
    @type  function
    @author Lucas
    @since 02/12/2026
    @return o_Model, object, modelo MVC da Z11
/*/
Static Function ModelDef()
    Local o_StZ11 := FWFormStruct(1, "Z11")
    Local o_Model := Nil

    o_StZ11:SetProperty('Z11_FILIAL', MODEL_FIELD_INIT, FwBuildFeature(STRUCT_FEATURE_INIPAD, 'xFilial("Z11")'))
    o_StZ11:SetProperty('Z11_CODIGO', MODEL_FIELD_OBRIGAT, .T.)
    o_StZ11:SetProperty('Z11_DESCRI', MODEL_FIELD_OBRIGAT, .T.)

    o_Model := MPFormModel():New("MODEL_FSTECM02", /*bPre*/, {|o_Mdl| VldModelo(o_Mdl)})
    o_Model:AddFields('FORMZ11', Nil, o_StZ11)
    o_Model:SetPrimaryKey({'Z11_FILIAL', 'Z11_CODIGO'})
    o_Model:SetDescription("Modelo - " + c_Titulo)
    o_Model:GetModel("FORMZ11"):SetDescription("Formulário - " + c_Titulo)
Return o_Model

/*/{Protheus.doc} ViewDef
    Interface da Z11.
    @type  function
    @author Lucas
    @since 02/12/2026
    @return o_View, object, view MVC da Z11
/*/
Static Function ViewDef()
    Local o_Model := FWLoadModel("FSTECM02")
    Local o_StZ11 := FWFormStruct(2, "Z11")
    Local o_View  := FWFormView():New()

    o_View:SetModel(o_Model)
    o_View:AddField("VIEW_Z11", o_StZ11, "FORMZ11")
    o_View:CreateHorizontalBox("TELA", 100)
    o_View:EnableTitleView('VIEW_Z11', 'Dados - ' + c_Titulo)
    o_View:SetCloseOnOk({|| .T.})
    o_View:SetOwnerView("VIEW_Z11", "TELA")
Return o_View

/*/{Protheus.doc} VldModelo
    Pós-validação do modelo. Na exclusão, impede apagar tarefa já gravada
    em algum atendimento (AB9_XTAREF).
    @type  function
    @author Lucas
    @since 02/12/2026
    @param o_Model, object, modelo MVC ativo
    @return l_Ret, logical, .T. quando a operação pode ser confirmada
/*/
Static Function VldModelo(o_Model)
    Local a_Area   := GetArea()
    Local l_Ret    := .T.
    Local c_Tarefa := ""
    Local c_Alias  := ""

    If o_Model:GetOperation() == MODEL_OPERATION_DELETE
        c_Tarefa := o_Model:GetValue("FORMZ11", "Z11_CODIGO")
        c_Alias  := GetNextAlias()

        BeginSQL Alias c_Alias
            SELECT TOP 1 AB9.AB9_NUMOS
            FROM %table:AB9% AB9
            WHERE AB9.AB9_FILIAL = %xfilial:AB9%
            AND AB9.AB9_XTAREF = %exp:c_Tarefa%
            AND AB9.%notDel%
        EndSQL

        If !(c_Alias)->(EOF())
            l_Ret := .F.
            Help(Nil, Nil, "FSTECM02", Nil, ;
                "A tarefa " + AllTrim(c_Tarefa) + " já foi usada no atendimento da O.S. " + ;
                AllTrim((c_Alias)->AB9_NUMOS) + " e não pode ser excluída.", 1, 0, Nil, Nil, Nil, Nil, Nil, ;
                {"Bloqueie a tarefa (campo Bloqueado = Sim) em vez de excluí-la."})
        EndIf

        (c_Alias)->(DbCloseArea())
    EndIf

    RestArea(a_Area)
Return l_Ret
