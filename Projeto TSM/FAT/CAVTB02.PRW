#Include "TOTVS.CH"
#Include "TBICONN.CH"

/*/{Protheus.doc} CAVTB02
Processamento das Regras de Derivacao de Tabela de Preco.

  U_CAVTB02(cRegra)  -> tela de parametros (ParamBox) + execucao com tela de progresso
  U_CAVTBJOB(aParam) -> execucao sem interface (Job / Schedule): {empresa, filial}

Para cada regra ativa (ZT1) e cada condicao ativa (ZT2), em ordem de item:
  1. localiza as tabelas de preco (DA0) que atendem aos filtros da condicao;
  2. le os itens da tabela base (DA1) respeitando filtros de produto / grupo;
  3. calcula o novo preco = f(preco base, tipo de ajuste, fator);
  4. altera o item existente na tabela destino ou inclui o item (se permitido);
  5. grava log (ZT3) e, fora de simulacao, efetiva por tabela em transacao.

@type    User Function
@author  Cavanna / Consultoria Protheus
@since   13/10/2026
@version 1.0
/*/

// --- indices do array de resultado -----------------------------------
#Define R_TABPRC   1   // tabelas atualizadas
#Define R_TABCRI   2   // tabelas criadas
#Define R_ALT      3   // itens alterados
#Define R_INC      4   // itens incluidos
#Define R_SEM      5   // itens sem alteracao / ignorados
#Define R_ERR      6   // erros
#Define R_NUMEXE   7   // identificador da execucao (log)

// --- indices do array da regra ---------------------------------------
#Define RU_COD     1
#Define RU_BASE    2
#Define RU_INCITE  3   // .T. = inclui produtos inexistentes no destino
#Define RU_SOATIV  4   // .T. = considera apenas tabelas ativas

// --- indices do array da condicao (ZT2) ------------------------------
#Define I_ITEM     1
#Define I_TABDE    2
#Define I_TABATE   3
#Define I_NOVTAB   4
#Define I_DESNOV   5
#Define I_EST      6
#Define I_CLIENT   7
#Define I_LOJA     8
#Define I_PRODDE   9
#Define I_PRODAT   10
#Define I_GRPDE    11
#Define I_GRPATE   12
#Define I_TPAJUS   13
#Define I_FATOR    14
#Define I_CASDEC   15

Static __nLogSeq := 0
Static __cUsr    := ""

//===================================================================
// Tela de parametros + execucao interativa
//===================================================================
User Function CAVTB02(cRegIni)
    Local aParam  := {}
    Local aRet    := {}
    Local nTam    := 0
    Local lSimula := .T.
    Local aRes    := Nil
    Local cMsg    := ""
    Local nOpc    := 0

    Default cRegIni := ""

    If !CAVDicOk(.F.)
        Return Nil
    EndIf

    nTam := TamSX3("ZT1_CODREG")[1]

    aAdd(aParam, {1, "Regra de",  PadR(cRegIni, nTam), "@!", "", "ZT1", "", 60, .F.})
    aAdd(aParam, {1, "Regra até", IIf(Empty(cRegIni), Replicate("Z", nTam), PadR(cRegIni, nTam)), "@!", "", "ZT1", "", 60, .T.})
    aAdd(aParam, {2, "Modo de execução", 1, {"1=Simular (não grava)", "2=Executar (grava)"}, 80, "", .T.})

    If !ParamBox(aParam, "Atualização de Tabelas de Preço - Parâmetros", @aRet, Nil, Nil, .T., Nil, Nil, Nil, "CAVTB02", .T., .T.)
        Return Nil
    EndIf

    lSimula := (CAVNumOpc(aRet[3]) <> 2)

    If !lSimula
        If !MsgYesNo("Confirma a ATUALIZAÇÃO das tabelas de preço conforme as regras selecionadas?" + CRLF + CRLF + ;
                     "Dica: execute primeiro em modo Simular e confira o log.", "Confirmação")
            Return Nil
        EndIf
    EndIf

    FWMsgRun(Nil, {|oSay| aRes := CAVExec(aRet[1], aRet[2], lSimula, oSay, .F.)}, "Tabelas de Preço", "Aplicando regras...")

    If aRes == Nil
        Return Nil
    EndIf

    cMsg := IIf(lSimula, "SIMULAÇÃO concluída (nada foi gravado).", "Processamento concluído.") + CRLF + CRLF
    cMsg += "Tabelas atualizadas....: " + cValToChar(aRes[R_TABPRC]) + CRLF
    cMsg += "Tabelas criadas........: " + cValToChar(aRes[R_TABCRI]) + CRLF
    cMsg += "Itens alterados........: " + cValToChar(aRes[R_ALT])    + CRLF
    cMsg += "Itens incluídos........: " + cValToChar(aRes[R_INC])    + CRLF
    cMsg += "Itens sem alteração....: " + cValToChar(aRes[R_SEM])    + CRLF
    cMsg += "Ocorrências de erro....: " + cValToChar(aRes[R_ERR])    + CRLF + CRLF
    cMsg += "Execução (log): " + aRes[R_NUMEXE]

    nOpc := Aviso("Resultado do processamento", cMsg, {"Fechar", "Ver log"}, 3)
    If nOpc == 2
        U_CAVTB03(aRes[R_NUMEXE])
    EndIf
Return Nil

//===================================================================
// Job / Schedule (sem interface)
//===================================================================
User Function CAVTBJOB(aParam)
    Local cEmp := ""
    Local cFil := ""
    Local aRes := Nil
    Local nTam := 0

    Default aParam := {"01", "01"}
    cEmp := aParam[1]
    cFil := aParam[2]

    RpcSetType(3)
    RpcSetEnv(cEmp, cFil, Nil, Nil, "FAT", Nil, {"DA0", "DA1", "SA1", "SB1", "ZT1", "ZT2", "ZT3"})

    ConOut("[CAVTBJOB] Início - Emp " + cEmp + " Fil " + cFil)
    If CAVDicOk(.T.)
        nTam := TamSX3("ZT1_CODREG")[1]
        aRes := CAVExec(Space(nTam), Replicate("Z", nTam), .F., Nil, .T.)
        If aRes <> Nil
            ConOut("[CAVTBJOB] Fim - Exec " + aRes[R_NUMEXE] + " | Tab.: " + cValToChar(aRes[R_TABPRC]) + ;
                   " | Alt.: " + cValToChar(aRes[R_ALT]) + " | Inc.: " + cValToChar(aRes[R_INC]) + ;
                   " | Erros: " + cValToChar(aRes[R_ERR]))
        EndIf
    EndIf

    RpcClearEnv()
Return Nil

//===================================================================
// Motor: percorre regras ativas
//===================================================================
Static Function CAVExec(cRegDe, cRegAte, lSimula, oSay, lAuto)
    Local aRes    := {0, 0, 0, 0, 0, 0, ""}
    Local cLock   := "CAVTB02" + cEmpAnt + cFilAnt
    Local cAlias  := GetNextAlias()
    Local cQry    := ""
    Local aRegras := {}
    Local aRule   := {}
    Local nI      := 0

    If !LockByName(cLock, .T., .T.)
        If lAuto
            ConOut("[CAVTB02] Execução em andamento para esta filial. Abortado.")
        Else
            MsgStop("Existe outra execução em andamento para esta filial." + CRLF + "Tente novamente em instantes.", "Atenção")
        EndIf
        Return Nil
    EndIf

    DbSelectArea("DA0")
    DbSelectArea("DA1")
    DbSelectArea("ZT1")
    DbSelectArea("ZT2")
    DbSelectArea("ZT3")

    __nLogSeq := 0
    __cUsr    := IIf(Type("cUserName") == "C" .And. !Empty(cUserName), AllTrim(cUserName), "JOB")
    aRes[R_NUMEXE] := DtoS(Date()) + StrTran(Time(), ":", "")

    // regras ativas dentro do intervalo
    cQry := "SELECT ZT1.R_E_C_N_O_ REC FROM " + RetSqlName("ZT1") + " ZT1 "
    cQry += "WHERE ZT1.ZT1_FILIAL = " + CAVQt(xFilial("ZT1"))
    cQry += " AND ZT1.ZT1_CODREG BETWEEN " + CAVQt(cRegDe) + " AND " + CAVQt(cRegAte)
    cQry += " AND ZT1.ZT1_ATIVO <> '2' AND ZT1.D_E_L_E_T_ = ' ' "
    cQry += "ORDER BY ZT1.ZT1_CODREG"

    DbUseArea(.T., "TOPCONN", TcGenQry(Nil, Nil, ChangeQuery(cQry)), cAlias, .F., .T.)
    TcSetField(cAlias, "REC", "N", 12, 0)
    While !(cAlias)->(Eof())
        aAdd(aRegras, (cAlias)->REC)
        (cAlias)->(DbSkip())
    EndDo
    (cAlias)->(DbCloseArea())

    For nI := 1 To Len(aRegras)
        ZT1->(DbGoTo(aRegras[nI]))
        aRule := {ZT1->ZT1_CODREG, ZT1->ZT1_TABBAS, (ZT1->ZT1_INCITE == "1"), (ZT1->ZT1_SOATIV == "1")}

        If ValType(oSay) == "O"
            oSay:SetText("Regra " + AllTrim(aRule[RU_COD]) + " (" + cValToChar(nI) + "/" + cValToChar(Len(aRegras)) + ")")
        EndIf

        CAVRegra(aRes[R_NUMEXE], aRule, lSimula, aRes, oSay)

        If !lSimula
            CAVMarcaExec(aRule[RU_COD])
        EndIf
    Next nI

    UnLockByName(cLock, .T., .T.)
Return aRes

//-------------------------------------------------------------------
// Uma regra: le condicoes ativas e aplica em ordem de item.
// Itens posteriores sobrepoem os anteriores (ultima condicao vence).
//-------------------------------------------------------------------
Static Function CAVRegra(cNumExe, aRule, lSimula, aRes, oSay)
    Local aItens := {}
    Local nI     := 0

    DA0->(DbSetOrder(1))
    If !DA0->(DbSeek(xFilial("DA0") + aRule[RU_BASE]))
        CAVLog(cNumExe, aRule, "", "", "", 0, 0, 0, "E", lSimula, "Tabela base " + AllTrim(aRule[RU_BASE]) + " não encontrada.")
        aRes[R_ERR]++
        Return Nil
    EndIf

    ZT2->(DbSetOrder(1))
    If ZT2->(DbSeek(xFilial("ZT2") + aRule[RU_COD]))
        While !ZT2->(Eof()) .And. ZT2->ZT2_FILIAL == xFilial("ZT2") .And. ZT2->ZT2_CODREG == aRule[RU_COD]
            If ZT2->ZT2_ATIVO <> "2"
                aAdd(aItens, {ZT2->ZT2_ITEM,   ZT2->ZT2_TABDE,  ZT2->ZT2_TABATE, ZT2->ZT2_NOVTAB, ZT2->ZT2_DESNOV, ;
                              ZT2->ZT2_EST,    ZT2->ZT2_CLIENT, ZT2->ZT2_LOJA,   ZT2->ZT2_PRODDE, ZT2->ZT2_PRODAT, ;
                              ZT2->ZT2_GRPDE,  ZT2->ZT2_GRPATE, ZT2->ZT2_TPAJUS, ZT2->ZT2_FATOR,  ZT2->ZT2_CASDEC})
            EndIf
            ZT2->(DbSkip())
        EndDo
    EndIf

    For nI := 1 To Len(aItens)
        CAVItem(cNumExe, aRule, aItens[nI], lSimula, aRes, oSay)
    Next nI
Return Nil

//-------------------------------------------------------------------
// Uma condicao: define as tabelas-alvo e processa cada uma
//-------------------------------------------------------------------
Static Function CAVItem(cNumExe, aRule, aIt, lSimula, aRes, oSay)
    Local aAlvo := {}      // {codTab, lNova}
    Local aTabs := {}
    Local cNov  := aIt[I_NOVTAB]
    Local lOk   := .T.
    Local nI    := 0
    Local lBusca := !Empty(aIt[I_TABDE]) .Or. !Empty(aIt[I_TABATE]) .Or. !Empty(aIt[I_EST]) .Or. !Empty(aIt[I_CLIENT])

    // 1) Nova tabela (criada como copia do cabecalho da base)
    If !Empty(cNov) .And. cNov <> aRule[RU_BASE]
        If !CAVExistDA0(cNov)
            If lSimula
                CAVLog(cNumExe, aRule, aIt[I_ITEM], cNov, "", 0, 0, 0, "T", lSimula, "Tabela seria criada a partir da base " + AllTrim(aRule[RU_BASE]))
                aRes[R_TABCRI]++
            Else
                lOk := CAVCriaDA0(aRule[RU_BASE], cNov, aIt[I_DESNOV])
                If lOk
                    CAVLog(cNumExe, aRule, aIt[I_ITEM], cNov, "", 0, 0, 0, "T", lSimula, "Tabela criada a partir da base " + AllTrim(aRule[RU_BASE]))
                    aRes[R_TABCRI]++
                Else
                    CAVLog(cNumExe, aRule, aIt[I_ITEM], cNov, "", 0, 0, 0, "E", lSimula, "Falha ao criar a tabela " + AllTrim(cNov))
                    aRes[R_ERR]++
                EndIf
            EndIf
        EndIf
        If lOk
            aAdd(aAlvo, {cNov, .T.})
        EndIf
    EndIf

    // 2) Tabelas existentes que atendem aos filtros (faixa / estado / cliente)
    If lBusca
        aTabs := CAVBuscaTabs(aRule, aIt)
        For nI := 1 To Len(aTabs)
            If aScan(aAlvo, {|x| x[1] == aTabs[nI]}) == 0
                aAdd(aAlvo, {aTabs[nI], .F.})
            EndIf
        Next nI
    EndIf

    If Len(aAlvo) == 0
        CAVLog(cNumExe, aRule, aIt[I_ITEM], "", "", 0, 0, 0, "W", lSimula, "Nenhuma tabela de preço atende aos filtros da condição.")
        Return Nil
    EndIf

    // 3) Processa produto a produto em cada tabela-alvo
    For nI := 1 To Len(aAlvo)
        CAVTabela(cNumExe, aRule, aIt, aAlvo[nI][1], aAlvo[nI][2], lSimula, aRes, oSay)
    Next nI
Return Nil

//-------------------------------------------------------------------
// Busca tabelas (DA0) que atendem aos filtros da condicao
//   Estado / Cliente => tabelas vinculadas a clientes (SA1.A1_TABELA)
//-------------------------------------------------------------------
Static Function CAVBuscaTabs(aRule, aIt)
    Local aRet    := {}
    Local cAlias  := GetNextAlias()
    Local cQry    := ""
    Local cTabAte := IIf(Empty(aIt[I_TABATE]), Replicate("Z", TamSX3("DA0_CODTAB")[1]), aIt[I_TABATE])

    cQry := "SELECT DA0.DA0_CODTAB CODTAB FROM " + RetSqlName("DA0") + " DA0 "
    cQry += "WHERE DA0.DA0_FILIAL = " + CAVQt(xFilial("DA0"))
    cQry += " AND DA0.DA0_CODTAB BETWEEN " + CAVQt(aIt[I_TABDE]) + " AND " + CAVQt(cTabAte)
    cQry += " AND DA0.DA0_CODTAB <> " + CAVQt(aRule[RU_BASE])
    cQry += " AND DA0.D_E_L_E_T_ = ' '"

    If aRule[RU_SOATIV]
        cQry += " AND DA0.DA0_ATIVO <> '2'"
    EndIf

    If !Empty(aIt[I_EST]) .Or. !Empty(aIt[I_CLIENT])
        cQry += " AND EXISTS (SELECT 1 FROM " + RetSqlName("SA1") + " SA1 "
        cQry += "WHERE SA1.A1_FILIAL = " + CAVQt(xFilial("SA1"))
        cQry += " AND SA1.A1_TABELA = DA0.DA0_CODTAB AND SA1.D_E_L_E_T_ = ' '"
        If !Empty(aIt[I_EST])
            cQry += " AND SA1.A1_EST = " + CAVQt(aIt[I_EST])
        EndIf
        If !Empty(aIt[I_CLIENT])
            cQry += " AND SA1.A1_COD = " + CAVQt(aIt[I_CLIENT])
            If !Empty(aIt[I_LOJA])
                cQry += " AND SA1.A1_LOJA = " + CAVQt(aIt[I_LOJA])
            EndIf
        EndIf
        cQry += ")"
    EndIf
    cQry += " ORDER BY DA0.DA0_CODTAB"

    DbUseArea(.T., "TOPCONN", TcGenQry(Nil, Nil, ChangeQuery(cQry)), cAlias, .F., .T.)
    While !(cAlias)->(Eof())
        aAdd(aRet, (cAlias)->CODTAB)
        (cAlias)->(DbSkip())
    EndDo
    (cAlias)->(DbCloseArea())
Return aRet

//-------------------------------------------------------------------
// Uma tabela destino: le base x destino, calcula e grava
//-------------------------------------------------------------------
Static Function CAVTabela(cNumExe, aRule, aIt, cTabDes, lNova, lSimula, aRes, oSay)
    Local aRows    := {}
    Local aTab     := {0, 0, 0, 0}     // 1=alterados 2=incluidos 3=sem alteracao 4=erros nao fatais
    Local cAlias   := GetNextAlias()
    Local cQry     := ""
    Local nDec     := aIt[I_CASDEC]
    Local lIncluir := (aRule[RU_INCITE] .Or. lNova)
    Local cProdAte := IIf(Empty(aIt[I_PRODAT]), Replicate("Z", TamSX3("B1_COD")[1]),   aIt[I_PRODAT])
    Local cGrpAte  := IIf(Empty(aIt[I_GRPATE]), Replicate("Z", TamSX3("B1_GRUPO")[1]), aIt[I_GRPATE])
    Local cProxIt  := ""
    Local cErro    := ""
    Local lOk      := .T.

    // itens da tabela base (ativos) com o item correspondente no destino (se existir)
    cQry := "SELECT B.R_E_C_N_O_ RECBASE, B.DA1_CODPRO CODPRO, B.DA1_PRCVEN PRCBASE, COALESCE(D.R_E_C_N_O_, 0) RECDEST "
    cQry += "FROM " + RetSqlName("DA1") + " B "
    cQry += "INNER JOIN " + RetSqlName("SB1") + " SB1 ON SB1.B1_FILIAL = " + CAVQt(xFilial("SB1"))
    cQry += " AND SB1.B1_COD = B.DA1_CODPRO AND SB1.D_E_L_E_T_ = ' ' "
    cQry += "LEFT JOIN " + RetSqlName("DA1") + " D ON D.DA1_FILIAL = B.DA1_FILIAL"
    cQry += " AND D.DA1_CODTAB = " + CAVQt(cTabDes)
    cQry += " AND D.DA1_CODPRO = B.DA1_CODPRO AND D.DA1_INDLOT = B.DA1_INDLOT AND D.D_E_L_E_T_ = ' ' "
    cQry += "WHERE B.DA1_FILIAL = " + CAVQt(xFilial("DA1"))
    cQry += " AND B.DA1_CODTAB = " + CAVQt(aRule[RU_BASE])
    cQry += " AND B.D_E_L_E_T_ = ' ' AND B.DA1_ATIVO <> '2'"
    cQry += " AND B.DA1_CODPRO BETWEEN " + CAVQt(aIt[I_PRODDE]) + " AND " + CAVQt(cProdAte)
    cQry += " AND SB1.B1_GRUPO BETWEEN " + CAVQt(aIt[I_GRPDE])  + " AND " + CAVQt(cGrpAte)
    cQry += " ORDER BY B.DA1_CODPRO, B.R_E_C_N_O_"

    DbUseArea(.T., "TOPCONN", TcGenQry(Nil, Nil, ChangeQuery(cQry)), cAlias, .F., .T.)
    TcSetField(cAlias, "RECBASE", "N", 12, 0)
    TcSetField(cAlias, "RECDEST", "N", 12, 0)
    TcSetField(cAlias, "PRCBASE", "N", 18, 6)
    While !(cAlias)->(Eof())
        aAdd(aRows, {(cAlias)->RECBASE, (cAlias)->CODPRO, (cAlias)->PRCBASE, (cAlias)->RECDEST})
        (cAlias)->(DbSkip())
    EndDo
    (cAlias)->(DbCloseArea())

    cProxIt := CAVUltItem(cTabDes)

    If lSimula
        lOk := CAVAplica(cNumExe, aRule, aIt, cTabDes, aRows, lIncluir, lSimula, nDec, aTab, cProxIt, oSay, @cErro)
    Else
        // transacao por tabela destino: falhou, desfaz somente esta tabela
        Begin Transaction
            lOk := CAVAplica(cNumExe, aRule, aIt, cTabDes, aRows, lIncluir, lSimula, nDec, aTab, cProxIt, oSay, @cErro)
            If !lOk
                DisarmTransaction()
            EndIf
        End Transaction
    EndIf

    If lOk
        aRes[R_TABPRC]++
        aRes[R_ALT] += aTab[1]
        aRes[R_INC] += aTab[2]
        aRes[R_SEM] += aTab[3]
        aRes[R_ERR] += aTab[4]
    Else
        aRes[R_ERR]++
        CAVLog(cNumExe, aRule, aIt[I_ITEM], cTabDes, "", 0, 0, 0, "E", lSimula, "Tabela " + AllTrim(cTabDes) + " NÃO atualizada (desfeita): " + cErro)
    EndIf
Return Nil

//-------------------------------------------------------------------
// Laco produto a produto
//-------------------------------------------------------------------
Static Function CAVAplica(cNumExe, aRule, aIt, cTabDes, aRows, lIncluir, lSimula, nDec, aTab, cProxIt, oSay, cErro)
    Local lOk    := .T.
    Local bErr   := ErrorBlock({|e| Break(e)})
    Local oErr   := Nil
    Local nX     := 0
    Local nBase  := 0
    Local nNovo  := 0
    Local nAtual := 0
    Local cProd  := ""

    Begin Sequence

        For nX := 1 To Len(aRows)

            If ValType(oSay) == "O" .And. Mod(nX, 200) == 0
                oSay:SetText("Tabela " + AllTrim(cTabDes) + " - " + cValToChar(nX) + "/" + cValToChar(Len(aRows)))
            EndIf

            cProd := aRows[nX][2]
            nBase := aRows[nX][3]

            If nBase <= 0
                aTab[3]++
                Loop
            EndIf

            nNovo := CAVCalc(nBase, aIt[I_TPAJUS], aIt[I_FATOR], nDec)
            If nNovo <= 0
                aTab[4]++
                CAVLog(cNumExe, aRule, aIt[I_ITEM], cTabDes, cProd, nBase, 0, nNovo, "E", lSimula, "Preço calculado menor ou igual a zero. Item ignorado.")
                Loop
            EndIf

            If aRows[nX][4] > 0
                // item ja existe no destino -> atualiza preco
                DA1->(DbGoTo(aRows[nX][4]))
                nAtual := DA1->DA1_PRCVEN

                If Round(nAtual, nDec) == nNovo
                    aTab[3]++
                Else
                    If !lSimula
                        If RecLock("DA1", .F.)
                            DA1->DA1_PRCVEN := nNovo
                            DA1->(MsUnLock())
                        Else
                            cErro := "Registro da DA1 bloqueado por outro usuário (RECNO " + cValToChar(aRows[nX][4]) + ")."
                            lOk   := .F.
                            Exit
                        EndIf
                    EndIf
                    aTab[1]++
                    CAVLog(cNumExe, aRule, aIt[I_ITEM], cTabDes, cProd, nBase, nAtual, nNovo, "A", lSimula, "Preço atualizado")
                EndIf

            ElseIf lIncluir
                // item nao existe no destino -> inclui
                If !lSimula
                    cProxIt := Soma1(cProxIt)
                    CAVInsDA1(aRows[nX][1], cTabDes, nNovo, cProxIt)
                EndIf
                aTab[2]++
                CAVLog(cNumExe, aRule, aIt[I_ITEM], cTabDes, cProd, nBase, 0, nNovo, "I", lSimula, "Item incluído na tabela destino")

            Else
                aTab[3]++
            EndIf
        Next nX

    Recover Using oErr
        lOk   := .F.
        cErro := "Erro de execução: " + IIf(ValType(oErr) == "O", oErr:Description, "desconhecido")
    End Sequence

    ErrorBlock(bErr)
Return lOk

//-------------------------------------------------------------------
// Calculo do novo preco
//   1=Acrescimo %   2=Desconto %   3=Fator multiplicador   4=Acrescimo em valor
//-------------------------------------------------------------------
Static Function CAVCalc(nBase, cTp, nFator, nDec)
    Local nRet := nBase

    Do Case
        Case cTp == "1"
            nRet := nBase * (1 + (nFator / 100))
        Case cTp == "2"
            nRet := nBase * (1 - (nFator / 100))
        Case cTp == "3"
            nRet := nBase * nFator
        Case cTp == "4"
            nRet := nBase + nFator
    EndCase
Return Round(nRet, nDec)

//-------------------------------------------------------------------
// Inclui item na DA1 copiando o item da tabela base
//-------------------------------------------------------------------
Static Function CAVInsDA1(nRecBase, cTabDes, nPreco, cItem)
    Local aVal := {}
    Local nI   := 0
    Local cFld := ""
    Local lOk  := .F.

    DA1->(DbGoTo(nRecBase))
    For nI := 1 To DA1->(FCount())
        aAdd(aVal, DA1->(FieldGet(nI)))
    Next nI

    If RecLock("DA1", .T.)
        For nI := 1 To DA1->(FCount())
            cFld := AllTrim(DA1->(FieldName(nI)))
            If !(cFld $ "R_E_C_N_O_|D_E_L_E_T_|R_E_C_D_E_L_")
                DA1->(FieldPut(nI, aVal[nI]))
            EndIf
        Next nI
        DA1->DA1_FILIAL := xFilial("DA1")
        DA1->DA1_CODTAB := cTabDes
        DA1->DA1_ITEM   := cItem
        DA1->DA1_PRCVEN := nPreco
        DA1->(MsUnLock())
        lOk := .T.
    EndIf

    If !lOk
        UserException("Não foi possível incluir item na DA1 (tabela " + AllTrim(cTabDes) + ").")
    EndIf
Return lOk

//-------------------------------------------------------------------
// Ultimo DA1_ITEM da tabela (para sequenciar novas inclusoes)
//-------------------------------------------------------------------
Static Function CAVUltItem(cTabDes)
    Local cAlias := GetNextAlias()
    Local cQry   := ""
    Local cMax   := ""

    cQry := "SELECT MAX(DA1_ITEM) MAXIT FROM " + RetSqlName("DA1")
    cQry += " WHERE DA1_FILIAL = " + CAVQt(xFilial("DA1")) + " AND DA1_CODTAB = " + CAVQt(cTabDes)

    DbUseArea(.T., "TOPCONN", TcGenQry(Nil, Nil, ChangeQuery(cQry)), cAlias, .F., .T.)
    cMax := (cAlias)->MAXIT
    (cAlias)->(DbCloseArea())

    If Empty(cMax)
        cMax := Replicate("0", TamSX3("DA1_ITEM")[1])
    EndIf
Return PadR(cMax, TamSX3("DA1_ITEM")[1])

//-------------------------------------------------------------------
// Cabecalho da tabela (DA0)
//-------------------------------------------------------------------
Static Function CAVExistDA0(cCod)
    DA0->(DbSetOrder(1))
Return DA0->(DbSeek(xFilial("DA0") + cCod))

Static Function CAVCriaDA0(cTabBas, cNovTab, cDesc)
    Local aVal  := {}
    Local nI    := 0
    Local cFld  := ""
    Local cDeBs := ""
    Local lOk   := .F.

    DA0->(DbSetOrder(1))
    If !DA0->(DbSeek(xFilial("DA0") + cTabBas))
        Return .F.
    EndIf

    cDeBs := AllTrim(DA0->DA0_DESCRI)
    For nI := 1 To DA0->(FCount())
        aAdd(aVal, DA0->(FieldGet(nI)))
    Next nI

    If RecLock("DA0", .T.)
        For nI := 1 To DA0->(FCount())
            cFld := AllTrim(DA0->(FieldName(nI)))
            If !(cFld $ "R_E_C_N_O_|D_E_L_E_T_|R_E_C_D_E_L_")
                DA0->(FieldPut(nI, aVal[nI]))
            EndIf
        Next nI
        DA0->DA0_FILIAL := xFilial("DA0")
        DA0->DA0_CODTAB := cNovTab
        DA0->DA0_DESCRI := PadR(IIf(Empty(cDesc), "Deriv. " + cDeBs, cDesc), TamSX3("DA0_DESCRI")[1])
        DA0->DA0_ATIVO  := "1"
        DA0->(MsUnLock())
        lOk := .T.
    EndIf
Return lOk

//-------------------------------------------------------------------
// Log (ZT3)  Acao: A=Alterado I=Item incluido T=Tabela criada E=Erro W=Aviso
//-------------------------------------------------------------------
Static Function CAVLog(cNumExe, aRule, cItem, cTabDes, cProd, nBase, nAnt, nNov, cAcao, lSimula, cMsg)
    __nLogSeq++

    If RecLock("ZT3", .T.)
        ZT3->ZT3_FILIAL := xFilial("ZT3")
        ZT3->ZT3_NUMEXE := cNumExe
        ZT3->ZT3_SEQ    := StrZero(__nLogSeq, 8)
        ZT3->ZT3_DATA   := Date()
        ZT3->ZT3_HORA   := Time()
        ZT3->ZT3_USER   := PadR(__cUsr, TamSX3("ZT3_USER")[1])
        ZT3->ZT3_CODREG := aRule[RU_COD]
        ZT3->ZT3_ITEM   := cItem
        ZT3->ZT3_TABBAS := aRule[RU_BASE]
        ZT3->ZT3_TABDES := cTabDes
        ZT3->ZT3_CODPRO := cProd
        ZT3->ZT3_PRCBAS := nBase
        ZT3->ZT3_PRCANT := nAnt
        ZT3->ZT3_PRCNOV := nNov
        ZT3->ZT3_ACAO   := cAcao
        ZT3->ZT3_SIMUL  := IIf(lSimula, "1", "2")
        ZT3->ZT3_MSG    := PadR(cMsg, TamSX3("ZT3_MSG")[1])
        ZT3->(MsUnLock())
    EndIf
Return Nil

//-------------------------------------------------------------------
Static Function CAVMarcaExec(cCodReg)
    ZT1->(DbSetOrder(1))
    If ZT1->(DbSeek(xFilial("ZT1") + cCodReg))
        If RecLock("ZT1", .F.)
            ZT1->ZT1_DTEXEC := Date()
            ZT1->ZT1_HREXEC := Time()
            ZT1->ZT1_USREXE := PadR(__cUsr, TamSX3("ZT1_USREXE")[1])
            ZT1->(MsUnLock())
        EndIf
    EndIf
Return Nil

//-------------------------------------------------------------------
// Utilitarios
//-------------------------------------------------------------------
Static Function CAVQt(cVal)
Return "'" + StrTran(cVal, "'", "''") + "'"

Static Function CAVNumOpc(xVal)
    If ValType(xVal) == "C"
        Return Val(Left(xVal, 1))
    EndIf
Return xVal

Static Function CAVDicOk(lAuto)
    Local lOk := AliasInDic("ZT1") .And. AliasInDic("ZT2") .And. AliasInDic("ZT3")

    If !lOk
        If lAuto
            ConOut("[CAVTB02] Tabelas ZT1/ZT2/ZT3 não encontradas no dicionário.")
        Else
            MsgStop("Tabelas ZT1/ZT2/ZT3 não encontradas no dicionário." + CRLF + "Crie o dicionário conforme a especificação técnica.", "Dicionário")
        EndIf
    EndIf
Return lOk
