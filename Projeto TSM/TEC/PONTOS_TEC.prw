#Include 'Protheus.ch'


/*/{Protheus.doc} PJxOS
Ao clicar no menu do SIGATEC, na função Ordem de Serviço.
Esse fonte é chamado antes de acessar a ordem de serviço TECA450.
@type function
@version 1.0
@author Lucas
@since 22/01/2026
@return
/*/
User Function PJxOS()
    Local c_Area     := GetArea()
    Local o_StateQRY := FWPreparedStatement():New()
    Local c_Query    := ""

    c_Query := " SELECT * "
    c_Query += " FROM " + RetSQLName("AB6") + " AB6 "
    c_Query += " INNER JOIN " + RetSQLName("ABI") + " ABI "
    c_Query += " ON LEFT(ABI.ABI_NUMOS, 6) = AB6.AB6_NUMOS "
    c_Query += " WHERE AB6.D_E_L_E_T_ = '' "
    c_Query += " AND ABI.D_E_L_E_T_ = '' "

    o_StateQRY:SetQuery(c_Query)

    c_Query := o_StateQRY:GetFixQuery()

    PLSQUERY(c_Query, "AB6T")

    DbSelectArea("AB6")
    DbSetOrder(1)

    While !AB6T->(EoF())

        If MsSeek(xFilial("AB6") + AvKey(AB6T->ABI_NUMOS, "ABI_NUMOS"))

            Reclock("AB6", .F.)
                AB6->AB6_PROJET := AB6T->ABI_PROJET
                AB6->AB6_CONTRT := AB6T->ABI_PROJET
            MsUnLock()

        EndIf

        AB6T->(DbSkip())

    EndDo

    AB6T->(DbCloseArea())

    RestArea(c_Area)

    TECA450()

Return


/*/{Protheus.doc} AT460TOK
    Ponto de entrada do TECA460 (apontamento de atendimento).
    Valida se o tecnico apontado possui agenda programada para a O.S.
    e data informadas, bloqueando a confirmacao quando houver divergencia.
    @type   function
    @author Lucas
    @since  22/01/2026
    @version 1.0
    @return l_Ret, logical, .T. quando existe agenda compativel; .F. caso contrario
/*/
User Function AT460TOK()
    Local a_Area := GetArea()
    Local l_Ret  := .T.
    Local c_Msg  := ""

    // Regra centralizada em PETEC01, usada também pela tela de apontamento FSTECM01
    l_Ret := U_PETEC01(SubStr(M->AB9_NUMOS, 1, 6), M->AB9_CODTEC, M->AB9_DTFIM, @c_Msg)

    If !l_Ret
        FWAlertError(c_Msg, "Tecnico Divergente da Agenda")
    EndIf

    RestArea(a_Area)
Return l_Ret


/*/{Protheus.doc} AT400ROT
Ponto de entrada da rotina de Orçamentos TECA400 para incluir opção em Outras Ações.
@type function
@author Anna Lamm
@since 18/06/2026
@return Array com opções adicionais da rotina
/*/
User Function AT400ROT()
    Local aRotina := {}

    // Estrutura: { "Texto da opção", "Função", 0, Operação }
    AAdd(aRotina, { "Gerar PDF Cavanna", "U_PDFTECOS", 0, 2 })

Return aRotina
