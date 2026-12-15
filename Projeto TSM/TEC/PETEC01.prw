#Include "protheus.ch"

/*/{Protheus.doc} PETEC01
    Valida se o técnico possui agenda programada (ABB) para a O.S. e a data
    informadas. Usada pelo ponto de entrada AT460TOK (TECA460) e pela tela
    de Apontamento do Técnico (FSTECM01).
    @type  function
    @author Lucas
    @since 02/12/2026
    @version 1.0
    @param c_NumOS, character, número da O.S. (6 posições, sem o item)
    @param c_CodTec, character, código do técnico (AA1_CODTEC)
    @param d_Data, date, data a validar
    @param c_Msg, character, mensagem de erro devolvida quando não há agenda (por referência)
    @return l_Ret, logical, .T. quando existe agenda compatível
/*/
User Function PETEC01(c_NumOS, c_CodTec, d_Data, c_Msg)
    Local a_Area     := GetArea()
    Local l_Ret      := .T.
    Local c_QryABB   := ""
    Local o_QryABB   := Nil
    Local n_QryABB   := 0
    Local c_AliasABB := ""

    c_QryABB += " SELECT ABB_CODTEC, ABB_DTFIM "
    c_QryABB += " FROM ? ABB "
    c_QryABB += " WHERE ABB.ABB_FILIAL = ? "
    c_QryABB += "   AND ABB.ABB_NUMOS  = ? "
    c_QryABB += "   AND ABB.ABB_CODTEC = ? "
    c_QryABB += "   AND ABB.ABB_DTFIM  = ? "
    c_QryABB += "   AND ABB.D_E_L_E_T_ = ' ' "

    o_QryABB := FWExecStatement():New(c_QryABB)
    o_QryABB:SetUnsafe(++n_QryABB, RetSqlName("ABB"))
    o_QryABB:SetString(++n_QryABB, xFilial("ABB"))
    o_QryABB:SetString(++n_QryABB, c_NumOS)
    o_QryABB:SetString(++n_QryABB, c_CodTec)
    o_QryABB:SetString(++n_QryABB, DToS(d_Data))

    c_AliasABB := MPSysOpenQuery(o_QryABB:GetFixQuery())

    If (c_AliasABB)->(EOF())
        l_Ret := .F.
        c_Msg := "O tecnico selecionado nao possui agenda programada para a O.S. " + c_NumOS + ;
                 " na data " + DToC(d_Data) + "." + Chr(13) + Chr(10) + ;
                 "Verifique o agendamento correto na rotina de agendas antes de prosseguir."
    EndIf

    (c_AliasABB)->(DbCloseArea())

    RestArea(a_Area)
Return l_Ret
