@isTest
private class ControleFinanceiroTest {
    @TestSetup
    static void setup() {
        ContaFinanceira__c conta = new ContaFinanceira__c(
            Name = 'Conta Principal', Tipo__c = 'Conta Corrente',
            SaldoInicial__c = 1000, Ativa__c = true);
        insert conta;
        Categoria__c salario = new Categoria__c(Name = 'Salário', Tipo__c = 'Receita', Ativa__c = true);
        Categoria__c moradia = new Categoria__c(Name = 'Moradia', Tipo__c = 'Despesa', Ativa__c = true);
        insert new List<Categoria__c>{ salario, moradia };
        Date hoje = Date.today();
        insert new List<Lancamento__c>{
            new Lancamento__c(Descricao__c = 'Salário do mês', ContaFinanceira__c = conta.Id,
                Categoria__c = salario.Id, Tipo__c = 'Receita', Valor__c = 5000,
                DataVencimento__c = hoje, DataPagamento__c = hoje, Status__c = 'Pago'),
            new Lancamento__c(Descricao__c = 'Aluguel', ContaFinanceira__c = conta.Id,
                Categoria__c = moradia.Id, Tipo__c = 'Despesa', Valor__c = 1500,
                DataVencimento__c = hoje, DataPagamento__c = hoje, Status__c = 'Pago'),
            new Lancamento__c(Descricao__c = 'Conta vencida', ContaFinanceira__c = conta.Id,
                Categoria__c = moradia.Id, Tipo__c = 'Despesa', Valor__c = 300,
                DataVencimento__c = hoje.addDays(-1), Status__c = 'Pendente')
        };
        insert new Orcamento__c(Name = 'Moradia ' + hoje.month() + '/' + hoje.year(),
            Categoria__c = moradia.Id, Mes__c = hoje.month(), Ano__c = hoje.year(),
            ValorPlanejado__c = 2000);
        insert new MetaFinanceira__c(Name = 'Reserva de emergência',
            ValorObjetivo__c = 10000, ValorAtual__c = 2500,
            DataAlvo__c = hoje.addMonths(6), Status__c = 'Em andamento');
    }

    @isTest
    static void dashboardCalculaTotais() {
        Test.startTest();
        ControleFinanceiroController.Dashboard d =
            ControleFinanceiroController.getDashboard(Date.today().year(), Date.today().month());
        Test.stopTest();
        System.assertEquals(4500, d.saldoTotal, 'Saldo = 1000 + 5000 - 1500');
        System.assertEquals(5000, d.receitasMes);
        System.assertEquals(1500, d.despesasMes);
        System.assertEquals(3500, d.resultadoMes);
        System.assertEquals(1, d.lancamentosAtrasados);
        System.assertEquals(1, d.despesasPorCategoria.size());
        System.assertEquals(1500, d.orcamentos[0].realizado);
        System.assertEquals(75.0, d.orcamentos[0].percentual);
        System.assertEquals(25.0, d.metas[0].percentual);
        System.assertEquals(3, d.ultimosLancamentos.size());
    }

    @isTest
    static void triggerMarcaAtrasadoEDataPagamento() {
        Lancamento__c vencido = [SELECT Status__c FROM Lancamento__c
                                 WHERE Descricao__c = 'Conta vencida'];
        System.assertEquals('Atrasado', vencido.Status__c);
        Lancamento__c pago = [SELECT DataPagamento__c FROM Lancamento__c
                              WHERE Descricao__c = 'Aluguel'];
        System.assertNotEquals(null, pago.DataPagamento__c);
    }

    @isTest
    static void valorInvalidoEhRejeitado() {
        ContaFinanceira__c conta = [SELECT Id FROM ContaFinanceira__c LIMIT 1];
        Categoria__c cat = [SELECT Id FROM Categoria__c WHERE Name = 'Moradia'];
        Boolean falhou = false;
        try {
            insert new Lancamento__c(Descricao__c = 'Inválido', ContaFinanceira__c = conta.Id,
                Categoria__c = cat.Id, Tipo__c = 'Despesa', Valor__c = 0,
                DataVencimento__c = Date.today(), Status__c = 'Pendente');
        } catch (DmlException e) {
            falhou = true;
        }
        System.assert(falhou, 'Valor zero deve ser rejeitado');
    }

    @isTest
    static void batchEAgendamentoExecutam() {
        Lancamento__c vencido = [SELECT Id, Status__c FROM Lancamento__c
                                 WHERE Descricao__c = 'Conta vencida'];
        vencido.Status__c = 'Pendente';
        new LancamentosVencidosBatch().execute(null, new List<Lancamento__c>{ vencido });
        System.assertEquals('Atrasado',
            [SELECT Status__c FROM Lancamento__c WHERE Id = :vencido.Id].Status__c);
        Test.startTest();
        Database.executeBatch(new LancamentosVencidosBatch(), 200);
        String jobId = System.schedule('Vencidos teste', '0 0 6 * * ?',
                                       new LancamentosVencidosBatch());
        Test.stopTest();
        System.assertNotEquals(null, jobId);
        System.abortJob(jobId);
    }
}
