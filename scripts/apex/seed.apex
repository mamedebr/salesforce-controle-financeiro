// Dados de exemplo (idempotente: não duplica se já existir a conta de exemplo).
if ([SELECT COUNT() FROM ContaFinanceira__c WHERE Name = 'Conta Principal'] == 0) {
    ContaFinanceira__c conta = new ContaFinanceira__c(
        Name = 'Conta Principal', Tipo__c = 'Conta Corrente',
        Instituicao__c = 'Meu Banco', SaldoInicial__c = 1000, Ativa__c = true);
    insert conta;
    Map<String, Categoria__c> cats = new Map<String, Categoria__c>();
    for (List<String> c : new List<List<String>>{
            new List<String>{'Salário','Receita'}, new List<String>{'Moradia','Despesa'},
            new List<String>{'Alimentação','Despesa'}, new List<String>{'Transporte','Despesa'},
            new List<String>{'Lazer','Despesa'}, new List<String>{'Saúde','Despesa'}}) {
        cats.put(c[0], new Categoria__c(Name = c[0], Tipo__c = c[1], Ativa__c = true));
    }
    insert cats.values();
    Date hoje = Date.today();
    insert new List<Lancamento__c>{
        new Lancamento__c(Descricao__c = 'Salário do mês', ContaFinanceira__c = conta.Id,
            Categoria__c = cats.get('Salário').Id, Tipo__c = 'Receita', Valor__c = 8000,
            DataVencimento__c = hoje, DataPagamento__c = hoje, Status__c = 'Pago',
            FormaPagamento__c = 'Transferência', Recorrente__c = true),
        new Lancamento__c(Descricao__c = 'Aluguel', ContaFinanceira__c = conta.Id,
            Categoria__c = cats.get('Moradia').Id, Tipo__c = 'Despesa', Valor__c = 2500,
            DataVencimento__c = hoje.addDays(5), Status__c = 'Pendente',
            FormaPagamento__c = 'Pix', Recorrente__c = true),
        new Lancamento__c(Descricao__c = 'Mercado', ContaFinanceira__c = conta.Id,
            Categoria__c = cats.get('Alimentação').Id, Tipo__c = 'Despesa', Valor__c = 650,
            DataVencimento__c = hoje, DataPagamento__c = hoje, Status__c = 'Pago',
            FormaPagamento__c = 'Cartão de Crédito')
    };
    insert new List<Orcamento__c>{
        new Orcamento__c(Name = 'Alimentação ' + hoje.month() + '/' + hoje.year(),
            Categoria__c = cats.get('Alimentação').Id, Mes__c = hoje.month(),
            Ano__c = hoje.year(), ValorPlanejado__c = 1500),
        new Orcamento__c(Name = 'Lazer ' + hoje.month() + '/' + hoje.year(),
            Categoria__c = cats.get('Lazer').Id, Mes__c = hoje.month(),
            Ano__c = hoje.year(), ValorPlanejado__c = 600)
    };
    insert new MetaFinanceira__c(Name = 'Reserva de emergência', ValorObjetivo__c = 30000,
        ValorAtual__c = 7500, DataAlvo__c = hoje.addMonths(12), Status__c = 'Em andamento');
    System.debug('Seed concluído.');
} else {
    System.debug('Seed já aplicado, nada a fazer.');
}
