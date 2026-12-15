#Include "TOTVS.CH"
#Include "FWMVCDEF.CH"

/*/{Protheus.doc} CAVTB03
Consulta do Log de Execucao das Regras de Tabela de Preco (ZT3).

@type    User Function
@param   cNumExe, caractere, (opcional) filtra uma execucao especifica
@author  Cavanna / Consultoria Protheus
@since   13/10/2026
@version 1.0
/*/
User Function CAVTB03(cNumExe)
    Local oBrowse := FWMBrowse():New()

    Default cNumExe := ""

    oBrowse:SetAlias("ZT3")
    oBrowse:SetDescription("Log de Atualização de Tabelas de Preço")
    oBrowse:SetMenuDef("CAVTB03")

    If !Empty(cNumExe)
        oBrowse:SetFilterDefault("ZT3_NUMEXE == '" + cNumExe + "'")
    EndIf

    oBrowse:AddLegend("ZT3_ACAO == 'A'", "BLUE",   "Preço alterado")
    oBrowse:AddLegend("ZT3_ACAO == 'I'", "GREEN",  "Item incluído")
    oBrowse:AddLegend("ZT3_ACAO == 'T'", "YELLOW", "Tabela criada")
    oBrowse:AddLegend("ZT3_ACAO == 'W'", "ORANGE", "Aviso")
    oBrowse:AddLegend("ZT3_ACAO == 'E'", "RED",    "Erro")
    oBrowse:Activate()
Return Nil

Static Function MenuDef()
    Local aRotina := {}

    ADD OPTION aRotina TITLE "Pesquisar"  ACTION "PesqBrw" OPERATION 1 ACCESS 0
    ADD OPTION aRotina TITLE "Visualizar" ACTION "AxVisual" OPERATION 2 ACCESS 0
Return aRotina
