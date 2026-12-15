#INCLUDE "TOTVS.CH"

//-------------------------------------------------------------------------------------------------------------
/*/{Protheus.doc} P712EXEC
  O ponto de entrada P712EXEC permite o usuário realizar alterações nas tabelas do MRP antes do processamento do ticket reservado.
- Em atualização de release ou outra, deve se testar essa rotina para certificar se as tratativas abaixo continuam
funcionando normalmente

  https://tdn.totvs.com/pages/releaseview.action?pageId=698303852

  @type function
  @author Silvio Nogueira Silva
  @since 06/04/2026
/*/
//-------------------------------------------------------------------------------------------------------------


User Function PEPCP07()

    T4N->(dbGotop())
    While T4N->(!Eof())

        SB1->(MsSeek(xFilial("SB1")+T4N->T4N_PROD))
        If SB1->B1_XCF == 'C' // Exclui a estrutura para produtos classificados como "Comprado" no cadastro de produtos

            RecLock("T4N",.F.)
            T4N->(DbDelete())
            T4N->(MsUnlock())

        Endif

        T4N->(dbSkip())

    Enddo
  
Return Nil  
