/**
 * Controller do dashboard de controle financeiro.
 * Todas as consultas usam (respeita FLS e sharing do usuário).
 */
public with sharing class ControleFinanceiroController {

    public class Dashboard {
        @AuraEnabled public Decimal saldoTotal = 0;
        @AuraEnabled public Decimal receitasMes = 0;
        @AuraEnabled public Decimal despesasMes = 0;
        @AuraEnabled public Decimal resultadoMes = 0;
        @AuraEnabled public Decimal totalPendente = 0;
        @AuraEnabled public Integer lancamentosAtrasados = 0;
        @AuraEnabled public List<CategoriaResumo> despesasPorCategoria = new List<CategoriaResumo>();
        @AuraEnabled public List<OrcamentoResumo> orcamentos = new List<OrcamentoResumo>();
        @AuraEnabled public List<LancamentoResumo> ultimosLancamentos = new List<LancamentoResumo>();
        @AuraEnabled public List<MetaResumo> metas = new List<MetaResumo>();
    }
    public class CategoriaResumo {
        @AuraEnabled public String categoria;
        @AuraEnabled public Decimal total;
        public CategoriaResumo(String c, Decimal t) { categoria = c; total = t; }
    }
    public class OrcamentoResumo {
        @AuraEnabled public String categoria;
        @AuraEnabled public Decimal planejado;
        @AuraEnabled public Decimal realizado;
        @AuraEnabled public Decimal percentual;
    }
    public class LancamentoResumo {
        @AuraEnabled public Id id;
        @AuraEnabled public String descricao;
        @AuraEnabled public String conta;
        @AuraEnabled public String categoria;
        @AuraEnabled public String tipo;
        @AuraEnabled public String status;
        @AuraEnabled public Decimal valor;
        @AuraEnabled public Date dataVencimento;
    }
    public class MetaResumo {
        @AuraEnabled public String nome;
        @AuraEnabled public Decimal valorObjetivo;
        @AuraEnabled public Decimal valorAtual;
        @AuraEnabled public Decimal percentual;
        @AuraEnabled public Date dataAlvo;
    }

    private static Decimal dec(Object v) { return v == null ? 0 : (Decimal) v; }

    @AuraEnabled(cacheable=true)
    public static Dashboard getDashboard(Integer ano, Integer mes) {
        Date hoje = Date.today();
        if (ano == null) ano = hoje.year();
        if (mes == null || mes < 1 || mes > 12) mes = hoje.month();
        Date inicio = Date.newInstance(ano, mes, 1);
        Date fim = inicio.addMonths(1);
        Dashboard d = new Dashboard();

        for (AggregateResult ar : [SELECT SUM(SaldoAtual__c) total FROM ContaFinanceira__c
                                   WHERE Ativa__c = true]) {
            d.saldoTotal = dec(ar.get('total'));
        }
        for (AggregateResult ar : [SELECT Tipo__c tipo, SUM(Valor__c) total FROM Lancamento__c
                                   WHERE Status__c = 'Pago' AND DataPagamento__c >= :inicio AND DataPagamento__c < :fim
                                   GROUP BY Tipo__c]) {
            if (ar.get('tipo') == 'Receita') d.receitasMes = dec(ar.get('total'));
            if (ar.get('tipo') == 'Despesa') d.despesasMes = dec(ar.get('total'));
        }
        d.resultadoMes = d.receitasMes - d.despesasMes;

        for (AggregateResult ar : [SELECT SUM(Valor__c) total, COUNT(Id) qtd FROM Lancamento__c
                                   WHERE Status__c IN ('Pendente','Atrasado')]) {
            d.totalPendente = dec(ar.get('total'));
        }
        d.lancamentosAtrasados = [SELECT COUNT() FROM Lancamento__c
                                  WHERE Status__c IN ('Pendente','Atrasado') AND DataVencimento__c < :hoje
                                 ];

        for (AggregateResult ar : [SELECT Categoria__r.Name cat, SUM(Valor__c) total FROM Lancamento__c
                                   WHERE Tipo__c = 'Despesa' AND Status__c = 'Pago'
                                     AND DataPagamento__c >= :inicio AND DataPagamento__c < :fim
                                   GROUP BY Categoria__r.Name ORDER BY SUM(Valor__c) DESC]) {
            d.despesasPorCategoria.add(new CategoriaResumo((String) ar.get('cat'), dec(ar.get('total'))));
        }

        Map<Id, Decimal> realizadoPorCategoria = new Map<Id, Decimal>();
        for (AggregateResult ar : [SELECT Categoria__c catId, SUM(Valor__c) total FROM Lancamento__c
                                   WHERE Tipo__c = 'Despesa' AND Status__c = 'Pago'
                                     AND DataPagamento__c >= :inicio AND DataPagamento__c < :fim
                                   GROUP BY Categoria__c]) {
            realizadoPorCategoria.put((Id) ar.get('catId'), dec(ar.get('total')));
        }
        for (Orcamento__c o : [SELECT Categoria__c, Categoria__r.Name, ValorPlanejado__c FROM Orcamento__c
                               WHERE Ano__c = :ano AND Mes__c = :mes
                               ORDER BY Categoria__r.Name]) {
            OrcamentoResumo r = new OrcamentoResumo();
            r.categoria = o.Categoria__r.Name;
            r.planejado = o.ValorPlanejado__c;
            r.realizado = realizadoPorCategoria.containsKey(o.Categoria__c)
                ? realizadoPorCategoria.get(o.Categoria__c) : 0;
            r.percentual = r.planejado == 0 ? 0 : (r.realizado / r.planejado * 100).setScale(1);
            d.orcamentos.add(r);
        }

        for (Lancamento__c l : [SELECT Id, Descricao__c, ContaFinanceira__r.Name, Categoria__r.Name,
                                       Tipo__c, Status__c, Valor__c, DataVencimento__c
                                FROM Lancamento__c
                                ORDER BY CreatedDate DESC LIMIT 10]) {
            LancamentoResumo r = new LancamentoResumo();
            r.id = l.Id; r.descricao = l.Descricao__c;
            r.conta = l.ContaFinanceira__r.Name; r.categoria = l.Categoria__r.Name;
            r.tipo = l.Tipo__c; r.status = l.Status__c; r.valor = l.Valor__c;
            r.dataVencimento = l.DataVencimento__c;
            d.ultimosLancamentos.add(r);
        }

        for (MetaFinanceira__c m : [SELECT Name, ValorObjetivo__c, ValorAtual__c, DataAlvo__c
                                    FROM MetaFinanceira__c WHERE Status__c = 'Em andamento'
                                    ORDER BY DataAlvo__c NULLS LAST LIMIT 5]) {
            MetaResumo r = new MetaResumo();
            r.nome = m.Name; r.valorObjetivo = m.ValorObjetivo__c;
            r.valorAtual = m.ValorAtual__c == null ? 0 : m.ValorAtual__c;
            r.percentual = m.ValorObjetivo__c == 0 ? 0
                : (r.valorAtual / m.ValorObjetivo__c * 100).setScale(1);
            r.dataAlvo = m.DataAlvo__c;
            d.metas.add(r);
        }
        return d;
    }
}
