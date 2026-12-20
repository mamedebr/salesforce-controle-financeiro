# Arquitetura

## Modelo de dados
- **ContaFinanceira__c** — contas e cartões; `SaldoAtual__c` é fórmula
  (saldo inicial + receitas pagas − despesas pagas, via roll-up summary).
- **Categoria__c** — classificação de receitas/despesas, com limite mensal.
- **Lancamento__c** — receita ou despesa (master-detail para conta e categoria),
  com vencimento, pagamento, status e forma de pagamento.
- **Orcamento__c** — valor planejado por categoria/mês/ano.
- **MetaFinanceira__c** — objetivo de poupança com percentual concluído (fórmula).

## Regras
- Trigger `LancamentoTrigger` (handler em bulk): preenche data de pagamento,
  marca vencidos como **Atrasado** e valida valor positivo.
- Validation rules: valor positivo, categoria compatível com o tipo,
  mês do orçamento válido e objetivo da meta positivo.
- `LancamentosVencidosBatch` (Batch + Schedulable): rotina diária que marca
  pendentes vencidos como atrasados.
- `ControleFinanceiroController`: agregações SOQL em classe `with sharing` para o dashboard.

## Interface
- App Lightning **Controle Financeiro** com dashboard LWC
  (`financeiroDashboard`): KPIs do mês, despesas por categoria,
  orçamento x realizado, metas e últimos lançamentos.
- Permission set **ControleFinanceiroUsuario** libera app, objetos, campos e Apex.

## Segurança
- Sharing model ReadWrite nos objetos principais e ControlledByParent em lançamentos.
- Controller `with sharing`, respeitando as regras de compartilhamento.
