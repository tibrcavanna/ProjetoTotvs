#include "totvs.ch"

//-------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} PEEST06
Fun��o chamada pelo ponto de entrada ACD100ET, no estorno da Ordem de Separa��o (ACDA100).
Para cada item da Ordem de Separa��o (CB8) vinculado ao cabe�alho corrente (CB7), localiza a Ordem de
Produ��o de origem (CB8_OP) e marca o(s) empenho(s) correspondente(s) na tabela SD4 como n�o validado(s),
alterando o campo customizado D4_XVALIDE para .F.
@type function
@author Lucas
@since 21/08/2026
@return l_Ret, logical, .T. para permitir o estorno da Ordem de Separa��o
/*/
//-------------------------------------------------------------------------------------------------------------
User Function PEEST06()

    Local a_Area     := GetArea()
    Local a_AreaCB8  := CB8->(GetArea())
    Local a_AreaSD4  := SD4->(GetArea())
    Local l_Ret      := .T.
    Local c_OP       := ""
    Local c_Produto  := ""
    Local c_Local    := ""

    CB8->(DbSetOrder(1)) // CB8_FILIAL+CB8_ORDSEP

    If CB8->(MsSeek(CB7->CB7_FILIAL+CB7->CB7_ORDSEP))

        While CB8->(!Eof()) .And. CB8->(CB8_FILIAL+CB8_ORDSEP) == CB7->CB7_FILIAL+CB7->CB7_ORDSEP

            If CB8->(Deleted())

                CB8->(DbSkip())

                Loop

            EndIf

            c_OP      := AllTrim(CB8->CB8_OP)
            c_Produto := AllTrim(CB8->CB8_PROD)
            c_Local   := AllTrim(CB8->CB8_LOCAL)

            If !Empty(c_OP) .And. !Empty(c_Produto)

                InvalidaEmpenho(c_OP,c_Produto,c_Local)

            EndIf

            CB8->(DbSkip())

        End

    EndIf

    CB8->(RestArea(a_AreaCB8))

    SD4->(RestArea(a_AreaSD4))

    RestArea(a_Area)

Return l_Ret

//-------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} InvalidaEmpenho
Localiza na SD4 o(s) empenho(s) da Ordem de Produ��o informada para o produto/dep�sito da linha da Ordem de
Separa��o estornada e marca o campo customizado D4_XVALIDE como .F.
@type function
@author Lucas
@since 21/08/2026
@param c_OP, character, Chave da Ordem de Produ��o de origem (C2_NUM+C2_ITEM+C2_SEQUEN)
@param c_Produto, character, C�digo do produto empenhado
@param c_Local, character, C�digo do dep�sito do empenho (opcional)
/*/
//-------------------------------------------------------------------------------------------------------------
Static Function InvalidaEmpenho(c_OP,c_Produto,c_Local)

    SD4->(DbSetOrder(2)) // D4_FILIAL+D4_OP

    If SD4->(MsSeek(xFilial("SD4")+PadR(c_OP,Len(SD4->D4_OP))))

        While SD4->(!Eof()) .And. SD4->(D4_FILIAL+D4_OP) == xFilial("SD4")+PadR(c_OP,Len(SD4->D4_OP))

            If SD4->(Deleted())

                SD4->(DbSkip())

                Loop

            EndIf

            If AllTrim(SD4->D4_COD) == c_Produto .And. (Empty(c_Local) .Or. AllTrim(SD4->D4_LOCAL) == c_Local)

                RecLock("SD4",.F.)

                    SD4->D4_XVALIDE := .F.

                MsUnlock()

            EndIf

            SD4->(DbSkip())

        End

    EndIf

Return
