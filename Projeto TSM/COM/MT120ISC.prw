#Include 'Protheus.ch'

/*/{Protheus.doc} MT120ISC
Ponto de entrada na rotina MATA120 (Pedido de Compras).
Preenche o campo customizado C7_XDTCONF com a data do 
campo C1_XDTPCP da SC amarrada.
/*/
User Function MT120ISC()
    // Localiza dinamicamente a posição do campo C7_XDTCONF no array aHeader
    Local nPosDTCONF := aScan(aHeader, {|x| AllTrim(x[2]) == "C7_XDTCONF"})
    
    // Verifica se o campo existe na tela e se o alias SC1 está devidamente posicionado
    If nPosDTCONF > 0 .And. !SC1->(Eof())
        
        // O Protheus acabou de inserir o item da SC1 no final do aCols.
        // Portanto, a linha atual a ser manipulada é sempre Len(aCols).
        aCols[Len(aCols), nPosDTCONF] := SC1->C1_DATPRF
        
    EndIf
    
Return NIL
