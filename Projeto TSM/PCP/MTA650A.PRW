#Include 'Protheus.ch'

/*/{Protheus.doc} MTA650A
Ponto de entrada executado após a gravação da Ordem de Produção (SC2).
Objetivo: Atualizar a data de necessidade (C1_DATPRF) das SCs vinculadas
quando a data da OP (C2_DATPRF) for alterada.
/*/

User Function MTA650A

    Local aArea := GetArea()

        If Type("ALTERA") == "L" .And. ALTERA
            
            DbSelectArea("SC1")
            SC1->(DbSetOrder(4))
            SC1->(DbGoTop())

            SC1->(Dbseek(xFilial("SC1")+SC2->C2_NUM + SC2->C2_ITEM + SC2->C2_SEQUEN))

                while !EOF() .AND. AllTrim(SC1->C1_OP) == SC2->C2_NUM + SC2->C2_ITEM + SC2->C2_SEQUEN
                    
                    If SC1->C1_QUJE == 0 .And. !SC1->(Deleted())
                        RecLock("SC1", .F.)
                            SC1->C1_XDTPCP := SC2->C2_DATPRI
                        SC1->(MsUnLock())
                    
                    EndIf

                    SC1->(dbSkip())
                EndDo
        EndIf


   RestArea(aArea)

Return Nil
