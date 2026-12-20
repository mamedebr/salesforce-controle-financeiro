/**
 * Marca lançamentos pendentes vencidos como Atrasado.
 * Agende com: System.schedule('Vencidos diário', '0 0 6 * * ?', new LancamentosVencidosBatch());
 */
public with sharing class LancamentosVencidosBatch
        implements Database.Batchable<SObject>, Schedulable {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id FROM Lancamento__c
            WHERE Status__c = 'Pendente' AND DataVencimento__c < TODAY
        ]);
    }
    public void execute(Database.BatchableContext bc, List<Lancamento__c> scope) {
        for (Lancamento__c l : scope) l.Status__c = 'Atrasado';
        update scope;
    }
    public void finish(Database.BatchableContext bc) { }
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new LancamentosVencidosBatch(), 200);
    }
}
