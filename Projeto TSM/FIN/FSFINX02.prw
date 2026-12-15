#Include "Protheus.ch"

/*/{Protheus.doc} ValDataRep
    Funcao de validacao de usuario (X3_VLDUSER) para o campo EU_EMISSAO (Tabela SEU).
    Impede o avanco caso a data do movimento seja igual ou anterior a ultima variacao cambial.
    @author Isaac Souza
    @since  25/06/2026
    @return lRet, logical, .T. se a data for valida, .F. se for bloqueada
/*/
User Function ValDataRep()
    Local lRet       := .T.
    Local c_Caixa     := M->EU_CAIXA    // Captura o caixinha real da SEU
    Local d_DataMov   := M->EU_EMISSAO  // Captura a data de emissao real da SEU
    Local c_FilZM1    := xFilial("ZM1")
    Local a_Area      := GetArea()    

    // Se o caixinha ou a data estiverem em branco (na abertura da tela), deixa passar
    If Empty(c_Caixa) .Or. Empty(d_DataMov)
        Return .T.
    EndIf

    // Posiciona na nossa tabela pelo Indice 2 (Filial + Caixa + Moeda + UltPrc)
    DbSelectArea("ZM1")
    ZM1->(DbSetOrder(2)) 

    // Busca se existe um ultimo periodo processado ativo ("S") para este caixinha
    if ZM1->(DbSeek(c_FilZM1 + c_Caixa))
        
        While !ZM1->(EOF()) .And. ZM1->ZM1_FILIAL == c_FilZM1 .And. alltrim(ZM1->ZM1_CAIXA) == alltrim(c_Caixa)
            
            // Se achar o registro ativo ("S") e a data digitada for menor ou igual ao fechamento
            IF ZM1->ZM1_ULTPRC == "S" .And. d_DataMov <= ZM1->ZM1_DATA
                
                Help("", 1, "ZM1_DATA_RET",, "Data de emissao invalida! Ja existe processamento de variacao cambial ativo ate o dia " + DToC(ZM1->ZM1_DATA) + " para este caixinha.", 1, 0)
                
                lRet := .F. // Retorna .F. para o Protheus rejeitar o conteudo e travar o cursor
                Exit
            ENDIF
            
            ZM1->(DbSkip())
        EndDo
    endIf
    RestArea(a_Area)
Return lRet
