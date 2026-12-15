#Include 'Protheus.ch'
/*/{Protheus.ch} MT121BRW
Ponto de Entrada para adicionar botões dentro da rotina de Pedido de Compras
/*/

User Function MA120BUT()
    Local aButtons := {} // Array que o Protheus espera como retorno
    
    // Sintaxe do AAdd para botões:
    // { "NOME_DO_ICONE", {|| Ação }, "Tooltip (texto ao passar o mouse)", "Título do Botão" }
    
    AAdd(aButtons, { 'CALENDAR' ,{|| U_REPLICADAT() }, 'Replicar Data de Necessidade para todos os itens', 'Rep. Data' })
    
Return (aButtons )
