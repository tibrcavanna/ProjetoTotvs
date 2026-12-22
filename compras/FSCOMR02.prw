#Include "Totvs.ch"
#Include "RPTDef.ch"
#Include "FWPrintSetup.ch"

// Cores do layout
#DEFINE CLR_AZULESC  RGB(  8,  76, 145)
#DEFINE CLR_AZULCLA  RGB( 30, 115, 190)
#DEFINE CLR_ZEBRA    RGB(235, 242, 250)
#DEFINE CLR_LARANJA  RGB(245, 130,  32)
#DEFINE CLR_AMARELO  RGB(250, 190,  40)
#DEFINE CLR_TEXTO    RGB( 20,  45,  90)
#DEFINE CLR_BRANCA   RGB(255, 255, 255)

// Alinhamentos do SayAlign
#DEFINE ALH_ESQ  0
#DEFINE ALH_DIR  1
#DEFINE ALH_CEN  2
#DEFINE ALV_CEN  0

// Medidas da página (A4 paisagem em 72 dpi = 842 x 595)
#DEFINE COL_INI   20
#DEFINE COL_FIN  822
#DEFINE LIN_ROD  550

// Posições do array de cabeçalho
#DEFINE CAB_EMPNOM   1
#DEFINE CAB_EMPEND   2
#DEFINE CAB_EMPCID   3
#DEFINE CAB_EMPCGC   4
#DEFINE CAB_EMPTEL   5
#DEFINE CAB_NUMPED   6
#DEFINE CAB_EMISSA   7
#DEFINE CAB_FORNOM   8
#DEFINE CAB_FOREND   9
#DEFINE CAB_FORCOM  10
#DEFINE CAB_FORCID  11
#DEFINE CAB_FORPAI  12
#DEFINE CAB_FORCGC  13
#DEFINE CAB_COMPRA  14
#DEFINE CAB_EMAIL   15
#DEFINE CAB_MOEDA   16
#DEFINE CAB_OBS     17
#DEFINE CAB_CONDPG  18
#DEFINE CAB_INCOTE  19
#DEFINE CAB_TOTAL   20
#DEFINE CAB_SIMBOL  21
#DEFINE CAB_TAMANH  21

// Posição da altura da linha no array de item
#DEFINE ITE_ALTURA  11

/*/{Protheus.doc} FSCOMR02
    Impressão em PDF do Pedido de Compra no layout corporativo Cavanna.
    Chamada pelo menu "Outras Ações" do Pedido de Compras (MATA121), via PE MT121BRW.
    Imprime somente o pedido posicionado no browse (SC7).
    Parâmetros opcionais (usam o valor padrão se não existirem):
    FS_PCLOGO - caminho do logotipo no servidor (padrão \SYSTEM\CAVANNA.JPG)
    FS_PCSITE - site impresso no rodapé (padrão www.cavanna.com.br)
    FS_PCOBS  - observação padrão quando os itens não têm C7_OBS
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @version 1.0
/*/
User Function FSCOMR02()
    Local a_Area   := GetArea()
    Local c_FilPed := SC7->C7_FILIAL
    Local c_NumPed := SC7->C7_NUM

    If SC7->(EoF()) .Or. Empty(c_NumPed)
        FWAlertWarning("Nenhum pedido de compra posicionado.", "Atenção")
    Else
        FWMsgRun(, {|| fImprime(c_FilPed, c_NumPed) }, "Pedido de Compra", "Gerando PDF do pedido " + AllTrim(c_NumPed) + "...")
    EndIf

    RestArea(a_Area)
Return Nil

/*/{Protheus.doc} fImprime
    Monta o objeto de impressão e controla as páginas do relatório.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param c_FilPed, character, filial do pedido
    @param c_NumPed, character, número do pedido
/*/
Static Function fImprime(c_FilPed, c_NumPed)
    Local c_Arquivo := "PC_" + AllTrim(c_NumPed) + "_" + FwTimeStamp() + ".pdf"
    Local a_Cab     := {}
    Local a_Itens   := {}
    Local n_I       := 0
    Local n_AltFim  := 0

    Private o_Print  := Nil
    Private n_PagAtu := 0
    Private n_Lin    := 0
    Private a_Cols   := {}

    Private o_F7    := TFont():New("Arial", NIL,  7, NIL, .F., NIL, NIL, NIL, NIL, .F., .F.)
    Private o_F8    := TFont():New("Arial", NIL,  8, NIL, .F., NIL, NIL, NIL, NIL, .F., .F.)
    Private o_F9    := TFont():New("Arial", NIL,  9, NIL, .F., NIL, NIL, NIL, NIL, .F., .F.)
    Private o_F9N   := TFont():New("Arial", NIL,  9, NIL, .T., NIL, NIL, NIL, NIL, .F., .F.)
    Private o_F10N  := TFont():New("Arial", NIL, 10, NIL, .T., NIL, NIL, NIL, NIL, .F., .F.)
    Private o_F11N  := TFont():New("Arial", NIL, 11, NIL, .T., NIL, NIL, NIL, NIL, .F., .F.)
    Private o_F13N  := TFont():New("Arial", NIL, 13, NIL, .T., NIL, NIL, NIL, NIL, .F., .F.)
    Private o_F16N  := TFont():New("Arial", NIL, 16, NIL, .T., NIL, NIL, NIL, NIL, .F., .F.)
    Private o_F20N  := TFont():New("Arial", NIL, 20, NIL, .T., NIL, NIL, NIL, NIL, .F., .F.)

    Private o_BrAzulE := TBrush():New(, CLR_AZULESC)
    Private o_BrAzulC := TBrush():New(, CLR_AZULCLA)
    Private o_BrZebra := TBrush():New(, CLR_ZEBRA)
    Private o_BrLaran := TBrush():New(, CLR_LARANJA)
    Private o_BrAmare := TBrush():New(, CLR_AMARELO)

    // Colunas da grade de itens: {Título, Largura, Alinhamento}
    a_Cols := { ;
        {"Pos."            ,  35, ALH_CEN}, ;
        {"Código Cavanna"  ,  75, ALH_CEN}, ;
        {"Descrição"       , 170, ALH_ESQ}, ;
        {"NCM"             ,  75, ALH_CEN}, ;
        {"Qtd."            ,  50, ALH_CEN}, ;
        {"Unidade"         ,  60, ALH_CEN}, ;
        {"Preço Unitário"  ,  85, ALH_CEN}, ;
        {"Preço Total"     ,  85, ALH_CEN}, ;
        {"Desconto %"      ,  60, ALH_CEN}, ;
        {"Prazo de Entrega", 107, ALH_CEN}  ;
    }

    a_Cab   := fDadosCab()
    a_Itens := fDadosIte(c_FilPed, c_NumPed, a_Cab)

    If Empty(a_Itens)
        FWAlertWarning("Não foram encontrados itens para o pedido " + AllTrim(c_NumPed) + ".", "Atenção")
    Else
        o_Print := FWMSPrinter():New(c_Arquivo, IMP_PDF, .F., , .T.)
        o_Print:cPathPDF := GetTempPath()
        o_Print:SetResolution(72)
        o_Print:SetLandscape()
        o_Print:SetPaperSize(DMPAPER_A4)
        o_Print:SetMargin(0, 0, 0, 0)
        o_Print:SetViewPDF(.T.)

        fNovaPag(a_Cab, .T., .T.)

        For n_I := 1 To Len(a_Itens)
            If n_Lin + a_Itens[n_I][ITE_ALTURA] > LIN_ROD - 5
                fNovaPag(a_Cab, .F., .T.)
            EndIf
            fImpItem(a_Itens[n_I], n_I)
        Next n_I

        // Condições, total e observações precisam caber inteiros na página
        n_AltFim := 12 + 52 + 12 + 22 + (Len(a_Cab[CAB_OBS]) * 11) + 8
        If n_Lin + n_AltFim > LIN_ROD
            fNovaPag(a_Cab, .F., .F.)
        EndIf

        fImpTotais(a_Cab)
        fImpObs(a_Cab)
        fRodape(a_Cab)

        o_Print:EndPage()
        o_Print:Preview()

        FreeObj(o_Print)
    EndIf
Return Nil

/*/{Protheus.doc} fDadosCab
    Carrega dados da empresa, do pedido (SC7 posicionada) e do fornecedor.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @return a_Cab, array, dados do cabeçalho (posições CAB_*)
/*/
Static Function fDadosCab()
    Local a_Area   := GetArea()
    Local a_Cab    := Array(CAB_TAMANH)
    Local a_Emp    := {}
    Local a_Campos := {"M0_NOMECOM", "M0_ENDENT", "M0_BAIRENT", "M0_CIDENT", "M0_ESTENT", "M0_CEPENT", "M0_TEL", "M0_CGC"}
    Local n_Moeda  := Max(1, SC7->C7_MOEDA)
    Local c_Compl  := ""
    Local c_Pais   := ""

    a_Emp := FWSM0Util():GetSM0Data(, , a_Campos)

    a_Cab[CAB_EMPNOM] := AllTrim(fSM0(a_Emp, "M0_NOMECOM"))
    a_Cab[CAB_EMPEND] := AllTrim(fSM0(a_Emp, "M0_ENDENT"))
    If !Empty(fSM0(a_Emp, "M0_BAIRENT"))
        a_Cab[CAB_EMPEND] += " – " + AllTrim(fSM0(a_Emp, "M0_BAIRENT"))
    EndIf
    a_Cab[CAB_EMPCID] := Transform(fSoNum(fSM0(a_Emp, "M0_CEPENT")), "@R 99999-999") + " – " + ;
                         AllTrim(fSM0(a_Emp, "M0_CIDENT")) + " (" + AllTrim(fSM0(a_Emp, "M0_ESTENT")) + ") – Brasil"
    a_Cab[CAB_EMPCGC] := "CNPJ: " + fFmtCGC(fSM0(a_Emp, "M0_CGC"))
    a_Cab[CAB_EMPTEL] := "Tel.: " + AllTrim(fSM0(a_Emp, "M0_TEL"))

    a_Cab[CAB_NUMPED] := "PC" + AllTrim(SC7->C7_NUM)
    a_Cab[CAB_EMISSA] := DToC(SC7->C7_EMISSAO)

    a_Cab[CAB_FORNOM] := SC7->C7_FORNECE + "/" + SC7->C7_LOJA
    a_Cab[CAB_FOREND] := ""
    a_Cab[CAB_FORCOM] := ""
    a_Cab[CAB_FORCID] := ""
    a_Cab[CAB_FORPAI] := ""
    a_Cab[CAB_FORCGC] := ""

    SA2->(DbSetOrder(1))
    If SA2->(MsSeek(xFilial("SA2") + SC7->C7_FORNECE + SC7->C7_LOJA))
        c_Compl := AllTrim(SA2->A2_COMPLEM)
        If !Empty(SA2->A2_BAIRRO)
            c_Compl += IIf(Empty(c_Compl), "", " – ") + AllTrim(SA2->A2_BAIRRO)
        EndIf
        c_Pais := AllTrim(Posicione("SYA", 1, xFilial("SYA") + SA2->A2_PAIS, "YA_DESCR"))

        a_Cab[CAB_FORNOM] := AllTrim(SA2->A2_NOME)
        a_Cab[CAB_FOREND] := AllTrim(SA2->A2_END)
        a_Cab[CAB_FORCOM] := c_Compl
        a_Cab[CAB_FORCID] := Transform(fSoNum(SA2->A2_CEP), "@R 99999-999") + " " + AllTrim(SA2->A2_MUN) + " - " + AllTrim(SA2->A2_EST)
        a_Cab[CAB_FORPAI] := IIf(Empty(c_Pais), "BRASIL", c_Pais)
        a_Cab[CAB_FORCGC] := IIf(SA2->A2_TIPO == "F", "CPF: ", "CNPJ: ") + fFmtCGC(SA2->A2_CGC)
    EndIf

    a_Cab[CAB_COMPRA] := AllTrim(UsrFullName(SC7->C7_USER))
    a_Cab[CAB_EMAIL]  := AllTrim(UsrRetMail(SC7->C7_USER))
    a_Cab[CAB_MOEDA]  := fMoedaISO(n_Moeda)
    a_Cab[CAB_OBS]    := {}
    a_Cab[CAB_CONDPG] := AllTrim(Posicione("SE4", 1, xFilial("SE4") + SC7->C7_COND, "E4_DESCRI"))
    a_Cab[CAB_INCOTE] := fIncoterm(SC7->C7_TPFRETE)
    a_Cab[CAB_TOTAL]  := 0
    a_Cab[CAB_SIMBOL] := AllTrim(SuperGetMV("MV_SIMB" + cValToChar(n_Moeda), .F., "R$"))

    RestArea(a_Area)
Return a_Cab

/*/{Protheus.doc} fDadosIte
    Lê os itens do pedido, acumula o total e as observações.
    Cada item traz os textos das 10 colunas (a descrição como array de linhas)
    e, na posição ITE_ALTURA, a altura da linha na grade.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param c_FilPed, character, filial do pedido
    @param c_NumPed, character, número do pedido
    @param a_Cab, array, cabeçalho (recebe total e observações)
    @return a_Itens, array, itens formatados para impressão
/*/
Static Function fDadosIte(c_FilPed, c_NumPed, a_Cab)
    Local a_Itens  := {}
    Local a_LinDes := {}
    Local c_Qry    := ""
    Local c_Alias  := ""
    Local c_Obs    := ""
    Local c_NCM    := ""
    Local c_Unid   := ""
    Local c_PicPrc := PesqPict("SC7", "C7_PRECO")
    Local c_PicTot := PesqPict("SC7", "C7_TOTAL")
    Local n_Qry    := 0
    Local n_Perc   := 0
    Local o_Qry    := Nil

    c_Qry := "SELECT SC7.C7_ITEM, SC7.C7_PRODUTO, SC7.C7_DESCRI, SC7.C7_UM, SC7.C7_QUANT, "
    c_Qry += "       SC7.C7_PRECO, SC7.C7_TOTAL, SC7.C7_VLDESC, SC7.C7_DATPRF, SC7.C7_OBS, "
    c_Qry += "       SC7.C7_VALIPI, SC7.C7_ICMSRET, SC7.C7_VALFRE, SC7.C7_DESPESA, SC7.C7_SEGURO, "
    c_Qry += "       COALESCE(SB1.B1_POSIPI, ' ') B1_POSIPI, "
    c_Qry += "       COALESCE(SAH.AH_UMRES, ' ') AH_UMRES "
    c_Qry += "  FROM ? SC7 "
    c_Qry += "  LEFT JOIN ? SB1 "
    c_Qry += "    ON SB1.B1_FILIAL = ? "
    c_Qry += "   AND SB1.B1_COD = SC7.C7_PRODUTO "
    c_Qry += "   AND SB1.D_E_L_E_T_ = ' ' "
    c_Qry += "  LEFT JOIN ? SAH "
    c_Qry += "    ON SAH.AH_FILIAL = ? "
    c_Qry += "   AND SAH.AH_UNIMED = SC7.C7_UM "
    c_Qry += "   AND SAH.D_E_L_E_T_ = ' ' "
    c_Qry += " WHERE SC7.D_E_L_E_T_ = ' ' "
    c_Qry += "   AND SC7.C7_FILIAL = ? "
    c_Qry += "   AND SC7.C7_NUM = ? "
    c_Qry += " ORDER BY SC7.C7_ITEM "

    o_Qry := FWPreparedStatement():New(c_Qry)
    o_Qry:SetUnsafe(++n_Qry, RetSqlName("SC7"))
    o_Qry:SetUnsafe(++n_Qry, RetSqlName("SB1"))
    o_Qry:SetString(++n_Qry, xFilial("SB1"))
    o_Qry:SetUnsafe(++n_Qry, RetSqlName("SAH"))
    o_Qry:SetString(++n_Qry, xFilial("SAH"))
    o_Qry:SetString(++n_Qry, c_FilPed)
    o_Qry:SetString(++n_Qry, c_NumPed)

    c_Alias := MPSysOpenQuery(o_Qry:GetFixQuery())

    While !(c_Alias)->(EoF())
        n_Perc   := IIf((c_Alias)->C7_TOTAL > 0, Round((c_Alias)->C7_VLDESC / (c_Alias)->C7_TOTAL * 100, 2), 0)
        a_LinDes := fQuebra(AllTrim((c_Alias)->C7_DESCRI), 38)
        c_NCM    := AllTrim((c_Alias)->B1_POSIPI)
        c_NCM    := IIf(Len(c_NCM) == 8, Transform(c_NCM, "@R 9999.99.99"), c_NCM)
        c_Unid   := IIf(Empty((c_Alias)->AH_UMRES), AllTrim((c_Alias)->C7_UM), Capital(AllTrim((c_Alias)->AH_UMRES)))

        AAdd(a_Itens, { ;
            cValToChar(Val((c_Alias)->C7_ITEM)), ;
            AllTrim((c_Alias)->C7_PRODUTO), ;
            a_LinDes, ;
            c_NCM, ;
            fFmtQtd((c_Alias)->C7_QUANT), ;
            c_Unid, ;
            AllTrim(Transform((c_Alias)->C7_PRECO, c_PicPrc)), ;
            AllTrim(Transform((c_Alias)->C7_TOTAL, c_PicTot)), ;
            AllTrim(Transform(n_Perc, "@E 999.99")) + "%", ;
            DToC(SToD((c_Alias)->C7_DATPRF)), ;
            Len(a_LinDes) * 10 + 14 ;
        })

        // Total do pedido: mercadoria + IPI + ICMS ST + frete + despesas + seguro - descontos
        a_Cab[CAB_TOTAL] += (c_Alias)->C7_TOTAL + (c_Alias)->C7_VALIPI + (c_Alias)->C7_ICMSRET + ;
                            (c_Alias)->C7_VALFRE + (c_Alias)->C7_DESPESA + (c_Alias)->C7_SEGURO - (c_Alias)->C7_VLDESC

        c_Obs := AllTrim((c_Alias)->C7_OBS)
        If !Empty(c_Obs) .And. AScan(a_Cab[CAB_OBS], {|x| x == c_Obs}) == 0
            AAdd(a_Cab[CAB_OBS], c_Obs)
        EndIf

        (c_Alias)->(DbSkip())
    EndDo
    (c_Alias)->(DbCloseArea())

    If Empty(a_Cab[CAB_OBS])
        AAdd(a_Cab[CAB_OBS], AllTrim(SuperGetMV("FS_PCOBS", .F., "Favor confirmar o recebimento deste pedido.")))
    EndIf

    FreeObj(o_Qry)
Return a_Itens

/*/{Protheus.doc} fNovaPag
    Fecha a página atual (se houver) e inicia uma nova com o cabeçalho.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param a_Cab, array, dados do cabeçalho
    @param l_Primeira, logical, .T. imprime os quadros de fornecedor e informações do pedido
    @param l_Grade, logical, .T. imprime o cabeçalho da grade de itens
/*/
Static Function fNovaPag(a_Cab, l_Primeira, l_Grade)
    If n_PagAtu > 0
        fRodape(a_Cab)
        o_Print:EndPage()
    EndIf

    n_PagAtu++
    o_Print:StartPage()

    fCabecalho(a_Cab)

    If l_Primeira
        fQuadros(a_Cab)
        n_Lin := 228
    Else
        n_Lin := 110
    EndIf

    If l_Grade
        fCabGrade()
    EndIf
Return Nil

/*/{Protheus.doc} fCabecalho
    Logotipo, dados da empresa e quadro com número e data de emissão do pedido.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param a_Cab, array, dados do cabeçalho
/*/
Static Function fCabecalho(a_Cab)
    Local c_Logo := AllTrim(SuperGetMV("FS_PCLOGO", .F., "\SYSTEM\CAVANNA.JPG"))
    Local n_Col  := 215

    If File(c_Logo)
        o_Print:SayBitmap(22, COL_INI, c_Logo, 170, 55)
    Else
        o_Print:SayAlign(30, COL_INI, "CAVANNA", o_F20N, 170, 30, CLR_AZULESC, ALH_ESQ, ALV_CEN)
        o_Print:SayAlign(60, COL_INI, "MÁQUINAS E SISTEMAS PARA EMBALAGENS", o_F7, 170, 10, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    EndIf

    o_Print:Line(25, 205, 90, 205, CLR_AZULESC, "-2")

    o_Print:SayAlign(24, n_Col, a_Cab[CAB_EMPNOM], o_F8,  330, 11, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    o_Print:SayAlign(36, n_Col, a_Cab[CAB_EMPEND], o_F8,  330, 11, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    o_Print:SayAlign(48, n_Col, a_Cab[CAB_EMPCID], o_F8,  330, 11, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    o_Print:SayAlign(60, n_Col, a_Cab[CAB_EMPCGC], o_F8,  330, 11, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    o_Print:SayAlign(73, n_Col, a_Cab[CAB_EMPTEL], o_F9N, 330, 12, CLR_TEXTO, ALH_ESQ, ALV_CEN)

    o_Print:FillRect({20, 560, 92, COL_FIN}, o_BrAzulE)
    o_Print:SayAlign(28, 560, "PEDIDO DE COMPRA", o_F13N, 165, 18, CLR_BRANCA, ALH_CEN, ALV_CEN)
    o_Print:SayAlign(50, 560, a_Cab[CAB_NUMPED], o_F20N, 165, 30, CLR_BRANCA, ALH_CEN, ALV_CEN)
    o_Print:Line(30, 727, 82, 727, CLR_BRANCA, "-2")
    o_Print:SayAlign(36, 730, "Data Emissão", o_F8, 90, 12, CLR_BRANCA, ALH_CEN, ALV_CEN)
    o_Print:SayAlign(52, 730, a_Cab[CAB_EMISSA], o_F11N, 90, 16, CLR_BRANCA, ALH_CEN, ALV_CEN)
Return Nil

/*/{Protheus.doc} fQuadros
    Quadros "Fornecedor" e "Informações do Pedido" (somente na primeira página).
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param a_Cab, array, dados do cabeçalho
/*/
Static Function fQuadros(a_Cab)
    Local n_Top := 105
    Local n_Bot := 215
    Local n_L   := 0

    fTitulo(n_Top, COL_INI, 415, "FORNECEDOR")
    o_Print:Box(n_Top, COL_INI, n_Bot, 415, "-2")
    n_L := n_Top + 24
    o_Print:SayAlign(n_L, COL_INI + 5, a_Cab[CAB_FORNOM], o_F10N, 385, 12, CLR_AZULESC, ALH_ESQ, ALV_CEN)
    n_L += 14
    o_Print:SayAlign(n_L, COL_INI + 5, a_Cab[CAB_FOREND], o_F9, 385, 12, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    If !Empty(a_Cab[CAB_FORCOM])
        n_L += 12
        o_Print:SayAlign(n_L, COL_INI + 5, a_Cab[CAB_FORCOM], o_F9, 385, 12, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    EndIf
    n_L += 12
    o_Print:SayAlign(n_L, COL_INI + 5, a_Cab[CAB_FORCID], o_F9, 385, 12, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    n_L += 12
    o_Print:SayAlign(n_L, COL_INI + 5, a_Cab[CAB_FORPAI], o_F9, 385, 12, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    o_Print:SayAlign(n_Bot - 18, COL_INI + 5, a_Cab[CAB_FORCGC], o_F9, 385, 12, CLR_TEXTO, ALH_ESQ, ALV_CEN)

    fTitulo(n_Top, 425, COL_FIN, "INFORMAÇÕES DO PEDIDO")
    o_Print:Box(n_Top, 425, n_Bot, COL_FIN, "-2")
    n_L := n_Top + 26
    o_Print:SayAlign(n_L, 435, "Comprador:", o_F9N, 110, 12, CLR_AZULESC, ALH_ESQ, ALV_CEN)
    o_Print:SayAlign(n_L, 545, a_Cab[CAB_COMPRA], o_F9, 270, 12, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    n_L += 15
    o_Print:SayAlign(n_L, 435, "E-mail:", o_F9N, 110, 12, CLR_AZULESC, ALH_ESQ, ALV_CEN)
    o_Print:SayAlign(n_L, 545, a_Cab[CAB_EMAIL], o_F9, 270, 12, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    n_L += 15
    o_Print:SayAlign(n_L, 435, "Moeda:", o_F9N, 110, 12, CLR_AZULESC, ALH_ESQ, ALV_CEN)
    o_Print:SayAlign(n_L, 545, a_Cab[CAB_MOEDA], o_F9, 270, 12, CLR_TEXTO, ALH_ESQ, ALV_CEN)
Return Nil

/*/{Protheus.doc} fCabGrade
    Cabeçalho da grade de itens.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
/*/
Static Function fCabGrade()
    Local n_Col := COL_INI
    Local n_Alt := 30
    Local n_I   := 0

    o_Print:FillRect({n_Lin, COL_INI, n_Lin + n_Alt, COL_FIN}, o_BrAzulC)
    For n_I := 1 To Len(a_Cols)
        o_Print:SayAlign(n_Lin, n_Col + 2, a_Cols[n_I][1], o_F9N, a_Cols[n_I][2] - 4, n_Alt, CLR_BRANCA, ALH_CEN, ALV_CEN)
        n_Col += a_Cols[n_I][2]
        If n_I < Len(a_Cols)
            o_Print:Line(n_Lin, n_Col, n_Lin + n_Alt, n_Col, CLR_BRANCA, "-1")
        EndIf
    Next n_I
    n_Lin += n_Alt
Return Nil

/*/{Protheus.doc} fImpItem
    Imprime uma linha da grade de itens (linhas pares com fundo zebrado).
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param a_Item, array, item formatado por fDadosIte
    @param n_Seq, numeric, sequência do item no relatório
/*/
Static Function fImpItem(a_Item, n_Seq)
    Local n_Alt    := a_Item[ITE_ALTURA]
    Local n_Col    := COL_INI
    Local n_TopTxt := 0
    Local n_I      := 0
    Local n_J      := 0

    If n_Seq % 2 == 0
        o_Print:FillRect({n_Lin, COL_INI, n_Lin + n_Alt, COL_FIN}, o_BrZebra)
    EndIf

    For n_I := 1 To Len(a_Cols)
        If n_I == 3
            n_TopTxt := n_Lin + (n_Alt - Len(a_Item[3]) * 10) / 2
            For n_J := 1 To Len(a_Item[3])
                o_Print:SayAlign(n_TopTxt + (n_J - 1) * 10, n_Col + 6, a_Item[3][n_J], o_F9, a_Cols[n_I][2] - 10, 10, CLR_TEXTO, ALH_ESQ, ALV_CEN)
            Next n_J
        Else
            o_Print:SayAlign(n_Lin, n_Col + 2, a_Item[n_I], o_F9, a_Cols[n_I][2] - 4, n_Alt, CLR_TEXTO, a_Cols[n_I][3], ALV_CEN)
        EndIf
        n_Col += a_Cols[n_I][2]
    Next n_I

    n_Lin += n_Alt
    o_Print:Line(n_Lin, COL_INI, n_Lin, COL_FIN, CLR_AZULCLA, "-1")
Return Nil

/*/{Protheus.doc} fImpTotais
    Quadro de condições comerciais e total do pedido.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param a_Cab, array, dados do cabeçalho
/*/
Static Function fImpTotais(a_Cab)
    Local n_Top := n_Lin + 12
    Local n_L   := n_Top + 18
    Local c_Tot := a_Cab[CAB_SIMBOL] + " " + AllTrim(Transform(a_Cab[CAB_TOTAL], "@E 999,999,999,999.99"))

    fTitulo(n_Top, COL_INI, 440, "CONDIÇÕES COMERCIAIS")
    o_Print:Box(n_Top, COL_INI, n_Top + 52, 440, "-2")
    o_Print:Line(n_L + 17, COL_INI, n_L + 17, 440, CLR_AZULCLA, "-1")
    o_Print:Line(n_L, 195, n_Top + 52, 195, CLR_AZULCLA, "-1")
    o_Print:SayAlign(n_L, COL_INI + 5, "Pagamento:", o_F9N, 165, 17, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    o_Print:SayAlign(n_L, 200, a_Cab[CAB_CONDPG], o_F9, 235, 17, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    n_L += 17
    o_Print:SayAlign(n_L, COL_INI + 5, "Incoterm:", o_F9N, 165, 17, CLR_TEXTO, ALH_ESQ, ALV_CEN)
    o_Print:SayAlign(n_L, 200, a_Cab[CAB_INCOTE], o_F9, 235, 17, CLR_TEXTO, ALH_ESQ, ALV_CEN)

    o_Print:FillRect({n_Top, 455, n_Top + 4, COL_FIN}, o_BrLaran)
    o_Print:FillRect({n_Top + 4, 455, n_Top + 52, COL_FIN}, o_BrAzulE)
    o_Print:SayAlign(n_Top + 4, 465, "TOTAL DO PEDIDO", o_F16N, 175, 48, CLR_BRANCA, ALH_CEN, ALV_CEN)
    o_Print:Line(n_Top + 12, 645, n_Top + 46, 645, CLR_BRANCA, "-1")
    o_Print:SayAlign(n_Top + 4, 650, c_Tot, o_F20N, 165, 48, CLR_BRANCA, ALH_CEN, ALV_CEN)

    n_Lin := n_Top + 52
Return Nil

/*/{Protheus.doc} fImpObs
    Bloco de observações (C7_OBS dos itens, sem repetição).
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param a_Cab, array, dados do cabeçalho
/*/
Static Function fImpObs(a_Cab)
    Local n_I := 0

    n_Lin += 12
    fTitulo(n_Lin, COL_INI, COL_FIN, "OBSERVAÇÕES")
    n_Lin += 22
    For n_I := 1 To Len(a_Cab[CAB_OBS])
        o_Print:SayAlign(n_Lin, COL_INI + 5, a_Cab[CAB_OBS][n_I], o_F9, COL_FIN - COL_INI - 10, 11, CLR_TEXTO, ALH_ESQ, ALV_CEN)
        n_Lin += 11
    Next n_I
Return Nil

/*/{Protheus.doc} fRodape
    Rodapé com empresa, site, telefone e número da página.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param a_Cab, array, dados do cabeçalho
/*/
Static Function fRodape(a_Cab)
    Local c_Site  := AllTrim(SuperGetMV("FS_PCSITE", .F., "www.cavanna.com.br"))
    Local n_Larg  := COL_FIN - COL_INI

    o_Print:Line(LIN_ROD, COL_INI, LIN_ROD, COL_FIN, CLR_AZULCLA, "-2")
    o_Print:SayAlign(LIN_ROD + 8,  COL_INI, a_Cab[CAB_EMPNOM], o_F9, n_Larg, 11, CLR_TEXTO, ALH_CEN, ALV_CEN)
    o_Print:SayAlign(LIN_ROD + 20, COL_INI, c_Site + "  |  " + a_Cab[CAB_EMPTEL], o_F9, n_Larg, 11, CLR_TEXTO, ALH_CEN, ALV_CEN)
    o_Print:SayAlign(LIN_ROD + 20, COL_INI, "Página " + cValToChar(n_PagAtu), o_F7, 100, 11, CLR_TEXTO, ALH_ESQ, ALV_CEN)

    o_Print:FillRect({LIN_ROD + 14, 720, LIN_ROD + 30, 750}, o_BrLaran)
    o_Print:FillRect({LIN_ROD + 14, 755, LIN_ROD + 30, 785}, o_BrAmare)
    o_Print:FillRect({LIN_ROD + 14, 790, LIN_ROD + 30, COL_FIN}, o_BrAzulC)
Return Nil

/*/{Protheus.doc} fTitulo
    Barra azul com o título de uma seção.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param n_Top, numeric, linha superior
    @param n_Left, numeric, coluna inicial
    @param n_Right, numeric, coluna final
    @param c_Titulo, character, texto do título
/*/
Static Function fTitulo(n_Top, n_Left, n_Right, c_Titulo)
    o_Print:FillRect({n_Top, n_Left, n_Top + 18, n_Right}, o_BrAzulC)
    o_Print:SayAlign(n_Top, n_Left + 5, c_Titulo, o_F10N, n_Right - n_Left - 10, 18, CLR_BRANCA, ALH_ESQ, ALV_CEN)
Return Nil

/*/{Protheus.doc} fSM0
    Retorna o valor de um campo do array devolvido por FWSM0Util():GetSM0Data.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param a_Emp, array, dados da SM0
    @param c_Campo, character, nome do campo
    @return c_Ret, character, conteúdo do campo
/*/
Static Function fSM0(a_Emp, c_Campo)
    Local c_Ret := ""
    Local n_Pos := 0

    If ValType(a_Emp) == "A"
        n_Pos := AScan(a_Emp, {|x| AllTrim(x[1]) == c_Campo})
    EndIf
    If n_Pos > 0
        c_Ret := cValToChar(a_Emp[n_Pos][2])
    EndIf
Return c_Ret

/*/{Protheus.doc} fSoNum
    Mantém apenas os dígitos de um texto.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param c_Texto, character, texto de origem
    @return c_Ret, character, somente números
/*/
Static Function fSoNum(c_Texto)
    Local c_Ret := ""
    Local n_I   := 0

    c_Texto := AllTrim(cValToChar(c_Texto))
    For n_I := 1 To Len(c_Texto)
        If IsDigit(SubStr(c_Texto, n_I, 1))
            c_Ret += SubStr(c_Texto, n_I, 1)
        EndIf
    Next n_I
Return c_Ret

/*/{Protheus.doc} fFmtCGC
    Formata CNPJ ou CPF.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param c_CGC, character, CNPJ/CPF sem máscara
    @return c_Ret, character, documento formatado
/*/
Static Function fFmtCGC(c_CGC)
    Local c_Num := fSoNum(c_CGC)
    Local c_Ret := AllTrim(c_CGC)

    If Len(c_Num) == 14
        c_Ret := Transform(c_Num, "@R 99.999.999/9999-99")
    ElseIf Len(c_Num) == 11
        c_Ret := Transform(c_Num, "@R 999.999.999-99")
    EndIf
Return c_Ret

/*/{Protheus.doc} fFmtQtd
    Formata a quantidade sem casas decimais quando ela for inteira.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param n_Qtd, numeric, quantidade
    @return c_Ret, character, quantidade formatada
/*/
Static Function fFmtQtd(n_Qtd)
    Local c_Ret := AllTrim(Transform(n_Qtd, PesqPict("SC7", "C7_QUANT")))

    If n_Qtd == Int(n_Qtd)
        c_Ret := AllTrim(Transform(n_Qtd, "@E 999,999,999"))
    EndIf
Return c_Ret

/*/{Protheus.doc} fIncoterm
    Converte o tipo de frete do pedido (C7_TPFRETE) em texto.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param c_TpFrete, character, tipo de frete
    @return c_Ret, character, descrição do frete
/*/
Static Function fIncoterm(c_TpFrete)
    Local c_Ret := ""

    Do Case
        Case c_TpFrete == "C"
            c_Ret := "CIF"
        Case c_TpFrete == "F"
            c_Ret := "FOB"
        Case c_TpFrete == "T"
            c_Ret := "Por conta de terceiros"
        Case c_TpFrete == "R"
            c_Ret := "Por conta do remetente"
        Case c_TpFrete == "D"
            c_Ret := "Por conta do destinatário"
        Case c_TpFrete == "S"
            c_Ret := "Sem frete"
    EndCase
Return c_Ret

/*/{Protheus.doc} fMoedaISO
    Retorna o código ISO da moeda do pedido a partir do símbolo (MV_SIMBn).
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param n_Moeda, numeric, moeda do pedido (C7_MOEDA)
    @return c_Ret, character, código da moeda
/*/
Static Function fMoedaISO(n_Moeda)
    Local c_Simb := AllTrim(SuperGetMV("MV_SIMB" + cValToChar(n_Moeda), .F., ""))
    Local c_Ret  := c_Simb

    Do Case
        Case n_Moeda == 1 .Or. c_Simb == "R$"
            c_Ret := "BRL"
        Case c_Simb $ "US$|U$|USD"
            c_Ret := "USD"
        Case c_Simb $ "EUR|€"
            c_Ret := "EUR"
    EndCase
Return c_Ret

/*/{Protheus.doc} fQuebra
    Quebra um texto em linhas de até n_Tam caracteres, respeitando palavras.
    @type  function
    @author Lucas Mendonça
    @since 13/12/2026
    @param c_Texto, character, texto de origem
    @param n_Tam, numeric, tamanho máximo da linha
    @return a_Ret, array, linhas do texto (ao menos uma)
/*/
Static Function fQuebra(c_Texto, n_Tam)
    Local a_Ret := {}
    Local n_Qtd := MLCount(c_Texto, n_Tam)
    Local n_X   := 0

    For n_X := 1 To n_Qtd
        AAdd(a_Ret, AllTrim(MemoLine(c_Texto, n_Tam, n_X)))
    Next n_X

    If Empty(a_Ret)
        AAdd(a_Ret, "")
    EndIf
Return a_Ret
