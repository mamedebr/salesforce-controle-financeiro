# 💰 Salesforce — Controle Financeiro

Projeto completo de **controle financeiro pessoal** em Salesforce, construído com
Salesforce DX: objetos customizados, Apex, trigger, batch agendável, dashboard
em Lightning Web Components (LWC), app Lightning, permission set e testes.

## ✨ Funcionalidades
- **Contas financeiras** com saldo atual calculado automaticamente
  (saldo inicial + receitas pagas − despesas pagas).
- **Lançamentos** de receitas e despesas com vencimento, status
  (Pendente/Pago/Atrasado/Cancelado), forma de pagamento e recorrência.
- **Categorias** com limite mensal e validação de compatibilidade com o tipo.
- **Orçamento mensal** por categoria com comparativo planejado x realizado.
- **Metas financeiras** com percentual concluído.
- **Dashboard LWC** com KPIs do mês, despesas por categoria, orçamento,
  metas e últimos lançamentos (filtro por mês/ano).
- **Rotina diária** (Batch + Schedulable) que marca lançamentos vencidos.

## 🧱 Estrutura
```
force-app/main/default/
├── applications/      # App Lightning "Controle Financeiro"
├── classes/           # Controller, handler, batch e testes
├── flexipages/        # Página do dashboard
├── layouts/           # Page layouts
├── lwc/               # financeiroDashboard
├── objects/           # ContaFinanceira, Categoria, Lancamento, Orcamento, MetaFinanceira
├── permissionsets/    # ControleFinanceiroUsuario
├── tabs/              # Abas do app
└── triggers/          # LancamentoTrigger
scripts/apex/seed.apex # Dados de exemplo
docs/ARQUITETURA.md    # Decisões de arquitetura
```

## 🚀 Como usar
Pré-requisito: [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli) (`sf`).

```bash
# 1. Autentique na sua org (Developer Edition gratuita ou sandbox)
sf org login web --alias minha-org --set-default

# 2. Faça o deploy
sf project deploy start --source-dir force-app

# 3. Atribua a permission set ao seu usuário
sf org assign permset --name ControleFinanceiroUsuario

# 4. (Opcional) Popule dados de exemplo
sf apex run --file scripts/apex/seed.apex

# 5. Rode os testes
sf apex run test --test-level RunLocalTests --result-format human --wait 30

# 6. Abra a org e procure o app "Controle Financeiro"
sf org open
```

Para scratch org:
```bash
sf org create scratch --definition-file config/project-scratch-def.json --alias financas --set-default
sf project deploy start --source-dir force-app
sf org assign permset --name ControleFinanceiroUsuario
sf apex run --file scripts/apex/seed.apex
sf org open
```

## ⏰ Agendar a rotina de vencidos
No Developer Console (Anonymous Apex):
```apex
System.schedule('Lançamentos vencidos', '0 0 6 * * ?', new LancamentosVencidosBatch());
```

## 🛠️ Tecnologias
Salesforce DX · Apex · SOQL · LWC · SLDS · API 62.0

## 📄 Licença
MIT — veja [LICENSE](LICENSE).

Feito por **Luiz Alberto Mamede** ([@mamedebr](https://github.com/mamedebr)).
