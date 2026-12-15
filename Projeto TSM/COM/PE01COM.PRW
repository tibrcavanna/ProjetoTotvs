#Include 'Protheus.ch'
#Include 'FwEventViewConsts.ch'

/*/{Protheus.doc} PE01COM
Chamada pelo Ponto de Entrada MT103FIM (PONTOS_COM.PRW) após a gravação da NF de Entrada.
Identifica itens de serviço (B1_TIPO == 'SV') e registra no Event Viewer.
/*/
User Function PE01COM()
    Local aAreaSD1 := SD1->(GetArea())
    Local aAreaSB1 := SB1->(GetArea())
    Local cDoc     := SF1->F1_DOC
    Local cSerie   := SF1->F1_SERIE
    Local cFornece := SF1->F1_FORNECE
    Local cLoja    := SF1->F1_LOJA
    Local cMsg     := ""
    
    // Posiciona na SD1 para varrer os itens da nota que acabou de ser gravada
    DbSelectArea("SD1")
    SD1->(DbSetOrder(1)) // D1_FILIAL + D1_DOC + D1_SERIE + D1_FORNECE + D1_LOJA...
    
    If SD1->(DbSeek(xFilial("SD1") + cDoc + cSerie + cFornece + cLoja))
        
        While !SD1->(Eof()) .And. SD1->D1_DOC == cDoc .And. SD1->D1_SERIE == cSerie
            
            // Posiciona no Cadastro de Produto para verificar o Tipo (B1_TIPO)
            DbSelectArea("SB1")
            SB1->(DbSetOrder(1))
            If SB1->(DbSeek(xFilial("SB1") + SD1->D1_COD)) .AND. SB1->B1_XBN 
                
                // Monta a mensagem personalizada conforme solicitado
                cMsg := "O produto " + AllTrim(SD1->D1_COD) + CRLF + ;
                        "Chegou através da Nota Fiscal " + AllTrim(SD1->D1_DOC) + CRLF + ;
                        "Fornecedor: " + AllTrim(SD1->D1_FORNECE) + CRLF + ;
                        "Número do Pedido: " + AllTrim(SD1->D1_PEDIDO) +;
                        "- Item do Pedido: " + AllTrim(SD1->D1_ITEMPC) + CRLF + ;
                        "Ordem de Produção: " + AllTrim(SD1->D1_OP)
                
                // Chama a sua função de log enviando a mensagem
                TstEvent(cMsg, "Recebimento de Material para Beneficiamento!")
                
            EndIf
            
            DbSelectArea("SD1")
            SD1->(DbSkip())
        EndDo
    EndIf

    RestArea(aAreaSB1)
    RestArea(aAreaSD1)
Return Nil

/*/{Protheus.doc} TstEvent
Sua função original de inserção de evento ajustada.
/*/
Static Function TstEvent(cMensagem, cTitulo)
    local cEventID as character
    
    Default cMensagem := ""
    Default cTitulo   := "AVISO CHEGADA MATERIAL PARA BENEFICIAMENTO!"

    cEventID := "300"
    
    EventInsert(FW_EV_CHANEL_ENVIRONMENT,; // Canal (Ambiente)
                FW_EV_CATEGORY_MODULES,;    // Categoria (Módulos)
                cEventID,;                  // ID do Evento
                FW_EV_LEVEL_INFO,;          // Nível (Informação)
                "",;                        // Cargo
                cTitulo,;                   // Título
                cMensagem,;                 // Mensagem detalhada
                .T.)                        // Público
Return
