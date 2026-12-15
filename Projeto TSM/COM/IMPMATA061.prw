#Include "Protheus.ch"
#Include "RwMake.ch"
#Include "TbiConn.ch"
#Include "FWMVCDEF.ch"

/*
============================================================================
Programa   : IMPMATA061
Objetivo   : Importacao em massa (Inclusao/Alteracao/Exclusao) do
             cadastro Produto x Fornecedor (MATA061) a partir de um
             arquivo CSV, usando o Model of Data padrao da rotina.
Ambiente   : TOTVS Backoffice - Protheus - Modulo Compras (SIGACOM)

Esta versao NAO depende do Microsoft Excel instalado no servidor
(nao usa automacao OLE). A leitura e feita nativamente em AdvPL,
funcionando tanto em App Server Windows quanto Linux.

Layout esperado do CSV (dados a partir da LINHA 2; linha 1 = titulo):
Delimitador de colunas: PONTO E VIRGULA ";"
(padrao do "Salvar Como > CSV" do Excel em configuracao Brasil, ja
que a virgula e usada como separador decimal nos numeros)

  Coluna 1 -> OPERACAO      ("I" = Inclui / "A" = Altera / "E" = Exclui)
  Coluna 2 -> PRODUTO       (A5_PRODUTO)
  Coluna 3 -> FORNECEDOR    (A5_FORNECE)
  Coluna 4 -> LOJA          (A5_LOJA)
  Coluna 5 -> NOME FORNECEDOR (A5_NOMEFOR)           -> opcional/informativo
  Coluna 6 -> COD.PRODUTO NO FORNECEDOR (A5_CODPRF)  -> opcional
  Coluna 7 -> PRECO DO PRODUTO (A5_XPRECO)           -> campo customizado, opcional
  Coluna 8 -> NOTA DE AVALIACAO DO FORNECEDOR (A5_NOTA) -> numerico, opcional

  Exemplo de linha:
  I;0002;000001;01;FORNECEDOR ALFA LTDA;ABC123;125,90;Fornecedor preferencial

  OBS: A5_PRODUTO NAO pode ser setado via SetValue em alteracao/exclusao,
       ele so serve para localizar o registro (DbSeek). Isso e uma
       trava do proprio dicionario/rotina automatica da MATA061
       (relatado inclusive nos comentarios do artigo da Central TOTVS).

  OBS2: Como o App Server normalmente roda em um servidor de rede
        (diferente da estacao do usuario), o arquivo selecionado no
        cGetFile (que abre na maquina do usuario) e transferido para
        uma pasta do SERVIDOR via CpyT2S() antes de ser lido, ja que
        o codigo AdvPL executa no processo do App Server e so enxerga
        o disco do servidor.

Uso        : U_IMPMATA061()
             -> sera solicitado o caminho do arquivo .csv
============================================================================
*/

User Function IMPMATA061()

    Local cArqCsv   := ""
    Local cArqCli   := ""
    Local cNomeArq  := ""
    Local cDirRel   := ""
    Local cConteudo := ""
    Local aLinhas   := {}
    Local aCampos   := {}
    Local nLinha    := 2   // comeca na linha 2 (pula cabecalho)
    Local nOk       := 0
    Local nErro     := 0
    Local cLog      := ""
    Local cLogFile  := "IMPMATA061_" + DtoS(Date()) + StrTran(Time(),":","") + ".log"
    Local nHdlLog   := 0
    Local nI        := 0

    // ---- Selecao do arquivo CSV (dialog roda na maquina do usuario/SmartClient) ----
    cArqCli := cGetFile("Arquivos CSV|*.csv|Todos os Arquivos|*.*", "Selecione o CSV de importacao", 0, "C:\", .F., GETF_LOCALHARD + GETF_NETWORKDRIVE, .T.)

    If Empty(cArqCli)
        MsgAlert("Nenhum arquivo selecionado.", "IMPMATA061")
        Return
    EndIf

    // Valida se o caminho tem letra de unidade (CpyT2S exige isso na origem)
    If !(":" $ cArqCli)
        MsgAlert("O caminho selecionado nao contem letra de unidade (ex: C:\)." + CRLF + ;
            "Caminho retornado: " + cArqCli + CRLF + ;
            "Selecione o arquivo em um disco local ou unidade de rede mapeada (nao via UNC \\servidor\pasta).", "IMPMATA061")
        Return
    EndIf

    // ---- Transfere o arquivo da estacao (cliente) para uma pasta no servidor ----
    // CpyT2S exige o destino RELATIVO ao RootPath do servidor (sem letra de unidade).
    // Mantemos o caminho RELATIVO em tudo (CpyT2S, File, MemoRead, FErase), pois
    // MemoRead/File le do SERVIDOR quando o path e relativo, e do CLIENTE quando
    // e absoluto (com letra de unidade) - nao ha parametro para forcar o servidor.
    cNomeArq := SubStr(cArqCli, RAt("\", cArqCli) + 1)
    cDirRel  := "\LOGS\"  // pasta relativa ao RootPath

    // Garante que a pasta existe fisicamente no servidor antes de usa-la
    // (ExistDir/MakeDir tambem seguem a mesma regra: path relativo = servidor)
    If !ExistDir(cDirRel)
        MakeDir(cDirRel)
    EndIf

    If !CpyT2S(cArqCli, cDirRel)
        MsgAlert("Falha ao transferir o arquivo para o servidor.", "IMPMATA061")
        Return
    EndIf

    cArqCsv := cDirRel + cNomeArq  // caminho RELATIVO - MemoRead vai ler do servidor

    nHdlLog := FCreate(cDirRel + cLogFile)
    If nHdlLog == -1
        MsgAlert("Nao foi possivel criar o arquivo de log.", "IMPMATA061")
        Return
    EndIf

    // ---- Leitura do CSV (nativa, sem OLE / sem depender de Excel instalado) ----
    // Path relativo -> MemoRead/File leem automaticamente do SERVIDOR.
    // ATENCAO: MemoRead tem limite de 65535 bytes (64KB). Para arquivos maiores,
    // seria necessario trocar por leitura em blocos via FOpen/FRead.
    If !File(cArqCsv)
        MsgAlert("Arquivo nao encontrado no servidor apos a transferencia." + CRLF + ;
            "Caminho esperado (relativo ao RootPath): " + cArqCsv, "IMPMATA061")
        FClose(nHdlLog)
        Return
    EndIf

    cConteudo := MemoRead(cArqCsv)

    If Empty(cConteudo)
        MsgAlert("Arquivo encontrado, porem vazio ou sem permissao de leitura." + CRLF + ;
            "Caminho: " + cArqCsv, "IMPMATA061")
        FClose(nHdlLog)
        Return
    EndIf

    // Normaliza quebras de linha (Windows/Linux) e quebra em array de linhas
    cConteudo := StrTran(cConteudo, Chr(13), "")
    aLinhas   := StrTokArr2(cConteudo, Chr(10), .T.)

    FWriteLog(nHdlLog, "Total de linhas encontradas: " + cValToChar(Len(aLinhas) - 1))

    For nLinha := 2 To Len(aLinhas)

        If Empty(AllTrim(aLinhas[nLinha]))
            Loop  // pula linha em branco (comum no final do arquivo)
        EndIf

        aCampos := StrTokArr2(aLinhas[nLinha], ";", .T.)

        // Garante 8 posicoes no array, mesmo se colunas finais vierem vazias
        For nI := Len(aCampos) + 1 To 8
            aAdd(aCampos, "")
        Next nI

        If lImpLinha(aCampos, nLinha, @cLog)
            nOk++
        Else
            nErro++
        EndIf

        FWriteLog(nHdlLog, cLog)

    Next nLinha

    FClose(nHdlLog)

    // Remove o arquivo temporario copiado para o servidor
    If File(cArqCsv)
        FErase(cArqCsv)
    EndIf

    MsgInfo("Importacao concluida!" + CRLF + ;
        "Registros processados com sucesso: " + cValToChar(nOk) + CRLF + ;
        "Registros com erro: " + cValToChar(nErro) + CRLF + ;
        "Log gerado em: " + cDirRel + cLogFile, "IMPMATA061")

Return


/*
============================================================================
Static Function lImpLinha
Processa uma linha do CSV (ja separada em array de campos): decide entre
Inclusao/Alteracao/Exclusao e executa a operacao correspondente via
Model of Data da MATA061.
Retorna .T. em caso de sucesso e .F. em caso de erro (preenchendo cLog).

aCampos[1] = OPERACAO       aCampos[5] = NOME_FORNECEDOR (nao usado)
aCampos[2] = PRODUTO        aCampos[6] = COD_PROD_FORNEC
aCampos[3] = FORNECEDOR     aCampos[7] = A5_XPRECO
aCampos[4] = LOJA           aCampos[8] = A5_NOTA
============================================================================
*/
Static Function lImpLinha(aCampos, nLinha, cLog)

    Local lRet      := .T.
    Local cOperac   := Upper(AllTrim(aCampos[1]))
    Local cProduto  := AllTrim(aCampos[2])
    Local cFornec   := AllTrim(aCampos[3])
    Local cLoja     := AllTrim(aCampos[4])
    Local cCodPrf   := AllTrim(aCampos[6])
    Local cXPreco   := AllTrim(aCampos[7])
    Local cNota     := AllTrim(aCampos[8])

    Local oModel    := Nil
    Local oGridMod  := Nil
    Local lFind     := .F.
    Local aErro     := {}
    Local nLenProd  := TamSX3("A5_PRODUTO")[1]

    cLog := "Linha " + cValToChar(nLinha) + " | Op: " + cOperac + " | Produto: " + cProduto + ;
            " | Forn: " + cFornec + "/" + cLoja + " -> "

    If Empty(cProduto) .Or. Empty(cFornec) .Or. Empty(cLoja) .Or. Empty(cOperac)
        cLog += "ERRO: campos obrigatorios nao preenchidos."
        Return .F.
    EndIf

    // Ajusta o codigo dos campos para o tamanho do dicionario
    cProduto := Padr(cProduto, nLenProd)
    cFornec  := Padr(cFornec, TamSX3("A5_FORNECE")[1])
    cLoja    := Padr(cLoja  , TamSX3("A5_LOJA")[1])

    DbSelectArea("SA5")
    SA5->(DbSetOrder(2)) // A5_FILIAL+A5_PRODUTO+A5_FORNECE+A5_LOJA
    lFind := SA5->(DbSeek(xFilial("SA5") + cProduto + cFornec + cLoja))

    Do Case

    // ------------------------------------------------------------
    Case cOperac == "I"  // INCLUSAO

        If lFind
            cLog += "ERRO: amarracao Produto x Fornecedor ja existe (use 'A' para alterar)."
            Return .F.
        EndIf

        oModel := FWLoadModel("MATA061")

        If oModel == Nil
            cLog += "ERRO: FWLoadModel('MATA061') retornou Nil - verifique se o ID do modelo esta correto."
            Return .F.
        EndIf

        oModel:SetOperation(MODEL_OPERATION_INSERT)
        oModel:Activate()

        // Cabecalho - so e setavel na INCLUSAO
        oModel:SetValue("MdFieldSA5", "A5_PRODUTO", cProduto)

        // Grid - primeira linha ja vem criada na inclusao
        oModel:SetValue("MdGridSA5", "A5_FORNECE", cFornec)
        oModel:SetValue("MdGridSA5", "A5_LOJA"   , cLoja)

        If !Empty(cCodPrf)
            oModel:SetValue("MdGridSA5", "A5_CODPRF", cCodPrf)
        EndIf

        If !Empty(cXPreco)
            oModel:SetValue("MdGridSA5", "A5_XPRECO", Val(StrTran(cXPreco, ",", ".")))
        EndIf

        If !Empty(cNota)
            oModel:SetValue("MdGridSA5", "A5_NOTA", Val(StrTran(cNota, ",", ".")))
        EndIf

        If oModel:VldData()
            oModel:CommitData()
            cLog += "OK - incluido."
        Else
            aErro := oModel:GetErrorMessage()
            cLog += "ERRO ao incluir: " + AllToChar(aErro[6])
            lRet := .F.
        EndIf

        oModel:DeActivate()
        oModel:Destroy()

    // ------------------------------------------------------------
    Case cOperac == "A"  // ALTERACAO

        If !lFind
            cLog += "ERRO: amarracao Produto x Fornecedor nao encontrada para alterar."
            Return .F.
        EndIf

        oModel   := FWLoadModel("MATA061")

        If oModel == Nil
            cLog += "ERRO: FWLoadModel('MATA061') retornou Nil - verifique se o ID do modelo esta correto."
            Return .F.
        EndIf

        oModel:SetOperation(MODEL_OPERATION_UPDATE)
        oModel:Activate()

        oGridMod := oModel:GetModel("MdGridSA5")

        If oGridMod == Nil
            cLog += "ERRO: GetModel('MdGridSA5') retornou Nil - o ID do submodelo de grid esta incorreto."
            oModel:DeActivate()
            oModel:Destroy()
            Return .F.
        EndIf

        If oGridMod:SeekLine({{"A5_FORNECE", cFornec}, {"A5_LOJA", cLoja}})

            // ATENCAO: A5_PRODUTO NAO pode ser setado aqui, apenas usado
            // para localizar o registro via DbSeek acima.
            If !Empty(cCodPrf)
                oModel:SetValue("MdGridSA5", "A5_CODPRF", cCodPrf)
            EndIf

            If !Empty(cXPreco)
                oModel:SetValue("MdGridSA5", "A5_XPRECO", Val(StrTran(cXPreco, ",", ".")))
            EndIf

            If !Empty(cNota)
                oModel:SetValue("MdGridSA5", "A5_NOTA", Val(StrTran(cNota, ",", ".")))
            EndIf

            If oModel:VldData()
                oModel:CommitData()
                cLog += "OK - alterado."
            Else
                aErro := oModel:GetErrorMessage()
                cLog += "ERRO ao alterar: " + AllToChar(aErro[6])
                lRet := .F.
            EndIf
        Else
            cLog += "ERRO: linha do fornecedor nao localizada na grid."
            lRet := .F.
        EndIf

        oModel:DeActivate()
        oModel:Destroy()

    // ------------------------------------------------------------
    Case cOperac == "E"  // EXCLUSAO DA LINHA (fornecedor) NA AMARRACAO

        If !lFind
            cLog += "ERRO: amarracao Produto x Fornecedor nao encontrada para excluir."
            Return .F.
        EndIf

        oModel   := FWLoadModel("MATA061")

        If oModel == Nil
            cLog += "ERRO: FWLoadModel('MATA061') retornou Nil - verifique se o ID do modelo esta correto."
            Return .F.
        EndIf

        oModel:SetOperation(MODEL_OPERATION_UPDATE)
        oModel:Activate()

        oGridMod := oModel:GetModel("MdGridSA5")

        If oGridMod == Nil
            cLog += "ERRO: GetModel('MdGridSA5') retornou Nil - o ID do submodelo de grid esta incorreto."
            oModel:DeActivate()
            oModel:Destroy()
            Return .F.
        EndIf

        If oGridMod:SeekLine({{"A5_FORNECE", cFornec}, {"A5_LOJA", cLoja}})
            oGridMod:DeleteLine()

            If oModel:VldData()
                oModel:CommitData()
                cLog += "OK - linha excluida."
            Else
                aErro := oModel:GetErrorMessage()
                cLog += "ERRO ao excluir: " + AllToChar(aErro[6])
                lRet := .F.
            EndIf
        Else
            cLog += "ERRO: linha do fornecedor nao localizada na grid para exclusao."
            lRet := .F.
        EndIf

        oModel:DeActivate()
        oModel:Destroy()

    // ------------------------------------------------------------
    OtherWise
        cLog += "ERRO: operacao '" + cOperac + "' invalida (use I/A/E)."
        lRet := .F.

    EndCase

Return lRet


/*
============================================================================
Static Function FWriteLog
Grava uma linha de texto no arquivo de log ja aberto (handle nHdl).
============================================================================
*/
Static Function FWriteLog(nHdl, cTexto)
    FWrite(nHdl, cTexto + CRLF)
Return Nil
