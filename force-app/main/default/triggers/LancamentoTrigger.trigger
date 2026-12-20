trigger LancamentoTrigger on Lancamento__c (before insert, before update) {
    LancamentoTriggerHandler.beforeSave(Trigger.new);
}
