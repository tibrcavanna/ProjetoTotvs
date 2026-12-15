#INCLUDE "TOTVS.CH"
/*========================================================================================================================
{Protheus.doc} PDFTECOS
Valida o orçamento selecionado na TECA400 e chama a geração do PDF.
@type function
@author Anna Lamm
@since 18/06/2026
@return Logical
========================================================================================================================*/
User Function PDFTECOS()
    Local aArea   := GetArea()
    Local cNumOrc := ""

    If Select("AB3") <= 0
        MsgStop("Tabela AB3 nao esta aberta/posicionada.", "PDF Cavanna")
        RestArea(aArea)
        Return .F.
    EndIf

    DbSelectArea("AB3")

    If EoF() .Or. BoF()
        MsgStop("Selecione um orçamento para gerar o PDF.", "PDF Cavanna")
        RestArea(aArea)
        Return .F.
    EndIf

    If FieldPos("AB3_NUMORC") > 0
        cNumOrc := AllTrim(AB3->AB3_NUMORC)
    EndIf

    If Empty(cNumOrc)
        MsgStop("Numero do orçamento não encontrado no registro selecionado.", "PDF Cavanna")
        RestArea(aArea)
        Return .F.
    EndIf

    // A rotina U_TECPDF deve buscar os dados considerando a AB3 atualmente posicionada.
    U_TECPDF()

    RestArea(aArea)

Return .T.
