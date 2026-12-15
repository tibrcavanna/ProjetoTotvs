#Include 'Protheus.ch'
#Include 'FwEventViewConsts.ch'

/*/{Protheus.doc} A175GRV
Este ponto de entrada é chamado após a gravação de todos os dados (função FGRAVACQ), inclusive após gerar a requisição no arquivo de movimentos internos (SD3), permitindo realizar a liberação/rejeição do material no CQ.
e registra no Event Viewer.
/*/
User Function A175GRV()
    Local aAreaSD7 := SD7->(GetArea())
    Local cNum     := SD7->D7_NUMERO
    Local cProd    := SD7->D7_PRODUTO
    Local cLocal   := SD7->D7_LOCAL
    Local cSeq     := SD7->D7_SEQ
    Local cMsg     := ""
    
    // Posiciona na SD7 para varrer os itens da avaliação que acabou de ser gravada
    DbSelectArea("SD7")
    SD7->(DbSetOrder(1)) // D7_FILIAL + D7_NUMERO + D7_PRODUTO + D7_LOCAL + D7_SEQ + dtos(D7_DATA)
    // Posiciona no primeiro registro da SD7
    SD7->(DBGoTop())
    
    If SD7->(DbSeek(xFilial("SD7") + cNum + cProd + cLocal + cSeq))
        
        While !SD7->(Eof()) .And. SD7->D7_NUMERO == cNum .And. SD7->D7_PRODUTO == cProd 
                
           If SD7->D7_TIPO == 2 .And. Empty(SD7->D7_ESTORNO)
            
                cMsg := "O produto " + AllTrim(SD7->D7_PRODUTO) + CRLF + ;
                        "Chegou através da Nota Fiscal " + AllTrim(SD7->D7_DOC) + ;
                        "- Série " + AllTrim(SD7->D7_SERIE) + CRLF + ;
                        "Fornecedor: " + GETADVFVAL("SA2","A2_NOME",xFIlial("SA2")+SD7->D7_FORNECE+SD7->D7_LOJA,1,"") + CRLF + ;
                        "Foi Rejeitado pela qualidade!! "
                
                // Chama a sua função de log enviando a mensagem
                TstEvent(cMsg, "Material rejeitado pela qualidade!")
                
            EndIf
            
            DbSelectArea("SD7")
            SD7->(DbSkip())
        EndDo
    EndIf

    RestArea(aAreaSD7)
Return Nil

/*/{Protheus.doc} TstEvent
Sua função original de inserção de evento ajustada.
/*/
Static Function TstEvent(cMensagem, cTitulo)
    local cEventID as character"
    
    Default cMensagem := ""
    Default cTitulo   := "AVISO MATERIAL REJEITADO PELA QUALIDADE                "

    cEventID := "301"
    
    EventInsert(FW_EV_CHANEL_ENVIRONMENT,; // Canal (Ambiente)
                FW_EV_CATEGORY_MODULES,;    // Categoria (Módulos)
                cEventID,;                  // ID do Evento
                FW_EV_LEVEL_INFO,;          // Nível (Informação)
                "",;                        // Cargo
                cTitulo,;                   // Título
                cMensagem,;                 // Mensagem detalhada
                .T.)                        // Público
Return
