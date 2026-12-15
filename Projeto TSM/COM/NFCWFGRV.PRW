#INCLUDE 'PROTHEUS.CH'
 
User Function NFCWFGRV()
Local aAreas            := {SB1->(GetArea()),SA2->(GetArea()), GetArea()}
 
Local cNumCot           := Paramixb[1] // NÚMERO DA COTAÇÃO POSICIONADA
Local cForn             := Paramixb[2] // FORNECEDOR POSICIONADO NA COTAÇÃO
Local cLoja             := Paramixb[3] // LOJA DO FORNECEDOR
Local cNomFor           := Paramixb[4] // NOME DO FORNECEDOR OU PARTICIPANTE SEM CADASTRO
Local cProposta         := Paramixb[5] // PROPOSTA VIGENTE
Local oWorkflow         := Paramixb[6] // OBJETO WORKFLOW PARA RESGATAR DADOS DOS CAMPOS.
Local nQtdLin           := Paramixb[7] // QTD DE LINHAS TOTAIS DO WF
Local aCpoCab           := Paramixb[8] // CAMPOS DE CABEÇALHO CUSTOMIZADOS INSERIDOS NO TEMPLATE
Local aCpoIt            := Paramixb[9] // CAMPOS DE ITENS CUSTOMIZADOS INSERIDOS NO TEMPLATEadmin
Local aCpoRod           := Paramixb[10] // CAMPOS DE RODAPE CUSTOMIZADOS INSERIDOS NO TEMPLATE
 
Local cTabela := ''
Local cCampo := ''
Local cTipo := ''
 
Local nX := 1
Local nZ := 1
 
For nX := 1 to nQtdLin
    DbSelectArea("SB1")
    SB1->(DbSetOrder(1))
    if SB1->(DbSeek(xFilial("SB1")+oWorkFlow:RetByName('It.cCodProd')[nX]))
        if Reclock("SB1",.F.)
            For nZ := 1 to Len(aCpoIt)
                cTabela := aCpoIt[nZ][1] // Tabela
 
                if cTabela == "SB1"
                    cCampo := aCpoIt[nZ][2] // Campo
                    cTipo := aCpoIt[nZ][3] // Tipo do campo
 
                    if cTipo == "N" //-- Numérico
                        SB1->&(cCampo) := val(oWorkFlow:RetByName('It.'+cCampo)[nX])
                    elseif cTipo == "L" //-- Logico
                        SB1->&(cCampo) := oWorkFlow:RetByName('It.'+cCampo+"_")[nX] == 'true'
                    elseif cTipo == "D" //-- Data
                        SB1->&(cCampo) := StoD( StrTran( Alltrim(oWorkFlow:RetByName('It.'+cCampo)[nX]), '-', '') )
                    else
                        SB1->&(cCampo) := Alltrim(oWorkFlow:RetByName('It.'+cCampo)[nX]) //Caracter
                    endif
                endif
            Next nZ
 
            SB1->(MsUnlock())
        endif
    endif
     
    DbSelectArea("SA2")
    SA2->(DbSetOrder(1))
    if SA2->(DbSeek(xFilial("SA2")+cForn+cLoja))
        if Reclock("SA2",.F.)
            For nZ := 1 to Len(aCpoRod)
                cTabela := aCpoRod[nZ][1] // Tabela
 
                if cTabela == "SA2"
                    cCampo := aCpoRod[nZ][2] // Campo
                    cTipo := aCpoRod[nZ][3] // Tipo do campo
 
                    if cTipo == "N" //-- Numérico
                        SA2->&(cCampo) := val(oWorkFlow:RetByName(cCampo))
                    elseif cTipo == "L" //-- Logico
                        SA2->&(cCampo) := oWorkFlow:RetByName(cCampo+'_') == 'true'
                    elseif cTipo == "D" //-- Data
                        SA2->&(cCampo) := StoD(StrTran( Alltrim(oWorkFlow:RetByName(cCampo)), '-', '') )
                    else
                        SA2->&(cCampo) := Alltrim(oWorkFlow:RetByName(cCampo)) //Caracter
                    endif
                endif
            Next nZ
 
            SA2->(MsUnlock())
        endif
    endif
next nX
 
aEval(aAreas, {|x| RestArea(x), FwFreeArray(x)})
 
Return  
