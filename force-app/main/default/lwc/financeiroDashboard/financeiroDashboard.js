import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getDashboard from '@salesforce/apex/ControleFinanceiroController.getDashboard';

const BRL = new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' });
const MESES = ['Janeiro','Fevereiro','Março','Abril','Maio','Junho','Julho',
               'Agosto','Setembro','Outubro','Novembro','Dezembro'];

export default class FinanceiroDashboard extends LightningElement {
    ano = new Date().getFullYear();
    mes = new Date().getMonth() + 1;
    dados;
    erro;
    wiredResult;

    get opcoesMes() { return MESES.map((label, i) => ({ label, value: i + 1 })); }
    get opcoesAno() {
        const atual = new Date().getFullYear();
        return [atual - 1, atual, atual + 1].map(a => ({ label: String(a), value: a }));
    }
    get saldoTotal() { return BRL.format(this.dados?.saldoTotal ?? 0); }
    get receitasMes() { return BRL.format(this.dados?.receitasMes ?? 0); }
    get despesasMes() { return BRL.format(this.dados?.despesasMes ?? 0); }
    get resultadoMes() { return BRL.format(this.dados?.resultadoMes ?? 0); }
    get totalPendente() { return BRL.format(this.dados?.totalPendente ?? 0); }
    get atrasados() { return this.dados?.lancamentosAtrasados ?? 0; }
    get temCategorias() { return (this.dados?.despesasPorCategoria?.length ?? 0) > 0; }
    get temOrcamentos() { return (this.dados?.orcamentos?.length ?? 0) > 0; }
    get temMetas() { return (this.dados?.metas?.length ?? 0) > 0; }

    get categorias() {
        const lista = this.dados?.despesasPorCategoria ?? [];
        const maior = Math.max(...lista.map(c => c.total), 1);
        return lista.map(c => ({
            ...c,
            totalFormatado: BRL.format(c.total),
            largura: `width:${Math.round((c.total / maior) * 100)}%`
        }));
    }
    get orcamentos() {
        return (this.dados?.orcamentos ?? []).map(o => ({
            ...o,
            planejadoFormatado: BRL.format(o.planejado),
            realizadoFormatado: BRL.format(o.realizado),
            percentualBarra: Math.min(o.percentual, 100)
        }));
    }
    get metas() {
        return (this.dados?.metas ?? []).map(m => ({
            ...m,
            atualFormatado: BRL.format(m.valorAtual),
            objetivoFormatado: BRL.format(m.valorObjetivo),
            percentualBarra: Math.min(m.percentual, 100)
        }));
    }
    get lancamentos() {
        return (this.dados?.ultimosLancamentos ?? []).map(l => ({
            ...l,
            valorFormatado: (l.tipo === 'Despesa' ? '- ' : '+ ') + BRL.format(l.valor)
        }));
    }

    @wire(getDashboard, { ano: '$ano', mes: '$mes' })
    wiredDashboard(result) {
        this.wiredResult = result;
        if (result.data) { this.dados = result.data; this.erro = undefined; }
        if (result.error) {
            this.erro = 'Não foi possível carregar o dashboard.';
            this.dispatchEvent(new ShowToastEvent({
                title: 'Erro', message: this.erro, variant: 'error'
            }));
        }
    }
    handleMes(event) { this.mes = parseInt(event.detail.value, 10); }
    handleAno(event) { this.ano = parseInt(event.detail.value, 10); }
    handleRefresh() { return refreshApex(this.wiredResult); }
}
