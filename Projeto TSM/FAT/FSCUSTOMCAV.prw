#Include "Totvs.ch"

/*/{Protheus.doc} FIMPOSTOS
Função para cálculo de impostos em faturamento
@type function
@version  
@author Gabriel Souza
@since 11/14/2025
@param cCliente, character, Codigo Cliente/Fornecedor
@param cLoja, character, Loja do Cliente/Fornecedor
@param cTipo, character, Tipo do Cliente/Fornecedor
@param cProduto, character, Codigo Produto
@param cTes, character, TES
@param nQtd, numeric, Quantidade
@param nPrc, numeric, Preco Unit
@param nValor, numeric, Valor total
@return aImp, array com impostos calculados
/*/
User function FIMPOSTOS(cCliente,cLoja,cTipo,cProduto,cTes,nQtd,nPrc,nValor)
	local aImp := {}
   Local i := 0
	
	for i := 1 to 62
		AAdd(aImp,0)
	next
	
	// -------------------------------------------------------------------
	// Realiza os calculos necessários
	// -------------------------------------------------------------------
	MaFisIni(cCliente,;									// 01- Codigo Cliente/Fornecedor
			 cLoja,;										   // 02- Loja do Cliente/Fornecedor
			 "C",;											// 03- C: Cliente / F: Fornecedor
			 "N",;											// 04- Tipo da NF
			 cTipo,;										   // 05- Tipo do Cliente/Fornecedor
             Nil,;                              // 06 Relao de Impostos suportados
             Nil,;                              // 07 Tipo de complemento
             Nil,;                              // 08 Permite incluir impostos no rodap
             Nil,;                              // 09 Alias do Cadastro de Produtos
             "MATA461",;                        // 10 Nome da rotina que utiliza a funo
             ,;  // 11
             ,;  // 12
             ,;  // 13
             ,;  // 14
             ,;  // 15
             ,;  // 16
             ,;  // 17
             ,;  // 18
             ,;  // 19
             ,;  // 20
             ,;  // 21
             ,;  // 22
             ,;  // 23
             ,;  // 24
             ,;  // 25
             ,;  // 26
             ,;  // 27
             ,;  // 28
             ,;  // 29
             ,;  // 30
             ,;  // 31
             ,;  // 32
             .T.,)   // 33 - Ativar retorno dos impostos									// 10- Nome da rotina que esta utilizando a funcao
	
	// -------------------------------------------------------------------
	// Monta o retorno para a MaFisRet
	// -------------------------------------------------------------------
	MaFisAdd(cProduto,cTes,nQtd,nPrc,0,"","",,0,0,0,0,nValor,0)
	
	// -------------------------------------------------------------------
	// Monta um array com os valores necessários
	// -------------------------------------------------------------------
	aImp[01] := cProduto
	aImp[02] := cTes
	aImp[03] := "ICMS"							      //03 ICMS
	aImp[04] := MaFisRet(1,"IT_BASEICM" )		//04 Base do ICMS
	aImp[05] := MaFisRet(1,"IT_ALIQICM" )		//05 Aliquota do ICMS
	aImp[06] := MaFisRet(1,"IT_VALICM"  )		//06 Valor do ICMS
	aImp[07] := "IPI"							      //07 IPI
	aImp[08] := MaFisRet(1,"IT_BASEIPI" )		//08 Base do IPI
	aImp[09] := MaFisRet(1,"IT_ALIQIPI" )		//09 Aliquota do IPI
	aImp[10] := MaFisRet(1,"IT_VALIPI"  )		//10 Valor do IPI
	aImp[11] := "PIS"							      //11 PIS/PASEP
	aImp[12] := MaFisRet(1,"IT_BASEPIS" )		//12 Base do PIS
	aImp[13] := MaFisRet(1,"IT_ALIQPIS" )		//13 Aliquota do PIS
	aImp[14] := MaFisRet(1,"IT_VALPIS"  )		//14 Valor do PIS
	aImp[15] := "COFINS"							      //15 COFINS
	aImp[16] := MaFisRet(1,"IT_BASECOF" )		//16 Base do COFINS
	aImp[17] := MaFisRet(1,"IT_ALIQCOF" )		//17 Aliquota COFINS
	aImp[18] := MaFisRet(1,"IT_VALCOF"  )		//18 Valor do COFINS
	//aImp[19] := "IBS "							      //15 IBS
	// aImp[20] := "0"		//16 Base do IBS
	// aImp[21] := "0"		//17 Aliquota IBS
	// aImp[22] := "0"		//18 Valor do IBS
	//aImp[23] := "CBS"							      //15 CBS
	// aImp[24] := "0"		//16 Base do CBS
	// aImp[25] := "0"		//17 Aliquota CBS
	// aImp[26] := "0"		//18 Valor do CBS

	//MaFisRet(1,"IT_TRIBGEN" )	
	MaFisEnd()
return aImp
