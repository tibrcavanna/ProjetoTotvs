#Include 'Protheus.ch'
#Include 'TOTVS.ch'

/*/{Protheus.ch} User Function REPLICADAT
Função para replicar data de necessidade via botão no Pedido de Compras
/*/
User Function REPLICADAT()
    Local nPosData   := 0
    Local dDataRef   := dDataBase // Sugere a data atual do sistema (hoje) para facilitar
    Local nI         := 0
    Local aPerguntas := {}
    Local aRespostas := {}
    
    // 1. Descobre a posição da coluna Data de Necessidade
    nPosData := aScan(M->aHeader, {|x| Trim(x[2]) == "C7_DATPRF"})

    If nPosData > 0
        // 2. Monta a estrutura da caixinha de pergunta
        // Parâmetros: 1=Get, Descrição, Valor Padrão, "", "", "", "", Tamanho, Obrigatório
        AAdd(aPerguntas, {1, "Informe a Data de Necessidade: ", dDataRef, "", "", "", "", 50, .T.})
        
        // 3. Abre a janela para o usuário (ParamBox)
        // Se o usuário clicar em OK, o ParamBox retorna .T. e preenche o array aRespostas
        If ParamBox(aPerguntas, "Replicar Data para os Itens", @aRespostas)
            
            dDataRef := aRespostas[1] // Pega a data que o usuário digitou/escolheu na primeira pergunta
            
            If !Empty(dDataRef)
                // 4. Varre todas as linhas da grid
                For nI := 1 To Len(M->aCols)
                    // Verifica se a linha NÃO está deletada
                    If !M->aCols[nI][Len(M->aHeader) + 1]
                        M->aCols[nI][nPosData] := dDataRef
                    EndIf
                Next nI
                
                // 5. Atualiza a tela (Grid) para mostrar os novos valores
                If Type("oGetDados") == "O"
                    oGetDados:ForceRefresh()
                EndIf
                
                MsgInfo("Data " + DToC(dDataRef) + " replicada para todos os itens!", "Sucesso")
            Else
                MsgStop("Nenhuma data foi informada. Operação cancelada.", "Atenção")
            EndIf
        EndIf // Se clicar em Cancelar, o código simplesmente encerra sem fazer nada
        
    Else
        MsgStop("Campo C7_DATPRF não encontrado na tela.", "Erro")
    EndIf

Return
