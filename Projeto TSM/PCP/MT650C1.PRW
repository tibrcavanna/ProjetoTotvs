#include 'totvs.ch'

/*/Ponto de entrada que ao alterar a data de previsão de inicio de uma ordem de produção, ele altera o campo C1_XDTPCP
que corresponde a data de necessidade do PCP/*/

User Function MT650C1()
    local cAlias := PARAMIXB[1] as character
    local cNum := PARAMIXB[2] as character
    local cItem := PARAMIXB[3] as character
    local nRecno := PARAMIXB[4] as numeric
    
    DbSelectArea(cAlias)
    (cAlias)->(GoTo(nRecno))
    
    BEGIN TRANSACTION
        if( RecLock(cAlias, .F.) )
            (cAlias)->C1_XDTPCP := SC2->C2_DATPRI

            (cAlias)->(MsUnlock())
        endif
    END TRANSACTION
Return
