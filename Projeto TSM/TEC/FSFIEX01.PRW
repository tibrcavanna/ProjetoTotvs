#Include 'Totvs.ch'

/*/{Protheus.doc} FSFIEX01
    Gatilho do campo ABH_XPROJE (cadastro de projetos - Field Service).
    Busca o pedido de venda com C5_XPROJET igual ao projeto informado e
    preenche na tela o cliente, a loja e o produto (primeiro item da SC6)
    do projeto com os dados do pedido. Carrega também no grid de etapas (ABI)
    todas as etapas cadastradas na Z09.
    Quando chamada com l_Tarefas = .T. (ponto de entrada após a gravação do
    projeto), grava na ABJ as tarefas da Z10 para cada etapa (ABI) do projeto.
    @history Lucas, 30/10/2026, incluído o preenchimento do ABH_CODPRO
    @history Lucas, 02/11/2026, incluída a carga das etapas da Z09 no grid da ABI
    @history Lucas, 02/11/2026, incluída a gravação das tarefas da Z10 na ABJ
    @type  function
    @author Lucas
    @since 30/10/2026
    @version 1.0
    @param c_Proj, character, código do projeto (ABH_XPROJE no gatilho; ABH_PROJET na gravação das tarefas)
    @param l_Tarefas, logical, .T. para gravar as tarefas na ABJ em vez de executar o gatilho
    @return c_Proj, character, o próprio projeto, para manter o conteúdo do campo que disparou o gatilho
/*/
User Function FSFIEX01(c_Proj, l_Tarefas)
    Local a_Area  := GetArea()
    Local c_Alias := ""

    Default l_Tarefas := .F.

    If l_Tarefas
        GravaTarefas(c_Proj)
        RestArea(a_Area)
        Return c_Proj
    EndIf

    Default c_Proj := M->ABH_XPROJE

    c_Alias := GetNextAlias()

    If Empty(c_Proj)
        RestArea(a_Area)
        Return c_Proj
    EndIf

    BeginSQL Alias c_Alias
        SELECT SC5.C5_CLIENTE, SC5.C5_LOJACLI, SC6.C6_PRODUTO
        FROM %table:SC5% SC5
        LEFT JOIN %table:SC6% SC6
            ON SC6.C6_FILIAL = %xfilial:SC6%
            AND SC6.C6_NUM = SC5.C5_NUM
            AND SC6.%notDel%
        WHERE SC5.C5_FILIAL = %xfilial:SC5%
        AND SC5.C5_XPROJET = %exp:c_Proj%
        AND SC5.%notDel%
        ORDER BY SC5.C5_NUM, SC6.C6_ITEM
    EndSQL

    If !(c_Alias)->(EOF())
        M->ABH_CODCLI := (c_Alias)->C5_CLIENTE
        M->ABH_LOJA   := (c_Alias)->C5_LOJACLI

        If !Empty((c_Alias)->C6_PRODUTO)
            M->ABH_CODPRO := (c_Alias)->C6_PRODUTO
        EndIf

        // Dispara os gatilhos nativos dos campos preenchidos (ex: nome do cliente, descrição do produto)
        If ExistTrigger("ABH_CODCLI")
            RunTrigger(1, Nil, Nil, Nil, "ABH_CODCLI")
        EndIf

        If ExistTrigger("ABH_LOJA")
            RunTrigger(1, Nil, Nil, Nil, "ABH_LOJA")
        EndIf

        If ExistTrigger("ABH_CODPRO")
            RunTrigger(1, Nil, Nil, Nil, "ABH_CODPRO")
        EndIf

    EndIf

    (c_Alias)->(DbCloseArea())

    CargaEtapas()

    GetDRefresh()

    RestArea(a_Area)
Return c_Proj

/*/{Protheus.doc} CargaEtapas
    Carrega no grid de etapas do projeto (aCols da ABI) todas as etapas da Z09.
    ABI_ETAPA = Z09_CODETA / ABI_DESCRI = Z09_DESCRI
    Etapas que já estão no grid não são incluídas de novo.
    @type  function
    @author Lucas
    @since 02/11/2026
    @version 1.0
/*/
Static Function CargaEtapas()
    Local a_Area    := GetArea()
    Local a_AreaZ09 := Z09->(GetArea())
    Local c_FilZ09  := xFilial("Z09")
    Local n_PosItem := 0
    Local n_PosPrb  := 0
    Local n_PosEta  := 0
    Local n_PosDes  := 0
    Local n_PosDel  := 0
    Local n_Lin     := 0
    Local n_Cpo     := 0
    Local c_Etapa   := ""

    // Sem o grid da ABI em memória não há onde carregar as etapas
    If Type("aHeader") != "A" .Or. Type("aCols") != "A"
        RestArea(a_AreaZ09)
        RestArea(a_Area)
        Return
    EndIf

    n_PosItem := GdFieldPos("ABI_ITEM")
    n_PosEta  := GdFieldPos("ABI_ETAPA")
    n_PosDes  := GdFieldPos("ABI_DESCRI")
    n_PosPrb  := GdFieldPos("ABI_CODPRB")
    n_PosDel  := Len(aHeader) + 1

    If n_PosEta == 0 .Or. n_PosDes == 0
        RestArea(a_AreaZ09)
        RestArea(a_Area)
        Return
    EndIf

    Z09->(DbSetOrder(1))
    Z09->(DbSeek(c_FilZ09))
    While !Z09->(EOF()) .And. Z09->Z09_FILIAL == c_FilZ09
        If Z09->(Deleted()) .Or. Empty(Z09->Z09_CODETA)
            Z09->(DbSkip())
            Loop
        EndIf

        c_Etapa := PadR(Z09->Z09_CODETA, aHeader[n_PosEta][4])

        If AScan(aCols, {|x| x[n_PosEta] == c_Etapa .And. !x[n_PosDel]}) == 0
            // Aproveita a linha em branco que o grid cria ao abrir a tela
            If Len(aCols) == 1 .And. Empty(aCols[1][n_PosEta])
                n_Lin := 1
            Else
                AAdd(aCols, Array(n_PosDel))
                n_Lin := Len(aCols)
            EndIf

            For n_Cpo := 1 To Len(aHeader)
                If IsHeadRec(aHeader[n_Cpo][2])
                    aCols[n_Lin][n_Cpo] := 0
                ElseIf IsHeadAlias(aHeader[n_Cpo][2])
                    aCols[n_Lin][n_Cpo] := "ABI"
                Else
                    aCols[n_Lin][n_Cpo] := CriaVar(aHeader[n_Cpo][2], .T.)
                EndIf
            Next n_Cpo

            aCols[n_Lin][n_PosItem] := StrZero(n_Lin, 2)
            aCols[n_Lin][n_PosEta]  := c_Etapa
            aCols[n_Lin][n_PosDes]  := Z09->Z09_DESCRI
            If n_PosPrb > 0
                aCols[n_Lin][n_PosPrb] := "000001"
            EndIf
            aCols[n_Lin][n_PosDel]  := .F.
        EndIf

        Z09->(DbSkip())
    EndDo

    RestArea(a_AreaZ09)
    RestArea(a_Area)
Return

/*/{Protheus.doc} GravaTarefas
    Grava na ABJ as tarefas da Z10 para cada etapa (ABI) já gravada no projeto.
    ABJ_ITEM = ABI_ITEM (vínculo da tarefa com a linha da etapa)
    ABJ_TAREFA = Z10_CODATI / ABJ_DESCRI = Z10_ATIVID / ABJ_CODTEC = Z10_ATENDE
    Tarefas que já existem no item da etapa do projeto não são gravadas de novo.
    @type  function
    @author Lucas
    @since 02/11/2026
    @version 1.0
    @param c_Proj, character, código do projeto (ABH_PROJET)
/*/
Static Function GravaTarefas(c_Proj)
    Local a_Area    := GetArea()
    Local a_AreaZ10 := Z10->(GetArea())
    Local c_AliTar  := ""
    Local c_AliEta  := ""
    Local c_FilZ10  := xFilial("Z10")
    Local c_FilABJ  := xFilial("ABJ")
    Local n_TamTar  := TamSX3("ABJ_TAREFA")[1]
    Local a_Existe  := {}
    Local c_Item    := ""
    Local c_Etapa   := ""
    Local c_Tarefa  := ""
    Local l_TemEta  := .F.

    If Empty(c_Proj)
        RestArea(a_AreaZ10)
        RestArea(a_Area)
        Return
    EndIf

    DbSelectArea("ABJ")
    l_TemEta := ABJ->(FieldPos("ABJ_ETAPA")) > 0

    // Tarefas já gravadas no projeto, para não duplicar ao alterar o projeto
    c_AliTar := GetNextAlias()
    BeginSQL Alias c_AliTar
        SELECT ABJ.ABJ_ITEM, ABJ.ABJ_TAREFA
        FROM %table:ABJ% ABJ
        WHERE ABJ.ABJ_FILIAL = %xfilial:ABJ%
        AND ABJ.ABJ_PROJET = %exp:c_Proj%
        AND ABJ.%notDel%
    EndSQL

    While !(c_AliTar)->(EOF())
        AAdd(a_Existe, (c_AliTar)->ABJ_ITEM + (c_AliTar)->ABJ_TAREFA)
        (c_AliTar)->(DbSkip())
    EndDo

    (c_AliTar)->(DbCloseArea())

    c_AliEta := GetNextAlias()
    BeginSQL Alias c_AliEta
        SELECT ABI.ABI_ITEM, ABI.ABI_ETAPA
        FROM %table:ABI% ABI
        WHERE ABI.ABI_FILIAL = %xfilial:ABI%
        AND ABI.ABI_PROJET = %exp:c_Proj%
        AND ABI.%notDel%
        ORDER BY ABI.ABI_ITEM
    EndSQL

    Z10->(DbSetOrder(1))

    Begin Transaction
        While !(c_AliEta)->(EOF())
            c_Item  := (c_AliEta)->ABI_ITEM
            c_Etapa := (c_AliEta)->ABI_ETAPA

            // Enquanto não existir o vínculo Z10 x Z09, toda etapa recebe todas as tarefas da Z10.
            // Quando o campo de vínculo for criado, filtrar aqui pela etapa (c_Etapa).
            Z10->(DbSeek(c_FilZ10))
            While !Z10->(EOF()) .And. Z10->Z10_FILIAL == c_FilZ10
                If Z10->(Deleted()) .Or. Empty(Z10->Z10_CODATI)
                    Z10->(DbSkip())
                    Loop
                EndIf

                c_Tarefa := PadR(Z10->Z10_CODATI, n_TamTar)

                If AScan(a_Existe, {|x| x == c_Item + c_Tarefa}) == 0
                    RecLock("ABJ", .T.)
                    ABJ->ABJ_FILIAL := c_FilABJ
                    ABJ->ABJ_PROJET := c_Proj
                    ABJ->ABJ_ITEM   := c_Item
                    If l_TemEta
                        ABJ->ABJ_ETAPA := c_Etapa
                    EndIf
                    ABJ->ABJ_TAREFA := c_Tarefa
                    ABJ->ABJ_DESCRI := Z10->Z10_ATIVID
                    ABJ->ABJ_CODTEC := Z10->Z10_ATENDE
                    ABJ->(MsUnlock())

                    AAdd(a_Existe, c_Item + c_Tarefa)
                EndIf

                Z10->(DbSkip())
            EndDo

            (c_AliEta)->(DbSkip())
        EndDo
    End Transaction

    (c_AliEta)->(DbCloseArea())

    RestArea(a_AreaZ10)
    RestArea(a_Area)
Return
