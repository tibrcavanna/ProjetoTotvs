
// Bibliotecas 
#Include "Totvs.ch"
#Include "TopConn.ch"
#Include "RPTDef.ch"
#Include "FWPrintSetup.ch"

/*========================================================================================================================
{Protheus.doc} TECPDF
@Descrição Geração de PDF da cotação de assistência técnica Cavanna
@type function
@author Anna Lamm
@since 11/06/2026
@version 1.1
========================================================================================================================*/
User Function TECPDF()
    Local aArea    := GetArea()
    Local cArquivo := "PDFTECNICOS_" + dToS(Date()) + "_" + ;
                      StrTran(Time(), ":", "-") + ".pdf"

    Processa({|| fImprime(cArquivo)})

    RestArea(aArea)
Return

/*/{Protheus.doc} fImprime
Rotina interna de impressão.
@type function
@author Anna Lamm
@since 11/06/2026
/*/
Static Function fImprime(cArquivo)
    Local aArea := GetArea()
    Local nLinPag := 0

    // Medidas gerais
    Private nColIni := 20
    Private nColFin := 570
    Private nLinCab := 115
    Private nLinRod := 770

    // Padrão de margens do corpo do documento
    Private nColCorpoIni := nColIni + 35
    Private nColCorpoFim := nColFin - 35

    // O modelo comercial possui quatro paginas fixas.
    Private nTotPag := 4
    Private nPagAtu := 0

    // Fontes do cabeçalho e rodapé
    Private oFontEmp := TFont():New( ;
        "Arial", 9, 10, .T., .T., 0, .T., 0, .T., .F. ;
    )

    Private oFontRot := TFont():New( ;
        "Arial", 9, 12, .T., .T., 0, .T., 0, .T., .F. ;
    )

    Private oFontNiv1 := TFont():New( ;
        "Arial", 9, 14, .T., .T., 0, .T., 0, .T., .F. ;
    )

    Private oFontDad := TFont():New( ;
        "Arial", 9, 9, .F., .F., 0, .T., 0, .T., .F. ;
    )

    Private oFontPag := TFont():New( ;
        "Arial", 9, 9, .T., .F., 0, .T., 0, .T., .F. ;
    )

    Private oFontTit := TFont():New( ;
        "Arial", 9, 11, .T., .F., 0, .T., 0, .T., .F. ;
    )

    Private oFontSec := TFont():New( ;
        "Arial Bold", 9, 11, .T., .F., 0, .T., 0, .T., .F. ;
    )

    Private oFontCon := TFont():New( ;
        "Arial", 9, 11, .F., .F., 0, .T., 0, .T., .F. ;
    )

    Private oFontCorpo := TFont():New( ;
        "Arial", 9, 12, .F., .F., 0, .T., 0, .T., .F. ;
    )

    Private oFontNota := TFont():New( ;
        "Arial", 9, 12, .F., .F., 0, .T., 0, .T., .F. ;
    )

    Private oFontBol := TFont():New( ;
        "Arial", 9, 17, .T., .F., 0, .T., 0, .T., .F. ;
    )

    Private oFontTab := TFont():New( ;
        "Arial", 9, 7, .F., .F., 0, .T., 0, .T., .F. ;
    )

    Private oFontTabB := TFont():New( ;
        "Arial", 9, 7, .T., .F., 0, .T., 0, .T., .F. ;
    )

    Private oPrintPvt := Nil

    oPrintPvt := FWMSPrinter():New( ;
        cArquivo, ;
        IMP_PDF, ;
        .F., ;
        , ;
        .T., ;
        , ;
        @oPrintPvt, ;
        , ;
        , ;
        , ;
        , ;
        .T. ;
    )

    // O arquivo e criado na pasta temporaria do servidor Protheus.
    oPrintPvt:cPathPDF := GetTempPath()
    oPrintPvt:SetResolution(72)
    oPrintPvt:SetPortrait()
    oPrintPvt:SetPaperSize(DMPAPER_A4)
    oPrintPvt:SetMargin(0, 0, 0, 0)

    fPagina1()
    nLinPag := fPagina2()
    fPagina3(nLinPag)

    fFechPag()
    oPrintPvt:Preview()

    RestArea(aArea)
Return

// ---------------------------------------------------------------------------
// Pagina 1: dados do projeto, cliente e contatos.
// ---------------------------------------------------------------------------
Static Function fPagina1()

    fNovaPag()

    fDadProj()
    fContCav()
    fImgCav()

Return

// ---------------------------------------------------------------------------
// Dados do projeto apresentados acima do contato Cavanna.
// Oferta: AB3_NUMORC
// Projeto: AB3_XPROJE
// Descrição do Projeto: AB4_XDESCR
// Cliente: AB3_CODCLI -> SA1
// ---------------------------------------------------------------------------
Static Function fDadProj()
    Local aDados   := fBusProj()
    Local nLin     := nLinCab + 35
    Local nColTit  := nColCorpoIni + 55
    Local nColDad  := nColCorpoIni + 210

    oPrintPvt:Say(nLin, nColTit, "Oferta no.:", oFontRot)
    oPrintPvt:Say(nLin, nColDad, aDados[1], oFontCorpo)

    nLin += 30
    oPrintPvt:Say(nLin, nColTit, "Projeto:", oFontRot)
    nLin := fQbrTxt( ;
        aDados[2], ;
        nLin, ;
        nColDad, ;
        58, ;
        15, ;
        oFontCorpo ;
    )

    nLin += 15
    oPrintPvt:Say(nLin, nColTit, "Descrição do Projeto:", oFontRot)
    oPrintPvt:Say(nLin, nColDad, aDados[3], oFontCorpo)

    nLin += 30
    oPrintPvt:Say(nLin, nColTit, "Cliente:", oFontRot)
    oPrintPvt:Say(nLin, nColDad, aDados[4], oFontCorpo)

    nLin += 17
    oPrintPvt:Say(nLin, nColDad, aDados[5], oFontCorpo)

    nLin += 17
    oPrintPvt:Say(nLin, nColDad, aDados[6], oFontCorpo)

Return

// ---------------------------------------------------------------------------
// Busca os dados do projeto nas tabelas AB3 e AB4.
// Usa AB3 atualmente posicionada como chave do orçamento.
// ---------------------------------------------------------------------------
Static Function fBusProj()
    Local aArea    := GetArea()
    Local aDados   := { ;
        "-", ;
        "-", ;
        "-", ;
        "-", ;
        "-", ;
        "-" ;
    }
    Local cNumOrc  := ""
    Local cCodCli  := ""
    Local cLojaCli := ""
    Local cQry     := ""
    Local cAlias   := GetNextAlias()
    Local oQry     := Nil
    Local nQry     := 0

    If Select("AB3") > 0
        DbSelectArea("AB3")

        If !EoF() .And. FieldPos("AB3_NUMORC") > 0
            cNumOrc := AllTrim(AB3->AB3_NUMORC)
        EndIf

        If !EoF() .And. FieldPos("AB3_CODCLI") > 0
            cCodCli := AllTrim(AB3->AB3_CODCLI)
        EndIf

        If !EoF() .And. FieldPos("AB3_LOJA") > 0
            cLojaCli := AllTrim(AB3->AB3_LOJA)
        EndIf
    EndIf

    If !Empty(cNumOrc)
        cQry := "SELECT "
        cQry += " AB3.AB3_NUMORC NUMORC, "
        cQry += " AB3.AB3_XPROJE XPROJE, "
        cQry += " AB4.AB4_XDESCR XDESCR "
        cQry += "FROM ? AB3 "
        cQry += "LEFT JOIN ? AB4 ON ( "
        cQry += " AB4.AB4_FILIAL = AB3.AB3_FILIAL "
        cQry += " AND AB4.AB4_NUMORC = AB3.AB3_NUMORC "
        cQry += " AND AB4.D_E_L_E_T_ = ' ' "
        cQry += ") "
        cQry += "WHERE AB3.D_E_L_E_T_ = ' ' "
        cQry += " AND AB3.AB3_FILIAL = ? "
        cQry += " AND AB3.AB3_NUMORC = ? "

        oQry := FWPreparedStatement():New(cQry)
        oQry:SetUnsafe(++nQry, RetSqlName("AB3"))
        oQry:SetUnsafe(++nQry, RetSqlName("AB4"))
        oQry:SetString(++nQry, xFilial("AB3"))
        oQry:SetString(++nQry, cNumOrc)
        cQry := oQry:GetFixQuery()

        DbUseArea(.T., "TOPCONN", TcGenQry(,, cQry), cAlias, .F., .T.)

        If !(cAlias)->(EoF())
            If !Empty((cAlias)->NUMORC)
                aDados[1] := AllTrim((cAlias)->NUMORC)
            EndIf

            If !Empty((cAlias)->XPROJE)
                aDados[2] := AllTrim((cAlias)->XPROJE)
            EndIf

            If !Empty((cAlias)->XDESCR)
                aDados[3] := AllTrim((cAlias)->XDESCR)
            EndIf
        EndIf

        (cAlias)->(DbCloseArea())
    EndIf

    If !Empty(cCodCli)
        fBusCli(cCodCli, cLojaCli, @aDados)
    EndIf

    RestArea(aArea)

Return aDados

// ---------------------------------------------------------------------------
// Busca os dados cadastrais do cliente na SA1.
// ---------------------------------------------------------------------------
Static Function fBusCli(cCodCli, cLojaCli, aDados)
    Local cQry   := ""
    Local cAlias := GetNextAlias()
    Local oQry   := Nil
    Local nQry   := 0
    Local cEnd   := ""
    Local cCep   := ""

    cQry := "SELECT "
    cQry += " A1_NOME, "
    cQry += " A1_END, "
    cQry += " A1_MUN, "
    cQry += " A1_EST, "
    cQry += " A1_CEP "
    cQry += "FROM ? SA1 "
    cQry += "WHERE SA1.D_E_L_E_T_ = ' ' "
    cQry += " AND SA1.A1_FILIAL = ? "
    cQry += " AND SA1.A1_COD = ? "

    If !Empty(cLojaCli)
        cQry += " AND SA1.A1_LOJA = ? "
    EndIf

    oQry := FWPreparedStatement():New(cQry)
    oQry:SetUnsafe(++nQry, RetSqlName("SA1"))
    oQry:SetString(++nQry, xFilial("SA1"))
    oQry:SetString(++nQry, cCodCli)

    If !Empty(cLojaCli)
        oQry:SetString(++nQry, cLojaCli)
    EndIf

    cQry := oQry:GetFixQuery()

    DbUseArea(.T., "TOPCONN", TcGenQry(,, cQry), cAlias, .F., .T.)

    If !(cAlias)->(EoF())
        If !Empty((cAlias)->A1_NOME)
            aDados[4] := AllTrim((cAlias)->A1_NOME)
        EndIf

        cEnd := AllTrim((cAlias)->A1_END)

        If !Empty((cAlias)->A1_MUN)
            cEnd += If(!Empty(cEnd), " ", "") + AllTrim((cAlias)->A1_MUN)
        EndIf

        If !Empty((cAlias)->A1_EST)
            cEnd += If(!Empty(cEnd), " - ", "") + AllTrim((cAlias)->A1_EST)
        EndIf

        If !Empty(cEnd)
            aDados[5] := cEnd
        EndIf

        cCep := fFmtCep((cAlias)->A1_CEP)

        If !Empty(cCep)
            aDados[6] := "CEP: " + cCep
        EndIf
    EndIf

    (cAlias)->(DbCloseArea())

Return

// ---------------------------------------------------------------------------
// Contatos fixos da Cavanna apresentados em todos os PDFs.
// ---------------------------------------------------------------------------
Static Function fContCav()
    Local nLinTit := nLinCab + 240
    Local nLinDad := nLinTit + 25
    Local nColEsq := nColCorpoIni + 25
    Local nColTit := nColEsq
    Local nColDir := 300

    oPrintPvt:Say( ;
        nLinTit, ;
        nColTit, ;
        "Contato Cavanna:", ;
        oFontRot ;
    )

    // Contato comercial
    oPrintPvt:Say(nLinDad,      nColEsq, "Evandro Meneses",                 oFontCorpo)
    oPrintPvt:Say(nLinDad + 17, nColEsq, "Tel.:     +55 11 4431-8735",     oFontCorpo)
    oPrintPvt:Say(nLinDad + 34, nColEsq, "Mobile: +55 11 9 8136-7938",     oFontCorpo)
    oPrintPvt:Say(nLinDad + 51, nColEsq, "Email: vendas@cavannagroup.com", oFontCorpo)

    // Contato de assistência técnica
    oPrintPvt:Say(nLinDad,      nColDir, "Edinei Braga",                       oFontCorpo)
    oPrintPvt:Say(nLinDad + 17, nColDir, "Tel.:     +55 11 4431-8728",         oFontCorpo)
    oPrintPvt:Say(nLinDad + 34, nColDir, "Mobile: +55 11 9 4254-0722",         oFontCorpo)
    oPrintPvt:Say(nLinDad + 51, nColDir, "Email: service.br@cavannagroup.com", oFontCorpo)

Return

// ---------------------------------------------------------------------------
// Imagem fixa da fabrica Cavanna armazenada na pasta SYSTEM.
// ---------------------------------------------------------------------------
Static Function fImgCav()
    Local cImagem := "\SYSTEM\IMG_CAVANNA.PNG"

    // A imagem deve possuir menos de 1 MB para uso pelo caminho relativo.
    oPrintPvt:SayBitmap( ;
        nLinCab + 335, ;
        nColCorpoIni - 10, ;
        cImagem, ;
        nColCorpoFim - nColCorpoIni + 20, ;
        270 ;
    )

Return

// ---------------------------------------------------------------------------
// Página 2: objetivo, escopo, serviço técnico e notas.
// ---------------------------------------------------------------------------
Static Function fPagina2()
    Local nLin       := nLinCab + 25

    fNovaPag()

    nLin := fEscopo(nLin)
    nLin += 5

    nLin := fNotas(nLin)

    nLin := fQuadSrv(nLin)

Return nLin

// ---------------------------------------------------------------------------
// Imprime os itens 1, 2 e 3 a partir dos campos memo da AB3:
// 1. Objetivo          -> AB3_XINFCO
// 2. Escopo técnico    -> AB3_XESCOP
// 3. Serviço técnico   -> AB3_XGARAN
// ---------------------------------------------------------------------------
Static Function fEscopo(nLin)

    nLin := fImpItEs(nLin, "1. OBJETIVO:", fCpoAB3("AB3_XINFCO", "-"))
    nLin := fImpItEs(nLin, "2. ESCOPO TÉCNICO:", fCpoAB3("AB3_XESCOP", "-"))
    nLin := fImpItEs(nLin, "3. SERVIÇO TÉCNICO:", fCpoAB3("AB3_XGARAN", "-"))

Return nLin

// ---------------------------------------------------------------------------
// Imprime titulo fixo e o valor abaixo.
// ---------------------------------------------------------------------------
Static Function fImpItEs(nLin, cTitulo, cTexto)

    oPrintPvt:Say(nLin, nColCorpoIni, cTitulo, oFontNiv1)

    nLin += 30
    nLin := fImpMemo( ;
        cTexto, ;
        nLin, ;
        nColCorpoIni + 15, ;
        84, ;
        16 ;
    )

    nLin += 18

Return nLin

// ---------------------------------------------------------------------------
// Imprime texto memo preservando quebras de linha simples.
// ---------------------------------------------------------------------------
Static Function fImpMemo(cTexto, nLin, nCol, nMaxCar, nEspaco)
    Local cMemo  := AllTrim(cValToChar(cTexto))
    Local cLinha := ""
    Local nPos   := 0

    If Empty(cMemo)
        cMemo := "-"
    EndIf

    cMemo := StrTran(cMemo, Chr(13) + Chr(10), Chr(10))
    cMemo := StrTran(cMemo, Chr(13), Chr(10))

    While .T.
        nPos := At(Chr(10), cMemo)

        If nPos > 0
            cLinha := AllTrim(Left(cMemo, nPos - 1))
            cMemo  := SubStr(cMemo, nPos + 1)
        Else
            cLinha := AllTrim(cMemo)
            cMemo  := ""
        EndIf

        If Empty(cLinha)
            nLin += 8
        Else
            nLin := fQbrTxt( ;
                cLinha, ;
                nLin, ;
                nCol, ;
                nMaxCar, ;
                nEspaco, ;
                oFontCorpo ;
            )

            nLin += 6
        EndIf

        If Empty(cMemo)
            Exit
        EndIf
    EndDo

Return nLin

// ---------------------------------------------------------------------------
// Notas fixas utilizadas nas cotações de assistência técnica.
// ---------------------------------------------------------------------------
Static Function fNotas(nLin)
    Local aNotas := { ;
        "Para agilização da montagem e cumprimento do prazo para entrada em operação, " + ;
            "o cliente deverá disponibilizar mão de obra para auxílio na montagem. " + ;
            "A Cavanna solicita 1 técnico mecânico e 1 eletricista pelo período de 1 semana.", ;
        "Mudanças de layout: a movimentação dos equipamentos e por conta do cliente. " + ;
            "O técnico Cavanna supervisionará a movimentação.", ;
        "Todas as despesas dos técnicos Cavanna são por conta da Cavanna. " + ;
            "Refeição diurna no refeitório do cliente.", ;
        "O serviço será prestado em dias úteis, de segunda a sexta, em horário comercial.", ;
        "Horas sobressalentes e/ou realizadas nos finais de semana e feriados serão " + ;
            "cobradas de acordo com a tabela de tarifas vigente.", ;
        "A Cavanna se exime de fornecer encarregado e técnico de segurança para as " + ;
            "tarefas que serão realizadas.", ;
        "EPIs utilizados exclusivamente na planta da contratante e itens essenciais " + ;
            "de higiene, como touca, balaclava e aventais, devem ser fornecidos pela contratante." ;
    }
    Local nNota      := 0
    Local nColMargem := nColCorpoIni
    Local nColMarc   := nColMargem + 5
    Local nColTexto  := nColMargem + 25

    oPrintPvt:Say(nLin, nColMargem, "Notas:", oFontRot)
    nLin += 22

    For nNota := 1 To Len(aNotas)
        oPrintPvt:Say(nLin + 1, nColMarc, Chr(149), oFontBol)

        nLin := fQbrTxt( ;
            aNotas[nNota], ;
            nLin, ;
            nColTexto, ;
            96, ;
            14, ;
            oFontCorpo ;
        )

        nLin += 4
    Next nNota

Return nLin

// ---------------------------------------------------------------------------
// Quadro fixo com as regras do serviço técnico.
// ---------------------------------------------------------------------------
Static Function fQuadSrv(nLin)
    Local nTopo    := 0
    Local nBase    := 0
    Local nColBox  := nColCorpoIni - 10
    Local nColFim  := nColCorpoFim + 10

    nTopo := nLin

    nLin := fQbrQuad( ;
        "O SERVIÇO TÉCNICO se dará de acordo com as leis Brasileiras em vigor, " + ;
            "que determina o limite " + ;
            "máximo de trabalho semanal para cada técnico conforme abaixo " + ;
        "(horas de viagem excluidas)", ;
        nLin + 10, ;
        nColBox + 10, ;
        100, ;
        13, ;
        oFontCorpo, ;
        nColBox, ;
        nColFim, ;
        @nTopo ;
    )

    nLin += 1
    nLin := fSayQuad("- 6 dias seguidos", nLin, nColBox + 10, oFontCorpo, 13, nColBox, nColFim, @nTopo)
    nLin := fSayQuad("- 11 horas ao dia", nLin, nColBox + 10, oFontCorpo, 13, nColBox, nColFim, @nTopo)
    nLin := fSayQuad("- Sem exceder o limite maximo de 44 horas semanais", nLin, nColBox + 10, oFontCorpo, 20, nColBox, nColFim, @nTopo)

    nLin := fQbrQuad( ;
        "Trabalho Noturno: Se o cliente necessita - por razoes internas de producao - " + ;
            "que o serviço seja executado também à noite, a Cavanna pode autorizar o " + ;
            "trabalho noturno (entende-se como trabalho noturno aquele realizado por um " + ;
            "periodo minimo de 7 horas seguidas, as quais trabalhadas entre as 22h e 6h), " + ;
            "porem com uma limitacao maxima de 8 horas por dia com descanso diurno, e as " + ;
            "condições econômicas serão conforme as indicadas na tabela de tarifas " + ;
        "Cavanna em vigor.", ;
        nLin + 7, ;
        nColBox + 10, ;
        100, ;
        13, ;
        oFontCorpo, ;
        nColBox, ;
        nColFim, ;
        @nTopo ;
    )

    nBase := nLin - 2

    // Bordas do quadro
    fFchQuad(nTopo, nBase, nColBox, nColFim)

Return nBase

// ---------------------------------------------------------------------------
// Imprime uma linha dentro de quadro respeitando o limite util da pagina.
// Se não houver espaço, fecha o quadro atual, abre nova página e continua.
// ---------------------------------------------------------------------------
Static Function fSayQuad(cTexto, nLin, nCol, oFonte, nEspaco, nColBox, nColFim, nTopo)

    nLin := fPgQuad(nLin, nEspaco, nColBox, nColFim, @nTopo)

    oPrintPvt:Say(nLin, nCol, cTexto, oFonte)
    nLin += nEspaco

Return nLin

// ---------------------------------------------------------------------------
// Imprime texto com quebra automática dentro de quadro e página quando necessário.
// ---------------------------------------------------------------------------
Static Function fQbrQuad( ;
    cTexto, ;
    nLin, ;
    nCol, ;
    nMaxCar, ;
    nEspaco, ;
    oFonte, ;
    nColBox, ;
    nColFim, ;
    nTopo )

    Local cRestante := AllTrim(cTexto)
    Local cLinha    := ""
    Local nCorte    := 0

    While !Empty(cRestante)

        If Len(cRestante) <= nMaxCar
            cLinha    := cRestante
            cRestante := ""
        Else
            nCorte := nMaxCar

            While nCorte > 1 .And. SubStr(cRestante, nCorte, 1) != " "
                nCorte--
            EndDo

            If nCorte == 1
                nCorte := nMaxCar
            EndIf

            cLinha    := AllTrim(Left(cRestante, nCorte))
            cRestante := AllTrim(SubStr(cRestante, nCorte + 1))
        EndIf

        nLin := fPgQuad(nLin, nEspaco, nColBox, nColFim, @nTopo)

        oPrintPvt:Say(nLin, nCol, cLinha, oFonte)
        nLin += nEspaco

    EndDo

Return nLin

// ---------------------------------------------------------------------------
// Quebra de pagina dentro de quadro mantendo a borda/formato.
// ---------------------------------------------------------------------------
Static Function fPgQuad(nLin, nAltura, nColBox, nColFim, nTopo)
    Local nLimiteCorpo := nLinRod - 35
    Local nBase        := 0

    If nLin + nAltura > nLimiteCorpo
        nBase := nLin + 3

        If nBase > nTopo
            fFchQuad(nTopo, nBase, nColBox, nColFim)
        EndIf

        fNovaPag()

        nTopo := nLinCab + 25
        nLin  := nTopo + 10
    EndIf

Return nLin

// ---------------------------------------------------------------------------
// Fecha as bordas do trecho atual do quadro.
// ---------------------------------------------------------------------------
Static Function fFchQuad(nTopo, nBase, nColBox, nColFim)

    oPrintPvt:Line(nTopo, nColBox, nTopo, nColFim)
    oPrintPvt:Line(nTopo, nColBox, nBase, nColBox)
    oPrintPvt:Line(nTopo, nColFim, nBase, nColFim)
    oPrintPvt:Line(nBase, nColBox, nBase, nColFim)

Return

// ---------------------------------------------------------------------------
// Página 3: preço e condições de fornecimento.
// ---------------------------------------------------------------------------
Static Function fPagina3(nLinIni)
    Local nLin := 0

    If nPagAtu > 2 .And. nLinIni > 0
        nLin := nLinIni + 40
    Else
        fNovaPag()
        nLin := nLinCab + 30
    EndIf

    nLin := fPgLin(nLin, 130)

    oPrintPvt:Say(nLin, nColCorpoIni, "4. PRECO:", oFontNiv1)

    nLin := fGridPrc(nLin + 35)

    nLin += 40
    nLin := fPgLin(nLin, 90)

    oPrintPvt:Say(nLin, nColCorpoIni, "5. CONDIÇÕES DE FORNECIMENTO:", oFontNiv1)

    nLin += 35
    nLin := fCondFor(nLin)

    nLin += 15
    fConsGer(nLin)

Return nLin

// ---------------------------------------------------------------------------
// Condições de fornecimento preenchidas a partir do memo AB3_XINFCO.
// ---------------------------------------------------------------------------
Static Function fCondFor(nLin)
    Local cInfo     := fBusCond()
    Local aCond     := fDivCond(cInfo)
    Local nColTit   := nColCorpoIni
    Local nColTexto := nColCorpoIni + 135
    Local nI        := 0
    Local nLinFim   := 0
    Local cPrazo    := ""
    Local aTitulos  := { ;
        "PRAZO DE ENTREGA", ;
        "VALIDADE DA OFERTA", ;
        "MODALIDADE DE TRANSPORTE", ;
        "FORMA DE PAGAMENTO", ;
        "DOCUMENTAÇÃO" ;
    }

    If Len(aCond) == 1
        aCond := { aCond[1], "-", "-", "-", "-" }
    EndIf

    // Prazo de entrega, validade da oferta, modalidade de transporte e forma de pagamento vêm dos campos da AB3/SE4
    cPrazo   := fCpoAB3("AB3_XPRENT", "")
    aCond[1] := If(Empty(cPrazo), "-", cPrazo + " dias")
    aCond[2] := fCpoAB3("AB3_XVALID", "-")
    aCond[3] := fCpoAB3("AB3_XINCOM", "-")
    aCond[4] := fFrmPag("-")

    For nI := 1 To Len(aTitulos)
        nLin := fPgLin(nLin, 35)

        oPrintPvt:Say(nLin, nColTit, aTitulos[nI], oFontRot)

        nLinFim := fImpMemo( ;
            aCond[nI], ;
            nLin, ;
            nColTexto, ;
            70, ;
            16 ;
        )

        nLin := If(nLinFim > nLin + 35, nLinFim, nLin + 35)
    Next nI

Return nLin

// ---------------------------------------------------------------------------
// Retorna o conteúdo de um campo da AB3 formatado para impressão.
// Se o campo não existir ou estiver vazio, retorna o valor padrão.
// ---------------------------------------------------------------------------
Static Function fCpoAB3(cCampo, cPadrao)
    Local aArea := GetArea()
    Local cRet  := cPadrao
    Local nPos  := 0
    Local xVal  := Nil

    If Select("AB3") > 0
        DbSelectArea("AB3")
        nPos := FieldPos(cCampo)

        If !EoF() .And. nPos > 0
            xVal := FieldGet(nPos)

            If ValType(xVal) == "D"
                cRet := If(Empty(xVal), cPadrao, DToC(xVal))
            ElseIf !Empty(xVal)
                cRet := AllTrim(cValToChar(xVal))
            EndIf
        EndIf
    EndIf

    RestArea(aArea)

Return cRet

// ---------------------------------------------------------------------------
// Retorna a descrição da condição de pagamento (SE4->E4_DESCRI)
// a partir do código informado em AB3_CONPAG.
// ---------------------------------------------------------------------------
Static Function fFrmPag(cPadrao)
    Local cRet  := cPadrao
    Local cCond := fCpoAB3("AB3_CONPAG", "")
    Local cDesc := ""

    If !Empty(cCond)
        cDesc := AllTrim(Posicione("SE4", 1, xFilial("SE4") + PadR(cCond, TamSX3("E4_CODIGO")[1]), "E4_DESCRI"))

        If !Empty(cDesc)
            cRet := cDesc
        EndIf
    EndIf

Return cRet

// ---------------------------------------------------------------------------
// Busca o memo de condições de fornecimento na AB3.
// ---------------------------------------------------------------------------
Static Function fBusCond()
    Local aArea := GetArea()
    Local cInfo := "-"

    If Select("AB3") > 0
        DbSelectArea("AB3")

        If !EoF() .And. FieldPos("AB3_XINFCO") > 0 .And. !Empty(AB3->AB3_XINFCO)
            cInfo := AllTrim(cValToChar(AB3->AB3_XINFCO))
        EndIf
    EndIf

    RestArea(aArea)

Return cInfo

// ---------------------------------------------------------------------------
// Divide o memo AB3_XINFCO nos campos exibidos na secao 5.
// ---------------------------------------------------------------------------
Static Function fDivCond(cTexto)
    Local aCond  := { "", "", "", "", "" }
    Local cMemo  := AllTrim(cValToChar(cTexto))
    Local cLinha := ""
    Local nPos   := 0
    Local nItem  := 0
    Local nI     := 0
    Local lAchou := .F.

    cMemo := StrTran(cMemo, Chr(13) + Chr(10), Chr(10))
    cMemo := StrTran(cMemo, Chr(13), Chr(10))

    While .T.
        nPos := At(Chr(10), cMemo)

        If nPos > 0
            cLinha := AllTrim(Left(cMemo, nPos - 1))
            cMemo  := SubStr(cMemo, nPos + 1)
        Else
            cLinha := AllTrim(cMemo)
            cMemo  := ""
        EndIf

        If fEhTitCd(cLinha, "PRAZO DE ENTREGA")
            nItem  := 1
            lAchou := .T.
            cLinha := fTirTitC(cLinha, "PRAZO DE ENTREGA")
        ElseIf fEhTitCd(cLinha, "VALIDADE DA OFERTA")
            nItem  := 2
            lAchou := .T.
            cLinha := fTirTitC(cLinha, "VALIDADE DA OFERTA")
        ElseIf fEhTitCd(cLinha, "MODALIDADE DE TRANSPORTE")
            nItem  := 3
            lAchou := .T.
            cLinha := fTirTitC(cLinha, "MODALIDADE DE TRANSPORTE")
        ElseIf fEhTitCd(cLinha, "FORMA DE PAGAMENTO")
            nItem  := 4
            lAchou := .T.
            cLinha := fTirTitC(cLinha, "FORMA DE PAGAMENTO")
        ElseIf fEhTitCd(cLinha, "DOCUMENTAÇÃO")
            nItem  := 5
            lAchou := .T.
            cLinha := fTirTitC(cLinha, "DOCUMENTAÇÃO")
        ElseIf fEhTitCd(cLinha, "DOCUMENTACAO")
            nItem  := 5
            lAchou := .T.
            cLinha := fTirTitC(cLinha, "DOCUMENTACAO")
        EndIf

        If nItem >= 1 .And. nItem <= Len(aCond) .And. !Empty(cLinha)
            aCond[nItem] += If(Empty(aCond[nItem]), "", Chr(10)) + cLinha
        EndIf

        If Empty(cMemo)
            Exit
        EndIf
    EndDo

    If !lAchou
        Return { If(Empty(cTexto), "-", cTexto) }
    EndIf

    For nI := 1 To Len(aCond)
        If Empty(AllTrim(cValToChar(aCond[nI])))
            aCond[nI] := "-"
        Else
            aCond[nI] := AllTrim(cValToChar(aCond[nI]))
        EndIf
    Next nI

Return aCond

// ---------------------------------------------------------------------------
// Verifica se a linha inicia com determinado titulo de condicao.
// ---------------------------------------------------------------------------
Static Function fEhTitCd(cLinha, cTitulo)
    Local cLinhaAux := Upper(AllTrim(cLinha))
    Local cTitAux   := Upper(AllTrim(cTitulo))

Return Left(cLinhaAux, Len(cTitAux)) == cTitAux

// ---------------------------------------------------------------------------
// Remove o titulo do inicio da linha de condicao.
// ---------------------------------------------------------------------------
Static Function fTirTitC(cLinha, cTitulo)
    Local cRet := AllTrim(SubStr(AllTrim(cLinha), Len(AllTrim(cTitulo)) + 1))

    If Left(cRet, 1) == ":"
        cRet := AllTrim(SubStr(cRet, 2))
    EndIf

    If Left(cRet, 1) == "-"
        cRet := AllTrim(SubStr(cRet, 2))
    EndIf

Return cRet

// ---------------------------------------------------------------------------
// Grid de preco da proposta.
// Sempre apresenta uma linha de serviço de assistência técnica.
// ---------------------------------------------------------------------------
Static Function fGridPrc(nLin)
    Local aPreco     := fBusPrc()
    Local nDesc      := aPreco[2]
    Local nTotal     := aPreco[3]
    Local nAliqISS   := aPreco[4]
    Local nValorISS  := aPreco[5]
    Local nTotalISS  := aPreco[6]
    Local nCol       := nColIni + 25
    Local nColAtu    := nCol
    Local nAltCab    := 22
    Local nAltLin    := 18
    Local nAltTot    := 18
    Local nBase      := nLin + nAltCab + nAltLin + nAltTot
    Local nI         := 0
    Local nLinTot    := nLin + nAltCab + nAltLin
    Local nColTotIni := 0
    Local nLinFim    := 0
    Local aLarg      := { 20, 145, 25, 35, 55, 30, 60, 30, 45, 65 }
    Local aCab       := { ;
        "Item", ;
        "Descrição", ;
        "Qtd.", ;
        "CNAE", ;
        "Preco unitario", ;
        "Desc.", ;
        "Preco total", ;
        "ISS (%)", ;
        "ISS", ;
        "Preco total com ISS" ;
    }
    Local aLinha     := { ;
        "10", ;
        "SERVIÇO DE ASSISTÊNCIA TÉCNICA", ;
        "1", ;
        "14.02", ;
        "R$ " + fValor(nTotal), ;
        fPercent(nDesc), ;
        "R$ " + fValor(nTotal), ;
        fPercent(nAliqISS), ;
        fValor(nValorISS), ;
        "R$ " + fValor(nTotalISS) ;
    }
    Local aTotal     := { ;
        "", ;
        "", ;
        "", ;
        "", ;
        "Total", ;
        "", ;
        "R$ " + fValor(nTotal), ;
        "-", ;
        fValor(nValorISS), ;
        "R$ " + fValor(nTotalISS) ;
    }

    nColTotIni := nCol + aLarg[1] + aLarg[2] + aLarg[3] + aLarg[4]

    // Linhas horizontais
    oPrintPvt:Line(nLin, nCol, nLin, nCol + fSomaArr(aLarg))
    oPrintPvt:Line(nLin + nAltCab, nCol, nLin + nAltCab, nCol + fSomaArr(aLarg))
    oPrintPvt:Line(nLinTot, nCol, nLinTot, nCol + fSomaArr(aLarg))
    oPrintPvt:Line(nBase, nColTotIni, nBase, nCol + fSomaArr(aLarg))

    // Linhas verticais e textos
    For nI := 1 To Len(aLarg)
        nLinFim := If(nColAtu < nColTotIni, nLinTot, nBase)
        oPrintPvt:Line(nLin, nColAtu, nLinFim, nColAtu)

        oPrintPvt:Say(nLin + 7, nColAtu + 2, aCab[nI], oFontTabB)
        oPrintPvt:Say(nLin + nAltCab + 6, nColAtu + 2, aLinha[nI], oFontTab)

        If nColAtu >= nColTotIni
            oPrintPvt:Say(nLinTot + 6, nColAtu + 2, aTotal[nI], oFontTabB)
        EndIf

        nColAtu += aLarg[nI]
    Next nI

    oPrintPvt:Line(nLin, nColAtu, nBase, nColAtu)

Return nBase

// ---------------------------------------------------------------------------
// Busca valores de preco na AB5 e calcula ISS com base no B1_ALIQISS da SB1.
// ---------------------------------------------------------------------------
Static Function fBusPrc()
    Local aArea     := GetArea()
    Local aPreco    := { 0, 0, 0, 0, 0, 0 }
    Local cNumOrc   := ""
    Local cQry      := ""
    Local cAlias    := GetNextAlias()
    Local cTabAB5   := RetSqlName("AB5")
    Local cCampoDesc := ""
    Local oQry      := Nil
    Local nQry      := 0
    Local nVUnit    := 0
    Local nDesc     := 0
    Local nTotal    := 0
    Local nAliqISS  := 0
    Local nValorISS := 0
    Local nTotalISS := 0
    Local nTotItem  := 0
    Local nISSItem  := 0
    Local lPrimeiro := .T.

    If Select("AB3") > 0
        DbSelectArea("AB3")

        If !EoF() .And. FieldPos("AB3_NUMORC") > 0
            cNumOrc := AllTrim(AB3->AB3_NUMORC)
        EndIf
    EndIf

    If !Empty(cNumOrc)
        If fExisCpo(cTabAB5, "AB5_DESPR")
            cCampoDesc := " AB5.AB5_DESPR DESPR, "
        ElseIf fExisCpo(cTabAB5, "AB5_DESPF")
            cCampoDesc := " AB5.AB5_DESPF DESPR, "
        Else
            cCampoDesc := " 0 DESPR, "
        EndIf

        cQry := "SELECT "
        cQry += " AB5.AB5_VUNIT VUNIT, "
        cQry += cCampoDesc
        cQry += " AB5.AB5_TOTAL TOTAL, "
        cQry += " AB5.AB5_CODPRO CODPRO, "
        cQry += " SB1.B1_ALIQISS ISS "
        cQry += "FROM ? AB5 "
        cQry += "LEFT JOIN ? SB1 ON ( "
        cQry += " SB1.B1_FILIAL = ? "
        cQry += " AND SB1.B1_COD = AB5.AB5_CODPRO "
        cQry += " AND SB1.D_E_L_E_T_ = ' ' "
        cQry += ") "
        cQry += "WHERE AB5.D_E_L_E_T_ = ' ' "
        cQry += " AND AB5.AB5_FILIAL = ? "
        cQry += " AND AB5.AB5_NUMORC = ? "

        oQry := FWPreparedStatement():New(cQry)
        oQry:SetUnsafe(++nQry, cTabAB5)
        oQry:SetUnsafe(++nQry, RetSqlName("SB1"))
        oQry:SetString(++nQry, xFilial("SB1"))
        oQry:SetString(++nQry, xFilial("AB5"))
        oQry:SetString(++nQry, cNumOrc)
        cQry := oQry:GetFixQuery()

        DbUseArea(.T., "TOPCONN", TcGenQry(,, cQry), cAlias, .F., .T.)

        While !(cAlias)->(EoF())
            If lPrimeiro
                nVUnit   := (cAlias)->VUNIT
                nDesc    := Val(StrTran(AllTrim(cValToChar((cAlias)->DESPR)), ",", "."))
                nAliqISS := Val(StrTran(AllTrim(cValToChar((cAlias)->ISS)), ",", "."))
                lPrimeiro := .F.
            EndIf

            nTotItem := (cAlias)->TOTAL
            nISSItem := Val(StrTran(AllTrim(cValToChar((cAlias)->ISS)), ",", "."))

            nTotal    += nTotItem
            nValorISS += (nTotItem * nISSItem) / 100

            (cAlias)->(DbSkip())
        EndDo

        (cAlias)->(DbCloseArea())
    EndIf

    nTotalISS := nTotal + nValorISS
    aPreco := { nVUnit, nDesc, nTotal, nAliqISS, nValorISS, nTotalISS }

    RestArea(aArea)

Return aPreco

// ---------------------------------------------------------------------------
// Verifica se um campo existe fisicamente na tabela SQL antes de montar a query.
// Evita erro "Invalid column name" quando o campo existe no dicionario,
// mas ainda não foi criado/sincronizado na tabela do banco.
// ---------------------------------------------------------------------------
Static Function fExisCpo(cTabela, cCampo)
    Local cQry    := ""
    Local cAlias  := GetNextAlias()
    Local oQry    := Nil
    Local nQry    := 0
    Local lExiste := .F.

    cQry := "SELECT COUNT(*) QTDE "
    cQry += "FROM INFORMATION_SCHEMA.COLUMNS "
    cQry += "WHERE TABLE_NAME = ? "
    cQry += "AND COLUMN_NAME = ? "

    oQry := FWPreparedStatement():New(cQry)
    oQry:SetString(++nQry, AllTrim(cTabela))
    oQry:SetString(++nQry, AllTrim(cCampo))
    cQry := oQry:GetFixQuery()

    DbUseArea(.T., "TOPCONN", TcGenQry(,, cQry), cAlias, .F., .T.)

    If !(cAlias)->(EoF())
        lExiste := (cAlias)->QTDE > 0
    EndIf

    (cAlias)->(DbCloseArea())

Return lExiste

// ---------------------------------------------------------------------------
// Soma os valores numericos de um array.
// ---------------------------------------------------------------------------
Static Function fSomaArr(aValores)
    Local nSoma := 0
    Local nI    := 0

    For nI := 1 To Len(aValores)
        nSoma += aValores[nI]
    Next nI

Return nSoma

// ---------------------------------------------------------------------------
// Formata valor monetario para exibicao na grid.
// ---------------------------------------------------------------------------
Static Function fValor(nValor)
    Local cValor := AllTrim(Transform(nValor, "@E 999,999,999.99"))

Return cValor

// ---------------------------------------------------------------------------
// Formata percentual para exibicao na grid.
// ---------------------------------------------------------------------------
Static Function fPercent(nValor)
    Local cValor := AllTrim(Transform(nValor, "@E 999.99"))

Return cValor

// ---------------------------------------------------------------------------
// Consideracoes gerais fixas da proposta comercial.
// ---------------------------------------------------------------------------
Static Function fConsGer(nLin)
    Local nColTit   := nColCorpoIni
    Local nColTexto := nColCorpoIni + 135

    nLin := fPgLin(nLin, 35)

    oPrintPvt:Say( ;
        nLin, ;
        nColTit, ;
        "CONSIDERAÇÕES GERAIS", ;
        oFontRot ;
    )

    nLin := fPgLin(nLin, 30)
    nLin := fQbrTxt( ;
        "Mencionar número da cotação na ordem de compras.", ;
        nLin, ;
        nColTexto, ;
        78, ;
        12, ;
        oFontCorpo ;
    )

    nLin := fPgLin(nLin, 55)
    nLin := fQbrTxt( ;
        "Havendo componentes importados, as partes concordam em rever o preco na " + ;
            "hipotese de variacao cambial (Euro x Real); (USD x Real) superior a 5% " + ;
            "(cinco por cento), diante da desvalorizacao da moeda.", ;
        nLin, ;
        nColTexto, ;
        78, ;
        12, ;
        oFontCorpo ;
    )

    nLin := fPgLin(nLin, 75)
    nLin := fQbrTxt( ;
        "Quaisquer outros serviços que não estão neste escopo, tais como técnico/" + ;
            "engenheiro de segurança no trabalho, operador de empilhadeira, " + ;
            "profissionais de limpeza etc., que não fazem parte da atividade Cavanna, " + ;
            "não estão incluídos no fornecimento e, caso necessário, será cobrado à parte.", ;
        nLin, ;
        nColTexto, ;
        78, ;
        12, ;
        oFontCorpo ;
    )

    nLin := fPgLin(nLin, 75)
    nLin := fQbrTxt( ;
        "Quaisquer outros itens que não estão neste escopo, como por exemplo itens " + ;
            "constatados em desgaste durante a desmontagem ou montagem do equipamento, " + ;
            "serão identificados e será enviado orçamento para aprovação e aquisição " + ;
            "pelo cliente.", ;
        nLin, ;
        nColTexto, ;
        78, ;
        12, ;
        oFontCorpo ;
    )

    nLin := fPgLin(nLin, 45)
    nLin := fQbrTxt( ;
        "Os custos de energia eletrica, pneumatica, produtos e material de embalagem " + ;
            "e horas dos operadores sao por conta do cliente.", ;
        nLin, ;
        nColTexto, ;
        78, ;
        12, ;
        oFontCorpo ;
    )

    nLin += 15
    nLin := fPgLin(nLin, 35)
    oPrintPvt:Say( ;
        nLin, ;
        nColTexto, ;
        "Não estão incluídos no orçamento:", ;
        oFontCorpo ;
    )

    nLin += 20
    nLin := fNaoIncl(nLin, nColTexto)

    nLin += 10
    nLin := fPgLin(nLin, 55)
    nLin := fQbrTxt( ;
        "Quaisquer outros custos não relacionados com o fornecimento desta proposta " + ;
            "e/ou que não sejam de responsabilidade Cavanna serão repassados ao cliente " + ;
            "conforme tabela de tarifas.", ;
        nLin, ;
        nColTexto, ;
        78, ;
        12, ;
        oFontCorpo ;
    )

    nLin := fPgLin(nLin, 55)
    fQbrTxt( ;
        "O fim do comissionamento da-se quando a linha esta produzindo pacotes/caixas " + ;
            "em condições de serem postos à venda, independentemente de serem ou não " + ;
            "colocados a venda.", ;
        nLin, ;
        nColTexto, ;
        78, ;
        12, ;
        oFontCorpo ;
    )

Return

// ---------------------------------------------------------------------------
// Abre nova página quando não houver altura útil suficiente.
// ---------------------------------------------------------------------------
Static Function fPgLin(nLin, nAltura)
    Local nLimiteCorpo := nLinRod - 35

    If nLin + nAltura > nLimiteCorpo
        fNovaPag()
        nLin := nLinCab + 25
    EndIf

Return nLin

// ---------------------------------------------------------------------------
// Itens que não fazem parte do orçamento.
// ---------------------------------------------------------------------------
Static Function fNaoIncl(nLin, nColTexto)
    Local aItens := { ;
        "Conectores especiais", ;
        "Datador, check weigher e metal detector", ;
        "Plataformas e passarelas para acesso operacional", ;
        "Movimentação dos materiais na planta do cliente", ;
        "Guinchos, elevadores de cargas, empilhadeiras e outros itens de movimentação", ;
        "Cabos de alimentacao eletrica, tubulacao pneumatica, ar comprimido e agua gelada", ;
        "Alojamento para materiais e ferramentas na fabrica do cliente", ;
        "Assistência remota via modem", ;
        "Source Code", ;
        "Compartimentos para produtos" ;
    }
    Local nItem    := 0
    Local nColMarc := nColTexto + 20
    Local nColItem := nColTexto + 40

    For nItem := 1 To Len(aItens)
        nLin := fPgLin(nLin, 35)

        oPrintPvt:Say(nLin + 2, nColMarc, Chr(149), oFontBol)

        nLin := fQbrTxt( ;
            aItens[nItem], ;
            nLin, ;
            nColItem, ;
            68, ;
            12, ;
            oFontCorpo ;
        )
    Next nItem

Return nLin

// ---------------------------------------------------------------------------
// Abre uma nova pagina e fecha a anterior, quando existir.
// ---------------------------------------------------------------------------
Static Function fNovaPag()

    If nPagAtu > 0
        fFechPag()
    EndIf

    nPagAtu++

    oPrintPvt:StartPage()
    fHeader()

Return

// ---------------------------------------------------------------------------
// Fecha a pagina atual.
// ---------------------------------------------------------------------------
Static Function fFechPag()

    If nPagAtu > 0
        fFooter()
        oPrintPvt:EndPage()
    EndIf

Return

// ---------------------------------------------------------------------------
// Cabeçalho padrão Cavanna.
// ---------------------------------------------------------------------------
Static Function fHeader()
    Local nL        := 20
    Local nColDir   := nColFin - 5
    Local nLinLogo  := 32
    Local cLogo     := "\SYSTEM\CAVANNA.JPG"

    Local aCamposSM0 := { ;
        "M0_NOMECOM", ;
        "M0_ENDENT", ;
        "M0_CIDENT", ;
        "M0_ESTENT", ;
        "M0_CEPENT", ;
        "M0_TEL", ;
        "M0_CGC" ;
    }

    Local aEmp := FWSM0Util():GetSM0Data(,, aCamposSM0)

    Local cNome  := "Cavanna Maquinas e Sistemas para Embalagens Ltda"
    Local cEnd   := "Rua Alberto Belesso, 640"
    Local cCidUF := "13213-170 - Jundiai - SP - Brasil"
    Local cFone  := "T: (+5511) 4431-8700"
    Local cEmail := "E-mail: vendas@cavannagroup.com"
    Local cCNPJ  := "CNPJ 06.088.544/0001-01"
    Local cData  := "Jundiaí, " + DToC(Date())

    Local cNomeSM0 := ""
    Local cEndSM0  := ""
    Local cCid     := ""
    Local cUF      := ""
    Local cCEP     := ""
    Local cCEPRaw  := ""
    Local cFoneSM0 := ""
    Local cCNPJRaw := ""

    If File(cLogo)
        oPrintPvt:SayBitmap( ;
            nLinLogo, ;
            nColIni + 15, ;
            cLogo, ;
            155, ;
            45 ;
        )
    EndIf

    If ValType(aEmp) == "A" .And. Len(aEmp) >= 7
        cNomeSM0 := AllTrim(cValToChar(aEmp[1][2]))
        cEndSM0  := AllTrim(cValToChar(aEmp[2][2]))
        cCid     := AllTrim(cValToChar(aEmp[3][2]))
        cUF      := AllTrim(cValToChar(aEmp[4][2]))
        cCEPRaw  := fSoNum(cValToChar(aEmp[5][2]))
        cFoneSM0 := AllTrim(cValToChar(aEmp[6][2]))
        cCNPJRaw := fSoNum(cValToChar(aEmp[7][2]))

        If !Empty(cNomeSM0)
            cNome := cNomeSM0
        EndIf

        If !Empty(cEndSM0)
            cEnd := cEndSM0
        EndIf

        If !Empty(cCEPRaw)
            cCEP := If( ;
                Len(cCEPRaw) == 8, ;
                Transform(cCEPRaw, "@R 99999-999"), ;
                cCEPRaw ;
            )
        EndIf

        If !Empty(cCEP) .Or. !Empty(cCid) .Or. !Empty(cUF)
            cCidUF := ""
            cCidUF += cCEP
            cCidUF += If(!Empty(cCidUF) .And. !Empty(cCid), " - ", "") + cCid
            cCidUF += If(!Empty(cCidUF) .And. !Empty(cUF), " - ", "") + cUF
            cCidUF += " - Brasil"
        EndIf

        If !Empty(cFoneSM0)
            cFone := "T: " + cFoneSM0
        EndIf

        If !Empty(cCNPJRaw)
            cCNPJ := "CNPJ " + If( ;
                Len(cCNPJRaw) == 14, ;
                Transform(cCNPJRaw, "@R 99.999.999/9999-99"), ;
                cCNPJRaw ;
            )
        EndIf
    EndIf

    fSayDir(nL, nColDir, cNome, oFontEmp, 4.0)

    nL += 13
    fSayDir(nL, nColDir, cEnd, oFontDad, 3.8)

    nL += 11
    fSayDir(nL, nColDir, cCidUF, oFontDad, 3.8)

    nL += 11
    fSayDir(nL, nColDir, cFone, oFontDad, 3.8)

    nL += 11
    fSayDir(nL, nColDir, cEmail, oFontDad, 3.8)

    nL += 11
    fSayDir(nL, nColDir, cCNPJ, oFontDad, 3.8)

    If nPagAtu == 1
        nL += 14
        fSayDir(nL, nColDir, cData, oFontPag, 3.8)
    EndIf

    oPrintPvt:Line( ;
        nLinCab - 5, ;
        nColIni, ;
        nLinCab - 5, ;
        nColFin ;
    )

Return

// ---------------------------------------------------------------------------
// Rodapé padrão Cavanna.
// ---------------------------------------------------------------------------
Static Function fFooter()
    Local cTexto1 := ;
        "As informacoes contidas neste documento sao confidenciais e de titularidade " + ;
        "exclusiva da Cavanna Ltda., devendo ser utilizadas apenas para avaliacao desta "

    Local cTexto2 := ;
        "oferta. Qualquer outro uso, incluindo reproducao, encaminhamento ou divulgacao a terceiros, e expressamente " + ;
        "proibido sem autorizacao previa."

    Local cPagina := ;
        "Pagina " + AllTrim(Str(nPagAtu)) + ;
        " de " + AllTrim(Str(nTotPag))

    Local nLinTexto1 := nLinRod + 10
    Local nLinTexto2 := nLinRod + 22
    Local nLinPagina := nLinRod + 34
    Local nColPagina := nColCorpoFim - 60

    oPrintPvt:Say(nLinTexto1, nColCorpoIni, cTexto1, oFontDad)
    oPrintPvt:Say(nLinTexto2, nColCorpoIni, cTexto2, oFontDad)
    oPrintPvt:Say(nLinPagina, nColPagina, cPagina, oFontDad)

Return

// ---------------------------------------------------------------------------
// Imprime um texto com quebra automatica e retorna a proxima linha livre.
// ---------------------------------------------------------------------------
Static Function fQbrTxt(cTexto, nLin, nCol, nMaxCar, nEspaco, oFonte)
    Local cRestante := AllTrim(cTexto)
    Local cLinha    := ""
    Local nCorte    := 0

    While !Empty(cRestante)

        If Len(cRestante) <= nMaxCar
            cLinha    := cRestante
            cRestante := ""
        Else
            nCorte := nMaxCar

            While nCorte > 1 .And. SubStr(cRestante, nCorte, 1) != " "
                nCorte--
            EndDo

            If nCorte == 1
                nCorte := nMaxCar
            EndIf

            cLinha    := AllTrim(Left(cRestante, nCorte))
            cRestante := AllTrim(SubStr(cRestante, nCorte + 1))
        EndIf

        nLin := fPgLin(nLin, nEspaco)

        oPrintPvt:Say(nLin, nCol, cLinha, oFonte)
        nLin += nEspaco

    EndDo

Return nLin

// ---------------------------------------------------------------------------
// Imprime texto alinhado pela direita dentro de uma area fixa.
// ---------------------------------------------------------------------------
Static Function fSayDir(nLin, nColDir, cTexto, oFonte, nLargMed)
    Local cLinha := AllTrim(cValToChar(cTexto))
    Local nLarg  := 210
    Local nAlt   := 12
    Local nCol   := nColDir - nLarg

    oPrintPvt:SayAlign( ;
        nLin, ;
        nCol, ;
        cLinha, ;
        oFonte, ;
        nLarg, ;
        nAlt, ;
        1 ;
    )

Return

// ---------------------------------------------------------------------------
// Retorna somente os numeros de um texto.
// ---------------------------------------------------------------------------
Static Function fSoNum(cValor)
    Local cRetorno := ""
    Local cCaract  := ""
    Local nCont    := 0

    cValor := cValToChar(cValor)

    For nCont := 1 To Len(cValor)
        cCaract := SubStr(cValor, nCont, 1)

        If cCaract $ "0123456789"
            cRetorno += cCaract
        EndIf
    Next nCont

Return cRetorno

// ---------------------------------------------------------------------------
// Formata CEP vindo da SA1.
// ---------------------------------------------------------------------------
Static Function fFmtCep(cValor)
    Local cCep := fSoNum(cValToChar(cValor))

    If Len(cCep) == 8
        cCep := Transform(cCep, "@R 99999-999")
    EndIf

Return cCep
