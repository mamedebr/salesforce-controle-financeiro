/** Regras de negócio do lançamento, executadas em bulk antes de salvar. */
public with sharing class LancamentoTriggerHandler {
    public static void beforeSave(List<Lancamento__c> records) {
        Date hoje = Date.today();
        for (Lancamento__c l : records) {
            if (l.Valor__c == null || l.Valor__c <= 0) {
                l.Valor__c.addError('O valor do lançamento deve ser maior que zero.');
            }
            if (l.Status__c == 'Pago' && l.DataPagamento__c == null) {
                l.DataPagamento__c = hoje;
            }
            if (l.Status__c == 'Pendente' && l.DataVencimento__c != null
                    && l.DataVencimento__c < hoje) {
                l.Status__c = 'Atrasado';
            }
        }
    }
}
