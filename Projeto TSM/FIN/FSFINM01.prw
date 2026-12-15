#Include "protheus.ch"
#Include "fwmvcdef.ch"

/*/{Protheus.doc} FSFINM01
    Cadastro de Saldos do Fundo Fixo de Caixa em moeda estrangeira (tabela ZM1).
    Utilizado para manutencao dos saldos que servem de base para o calculo de
    variacao cambial. Registros ja contabilizados (ZM1_STATUS = "2") nao podem
    ser alterados ou excluidos por esta rotina.
    @type  function
    @author Isaac Oliveira
    @since 24/06/2026
    @version 1.0
    @history Isaac Oliveira, 03/08/2026, removida a exigencia de que a data do saldo de
             abertura fosse o ultimo dia util do mes - a data passa a ser livre
/*/
User Function FSFINM01()
    Local a_Area   := GetArea()
    Local o_Browse := Nil

    o_Browse := FWMBrowse():New()
    o_Browse:SetAlias("ZM1")
    o_Browse:SetDescription("Cadastro de Saldos - Variacao Cambial Caixinha")

    o_Browse:AddLegend("ZM1_STATUS == '1'", "GREEN", "Aberto")
    o_Browse:AddLegend("ZM1_STATUS == '2'", "RED"  , "Contabilizado")

    o_Browse:Activate()

    RestArea(a_Area)
Return Nil

/*/{Protheus.doc} MenuDef
    Define as operacoes disponiveis na rotina: Visualizar, Incluir, Alterar e Excluir.
    @type  function
    @author Isaac Oliveira
    @since 24/06/2026
    @return a_Rot, array, rotinas do menu MVC
/*/
Static Function MenuDef()
    Local a_Rot := {}

    ADD OPTION a_Rot TITLE 'Visualizar' ACTION 'VIEWDEF.FSFINM01' OPERATION MODEL_OPERATION_VIEW   ACCESS 0
    ADD OPTION a_Rot TITLE 'Incluir'    ACTION 'VIEWDEF.FSFINM01' OPERATION MODEL_OPERATION_INSERT ACCESS 0
    ADD OPTION a_Rot TITLE 'Alterar'    ACTION 'VIEWDEF.FSFINM01' OPERATION MODEL_OPERATION_UPDATE ACCESS 0
    ADD OPTION a_Rot TITLE 'Excluir'    ACTION 'VIEWDEF.FSFINM01' OPERATION MODEL_OPERATION_DELETE ACCESS 0
Return a_Rot

/*/{Protheus.doc} ModelDef
    Define o modelo de dados (Model) da tabela ZM1.
    Registra a trava de negocio de alteracao/exclusao (registro contabilizado).
    @type  function
    @author Isaac Oliveira
    @since 24/06/2026
    @return o_Model, object, modelo MVC da ZM1
/*/
Static Function ModelDef()
    Local o_Model  := Nil
    Local o_StZM1  := FWFormStruct(1, "ZM1")

    // Filial preenchida automaticamente
    o_StZM1:SetProperty('ZM1_FILIAL', MODEL_FIELD_INIT, FwBuildFeature(STRUCT_FEATURE_INIPAD, 'xFilial("ZM1")'))

    // Novo registro nasce com status "Aberto" (1)
    o_StZM1:SetProperty('ZM1_STATUS', MODEL_FIELD_INIT, FwBuildFeature(STRUCT_FEATURE_INIPAD, '"1"'))

    // O saldo de abertura informado manualmente e o ultimo periodo processado (base do calculo)
    o_StZM1:SetProperty('ZM1_ULTPRC', MODEL_FIELD_INIT, FwBuildFeature(STRUCT_FEATURE_INIPAD, '"S"'))

    o_Model := MPFormModel():New("MODEL_FSFINM01")
    o_Model:AddFields('FORMZM1', Nil, o_StZM1)
    o_Model:SetPrimaryKey({'ZM1_FILIAL', 'ZM1_CAIXA', 'ZM1_MOEDA', 'ZM1_DATA'})
    o_Model:SetDescription("Modelo - Saldos Variacao Cambial Caixinha")
    o_Model:GetModel("FORMZM1"):SetDescription("Saldo do Caixinha")

    // Trava bPreAltera / bPreExclui: bloqueia alteracao/exclusao de registro contabilizado
    o_Model:SetVldActive({|o_Mdl| ZM1Active(o_Mdl)})
Return o_Model

/*/{Protheus.doc} ViewDef
    Define a interface visual (View) da tabela ZM1.
    @type  function
    @author Isaac Oliveira
    @since 24/06/2026
    @return o_View, object, view MVC da ZM1
/*/
Static Function ViewDef()
    Local o_Model := ModelDef()
    Local o_StZM1 := FWFormStruct(2, "ZM1")
    Local o_View  := FWFormView():New()

    o_View:SetModel(o_Model)
    o_View:AddField("VIEW_ZM1", o_StZM1, "FORMZM1")
    o_View:CreateHorizontalBox("TELA", 100)
    o_View:EnableTitleView('VIEW_ZM1', 'Dados do Saldo')
    o_View:SetCloseOnOk({|| .T.})
    o_View:SetOwnerView("VIEW_ZM1", "TELA")
Return o_View

/*/{Protheus.doc} ZM1Active
    Validacao de ativacao do modelo (equivalente a bPreAltera/bPreExclui).
    Bloqueia as operacoes de Alterar e Excluir quando o registro ja esta
    contabilizado (ZM1_STATUS = "2").
    @type  function
    @author Isaac Oliveira
    @since 24/06/2026
    @param o_Model, object, modelo MVC em ativacao
    @return l_Ret, logical, .F. quando a operacao deve ser bloqueada
/*/
Static Function ZM1Active(o_Model)
    Local a_Area := GetArea()
    Local l_Ret  := .T.
    Local n_Oper := o_Model:GetOperation()

    If (n_Oper == MODEL_OPERATION_UPDATE .Or. n_Oper == MODEL_OPERATION_DELETE) .And. ZM1->ZM1_STATUS == "2"
        Help(,, "FSFINM01",, "Registro ja contabilizado (Status = Contabilizado). Alteracao e exclusao nao sao permitidas.", 1, 0)
        l_Ret := .F.
    EndIf

    RestArea(a_Area)
Return l_Ret

