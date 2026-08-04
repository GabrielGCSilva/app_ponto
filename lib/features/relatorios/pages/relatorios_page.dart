import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;
import '../services/relatorio_service.dart';
import '../services/excel_export_service.dart';
import '../services/excel_export_helper.dart';
import '../models/relatorio_model.dart';
import '../models/ajuste_ponto_model.dart';
import '../services/ajuste_ponto_service.dart';
import '../../funcionario/providers/funcionario_provider.dart';

// ============================================================
// 📊 PÁGINA PRINCIPAL DE RELATÓRIOS
// ============================================================
class RelatoriosPage extends StatefulWidget {
  final String? funcionarioId;
  final int? mes;
  final int? ano;

  const RelatoriosPage({super.key, this.funcionarioId, this.mes, this.ano});

  @override
  State<RelatoriosPage> createState() => _RelatoriosPageState();
}

// ============================================================
// 📊 STATE DA PÁGINA DE RELATÓRIOS
// ============================================================
class _RelatoriosPageState extends State<RelatoriosPage> {
  // 🔥 VARIÁVEIS DE ESTADO
  String? _funcionarioSelecionado;
  int _mesSelecionado = DateTime.now().month;
  int _anoSelecionado = DateTime.now().year;
  bool _carregando = false;
  RelatorioMensal? _relatorio;
  bool _mostrarRelatorio = false;

  // 🔥 SELEÇÃO MÚLTIPLA
  bool _modoSelecaoMultipla = false;
  Set<int> _diasSelecionados = {};

  // 🔥 SERVIÇOS
  final RelatorioService _service = RelatorioService();
  final AjustePontoService _ajusteService = AjustePontoService();

  // ============================================================
  // 🔥 CICLO DE VIDA
  // ============================================================
  @override
  void initState() {
    super.initState();

    if (widget.funcionarioId != null && widget.funcionarioId!.isNotEmpty) {
      _funcionarioSelecionado = widget.funcionarioId;
    }
    _mesSelecionado = widget.mes ?? DateTime.now().month;
    _anoSelecionado = widget.ano ?? DateTime.now().year;

    if (_funcionarioSelecionado != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _gerarRelatorio();
      });
    }
  }

  // ============================================================
  // 🔥 BUILD PRINCIPAL
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final funcionarioProvider = context.watch<FuncionarioProvider>();

    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCabecalho(),
            const SizedBox(height: 20),
            _buildFiltros(funcionarioProvider),
            const SizedBox(height: 16),
            _buildBotoesAcao(),
            const SizedBox(height: 20),
            Expanded(
              child: _buildConteudoPrincipal(),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🔥 COMPONENTES DA UI
  // ============================================================

  // 📱 APP BAR
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('📊 Relatórios'),
      backgroundColor: Colors.blue.shade700,
      foregroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.go('/dashboard'),
        tooltip: 'Voltar ao Dashboard',
      ),
      actions: [
        if (_relatorio != null && _mostrarRelatorio) ...[
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _exportarExcel,
            tooltip: 'Exportar Excel',
          ),
          IconButton(
            icon: const Icon(Icons.ios_share),
            onPressed: _compartilharLink,
            tooltip: 'Compartilhar link da tabela',
          ),
        ],
      ],
    );
  }

  // 📝 CABEÇALHO
  Widget _buildCabecalho() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gerar Relatório Mensal',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8),
        Text(
          'Selecione o funcionário e o período para gerar o espelho de ponto.',
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  // 🎯 FILTROS (SEM CARD)
  Widget _buildFiltros(FuncionarioProvider funcionarioProvider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 800) {
          return Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildDropdownFuncionario(funcionarioProvider),
              ),
              const SizedBox(width: 12),
              Expanded(child: _buildDropdownMes()),
              const SizedBox(width: 12),
              Expanded(child: _buildDropdownAno()),
              const SizedBox(width: 12),
              _buildBotaoGerar(),
            ],
          );
        } else {
          return Column(
            children: [
              _buildDropdownFuncionario(funcionarioProvider),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildDropdownMes()),
                  const SizedBox(width: 8),
                  Expanded(child: _buildDropdownAno()),
                ],
              ),
              const SizedBox(height: 8),
              _buildBotaoGerar(),
            ],
          );
        }
      },
    );
  }

  // 👤 DROPDOWN FUNCIONÁRIO
  Widget _buildDropdownFuncionario(FuncionarioProvider funcionarioProvider) {
    return DropdownButtonFormField<String>(
      decoration: const InputDecoration(
        labelText: 'Funcionário *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      initialValue: _funcionarioSelecionado,
      items: funcionarioProvider.funcionarios.map((f) {
        return DropdownMenuItem(value: f.id, child: Text(f.nome));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _funcionarioSelecionado = value;
          _mostrarRelatorio = false;
          _relatorio = null;
          _modoSelecaoMultipla = false;
          _diasSelecionados.clear();
        });
      },
    );
  }

  // 📅 DROPDOWN MÊS
  Widget _buildDropdownMes() {
    return DropdownButtonFormField<int>(
      decoration: const InputDecoration(
        labelText: 'Mês',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.calendar_month),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      initialValue: _mesSelecionado,
      items: List.generate(12, (i) => i + 1).map((mes) {
        return DropdownMenuItem(value: mes, child: Text(_getNomeMes(mes)));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _mesSelecionado = value!;
          _mostrarRelatorio = false;
          _relatorio = null;
          _modoSelecaoMultipla = false;
          _diasSelecionados.clear();
        });
      },
    );
  }

  // 📆 DROPDOWN ANO
  Widget _buildDropdownAno() {
    return DropdownButtonFormField<int>(
      decoration: const InputDecoration(
        labelText: 'Ano',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.calendar_today),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      initialValue: _anoSelecionado,
      items: List.generate(10, (i) => DateTime.now().year - i).map((ano) {
        return DropdownMenuItem(value: ano, child: Text(ano.toString()));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _anoSelecionado = value!;
          _mostrarRelatorio = false;
          _relatorio = null;
          _modoSelecaoMultipla = false;
          _diasSelecionados.clear();
        });
      },
    );
  }

  // 🔍 BOTÃO GERAR
  Widget _buildBotaoGerar() {
    return ElevatedButton.icon(
      onPressed: _funcionarioSelecionado == null ? null : _gerarRelatorio,
      icon: _carregando
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.search),
      label: Text(_carregando ? 'Gerando...' : 'Gerar'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // 🎯 BOTÕES DE AÇÃO
  Widget _buildBotoesAcao() {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        _buildActionButton(
          icon: Icons.picture_as_pdf,
          label: 'Espelho de Ponto',
          color: Colors.blue,
          onTap: _funcionarioSelecionado == null ? null : _gerarRelatorio,
        ),
        _buildActionButton(
          icon: Icons.table_chart,
          label: 'Exportar Excel',
          color: Colors.green,
          onTap: _relatorio == null ? null : _exportarExcel,
        ),
        _buildActionButton(
          icon: Icons.ios_share,
          label: 'Compartilhar Link',
          color: Colors.purple,
          onTap: _relatorio == null ? null : _compartilharLink,
        ),
        _buildActionButton(
          icon: _modoSelecaoMultipla ? Icons.close : Icons.select_all,
          label: _modoSelecaoMultipla ? 'Sair Seleção' : 'Selecionar Múltiplos',
          color: _modoSelecaoMultipla ? Colors.red : Colors.orange,
          onTap: _alternarModoSelecao,
        ),
        if (_modoSelecaoMultipla && _diasSelecionados.isNotEmpty)
          _buildActionButton(
            icon: Icons.check_circle,
            label: 'Aplicar (${_diasSelecionados.length})',
            color: Colors.green,
            onTap: _abrirDialogEventoMultiplo,
          ),
      ],
    );
  }

  // 🔘 BOTÃO DE AÇÃO GENÉRICO
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: color),
      label: Text(label, style: TextStyle(color: color)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  // 📊 CONTEÚDO PRINCIPAL - CORRIGIDO (SEM Expanded)
  Widget _buildConteudoPrincipal() {
    if (_carregando) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Gerando relatório...'),
          ],
        ),
      );
    }

    if (_mostrarRelatorio && _relatorio != null) {
      return SingleChildScrollView(
        child: _buildRelatorio(_relatorio!),
      );
    }

    if (_funcionarioSelecionado != null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Clique em "Gerar" para visualizar o relatório',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_add, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Selecione um funcionário para começar',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🔥 MÉTODOS DE NEGÓCIO
  // ============================================================

  String _getNomeMes(int mes) {
    const meses = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];
    return meses[mes - 1];
  }

  Future<void> _gerarRelatorio() async {
    if (_funcionarioSelecionado == null) return;

    setState(() {
      _carregando = true;
      _mostrarRelatorio = false;
      _modoSelecaoMultipla = false;
      _diasSelecionados.clear();
    });

    try {
      final relatorio = await _service.gerarRelatorioMensal(
        funcionarioId: _funcionarioSelecionado!,
        mes: _mesSelecionado,
        ano: _anoSelecionado,
      );

      if (mounted) {
        setState(() {
          _relatorio = relatorio;
          _mostrarRelatorio = true;
          _carregando = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _carregando = false);
        _mostrarErro('Erro ao gerar relatório', e.toString());
      }
    }
  }

  // ============================================================
  // 🔥 SELEÇÃO MÚLTIPLA
  // ============================================================

  void _alternarModoSelecao() {
    setState(() {
      _modoSelecaoMultipla = !_modoSelecaoMultipla;
      if (!_modoSelecaoMultipla) {
        _diasSelecionados.clear();
      }
    });
  }

  void _toggleSelecaoDia(int dia) {
    setState(() {
      if (_diasSelecionados.contains(dia)) {
        _diasSelecionados.remove(dia);
      } else {
        _diasSelecionados.add(dia);
      }
    });
  }

  // ============================================================
  // 📊 EXIBIR RELATÓRIO - CORRIGIDO
  // ============================================================
  Widget _buildRelatorio(RelatorioMensal relatorio) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCabecalhoRelatorio(relatorio),
            const SizedBox(height: 16),
            _buildTabelaRelatorio(relatorio),
            const SizedBox(height: 16),
            _buildTotaisRelatorio(relatorio),
          ],
        ),
      ),
    );
  }

  Widget _buildCabecalhoRelatorio(RelatorioMensal relatorio) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  relatorio.funcionarioNome,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(relatorio.cargo),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${_getNomeMes(relatorio.mes)}/${relatorio.ano}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('Horas Mensais: ${relatorio.horasMensais}'),
            ],
          ),
        ],
      ),
    );
  }

  // 📊 TABELA DO RELATÓRIO - CORRIGIDO
  Widget _buildTabelaRelatorio(RelatorioMensal relatorio) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 10,
            horizontalMargin: 8,
            headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
            border: TableBorder.all(color: Colors.grey.shade400, width: 1),
            columns: _buildColunasTabela(),
            rows: relatorio.dias.map((dia) => _buildLinhaTabela(dia)).toList(),
          ),
        ),
      ),
    );
  }

  // 📋 COLUNAS DA TABELA
  List<DataColumn> _buildColunasTabela() {
    return const [
      DataColumn(
        label: Text(
          'DATA',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'D.SEMANA',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'EVENTO',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'ENTRADA',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'S.ALMOÇO',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'TOTAL',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'R.ALMOÇO',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'SAÍDA',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'TOTAL',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'TOTAL PREVISTO',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'TOTAL EFETIVO',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'HORAS DEVIDAS',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'HORAS EXTRAS',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'EXTRA 60%',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'EXTRA 100%',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'LOCALIZAÇÃO.E',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
      DataColumn(
        label: Text(
          'LOCALIZAÇÃO.S',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
    ];
  }

  // 🔥 LINHA DA TABELA COM CHECKBOX
  DataRow _buildLinhaTabela(RelatorioDiario dia) {
    final horasDevidasDia = dia.horasDevidas;
    final horasExtrasDia = dia.horasExtras;
    final extra60Dia = dia.extra60;
    final extra100Dia = dia.extra100;

    final total1 = _calcularDiferencaEntreHorarios(dia.entrada, dia.saidaAlmoco);
    final total2 = _calcularDiferencaEntreHorarios(dia.retornoAlmoco, dia.saida);
    final totalEfetivoDia = _somarTempos(total1, total2);

    final diaNumero = dia.data.day;
    final isSelecionado = _modoSelecaoMultipla && _diasSelecionados.contains(diaNumero);

    Color? corFundo;
    if (isSelecionado) {
      corFundo = Colors.blue.shade100;
    } else if (dia.evento == 'FALTA') {
      corFundo = Colors.red.shade50;
    } else if (dia.evento == 'FOLGA') {
      corFundo = Colors.green.shade50;
    } else if (dia.evento == 'FERIADO') {
      corFundo = Colors.yellow.shade100;
    } else {
      corFundo = Colors.grey.shade100;
    }

    return DataRow(
      color: WidgetStateProperty.all<Color?>(corFundo),
      cells: [
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Checkbox(
                value: isSelecionado,
                onChanged: _modoSelecaoMultipla
                    ? (_) => _toggleSelecaoDia(diaNumero)
                    : (_) => _abrirDialogAjuste(dia),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
              GestureDetector(
                onTap: () => _abrirDialogAjuste(dia),
                child: Text(
                  _formatarData(dia.data),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelecionado ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
        DataCell(
          Text(
            dia.diaSemana,
            style: TextStyle(
              fontSize: 11,
              fontWeight: dia.evento == 'FOLGA' || dia.evento == 'FERIADO'
                  ? FontWeight.bold
                  : FontWeight.normal,
              color: dia.evento == 'FOLGA'
                  ? Colors.green
                  : dia.evento == 'FERIADO'
                  ? Colors.orange.shade700
                  : Colors.black,
            ),
          ),
        ),
        DataCell(Text(dia.evento ?? '', style: const TextStyle(fontSize: 11))),
        DataCell(Text(dia.entrada, style: const TextStyle(fontSize: 11))),
        DataCell(Text(dia.saidaAlmoco, style: const TextStyle(fontSize: 11))),
        DataCell(
          Text(
            total1,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: total1 != '00:00' ? Colors.blue.shade700 : Colors.grey,
            ),
          ),
        ),
        DataCell(Text(dia.retornoAlmoco, style: const TextStyle(fontSize: 11))),
        DataCell(Text(dia.saida, style: const TextStyle(fontSize: 11))),
        DataCell(
          Text(
            total2,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: total2 != '00:00' ? Colors.blue.shade700 : Colors.grey,
            ),
          ),
        ),
        DataCell(Text(dia.totalPrevisto, style: const TextStyle(fontSize: 11))),
        DataCell(
          Text(
            totalEfetivoDia,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: totalEfetivoDia != '00:00' ? Colors.green.shade700 : Colors.grey,
            ),
          ),
        ),
        DataCell(
          Text(
            horasDevidasDia,
            style: TextStyle(
              fontSize: 11,
              color: horasDevidasDia != '00:00' ? Colors.red : Colors.grey,
            ),
          ),
        ),
        DataCell(
          Text(
            horasExtrasDia,
            style: TextStyle(
              fontSize: 11,
              color: horasExtrasDia != '00:00' ? Colors.green : Colors.grey,
            ),
          ),
        ),
        DataCell(
          Text(
            extra60Dia,
            style: TextStyle(
              fontSize: 11,
              color: extra60Dia != '00:00' ? Colors.orange : Colors.grey,
            ),
          ),
        ),
        DataCell(
          Text(
            extra100Dia,
            style: TextStyle(
              fontSize: 11,
              color: extra100Dia != '00:00' ? Colors.purple : Colors.grey,
            ),
          ),
        ),
        DataCell(
          Container(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(
              dia.localizacaoEntrada,
              style: const TextStyle(fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        DataCell(
          Container(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(
              dia.localizacaoSaida,
              style: const TextStyle(fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 🔥 DIALOG DE AJUSTE - INDIVIDUAL
  // ============================================================

  void _abrirDialogAjuste(RelatorioDiario dia) {
    final eventoAtual = dia.evento;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          '📅 ${_formatarData(dia.data)} - ${dia.diaSemana}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Selecione a ação para este dia:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            _buildOpcaoEvento(
              dialogContext,
              evento: 'FALTA',
              icone: Icons.block,
              cor: Colors.red,
              selecionado: eventoAtual == 'FALTA',
              dia: dia,
            ),
            _buildOpcaoEvento(
              dialogContext,
              evento: 'FOLGA',
              icone: Icons.beach_access,
              cor: Colors.green,
              selecionado: eventoAtual == 'FOLGA',
              dia: dia,
            ),
            const Divider(height: 24),
            if (eventoAtual == 'FALTA' || eventoAtual == 'FOLGA')
              _buildOpcaoRemover(dialogContext, dia: dia),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildOpcaoEvento(
    BuildContext dialogContext, {
    required String evento,
    required IconData icone,
    required Color cor,
    required bool selecionado,
    required RelatorioDiario dia,
  }) {
    return InkWell(
      onTap: () => _salvarAjuste(dialogContext, dia, evento),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selecionado ? cor.withValues(alpha: 0.15) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selecionado ? cor : Colors.grey.shade300,
            width: selecionado ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icone, color: cor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                evento,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: selecionado ? FontWeight.bold : FontWeight.normal,
                  color: selecionado ? cor : Colors.black,
                ),
              ),
            ),
            if (selecionado)
              Icon(Icons.check_circle, color: cor, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOpcaoRemover(BuildContext dialogContext, {required RelatorioDiario dia}) {
    return InkWell(
      onTap: () => _removerAjuste(dialogContext, dia),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade300),
        ),
        child: Row(
          children: [
            Icon(Icons.delete_outline, color: Colors.red.shade700),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Remover ajuste (voltar ao normal)',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🔥 DIALOG DE EVENTO MÚLTIPLO
  // ============================================================

  void _abrirDialogEventoMultiplo() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          '📅 Aplicar a ${_diasSelecionados.length} dias',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Selecione o evento para aplicar a todos os dias selecionados:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            _buildOpcaoEventoMultiplo(
              dialogContext,
              evento: 'FALTA',
              icone: Icons.block,
              cor: Colors.red,
            ),
            _buildOpcaoEventoMultiplo(
              dialogContext,
              evento: 'FOLGA',
              icone: Icons.beach_access,
              cor: Colors.green,
            ),
            const Divider(height: 24),
            _buildOpcaoRemoverMultiplo(dialogContext),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildOpcaoEventoMultiplo(
    BuildContext dialogContext, {
    required String evento,
    required IconData icone,
    required Color cor,
  }) {
    return InkWell(
      onTap: () => _aplicarEventoMultiplo(dialogContext, evento),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icone, color: cor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                evento,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildOpcaoRemoverMultiplo(BuildContext dialogContext) {
    return InkWell(
      onTap: () => _aplicarEventoMultiplo(dialogContext, null),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade300),
        ),
        child: Row(
          children: [
            Icon(Icons.delete_outline, color: Colors.red.shade700),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Remover ajustes (voltar ao normal)',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🔥 SALVAR AJUSTES
  // ============================================================

  Future<void> _salvarAjuste(
    BuildContext dialogContext,
    RelatorioDiario dia,
    String evento,
  ) async {
    Navigator.pop(dialogContext);

    final messenger = ScaffoldMessenger.of(context);

    try {
      if (_relatorio!.funcionarioId.isEmpty) {
        throw Exception('ID do funcionário está vazio!');
      }

      final ajuste = AjustePonto(
        funcionarioId: _relatorio!.funcionarioId,
        data: dia.data,
        evento: evento,
        observacao: 'Ajuste manual pelo administrador',
        criadoPor: 'Admin',
        criadoEm: DateTime.now(),
        atualizadoEm: DateTime.now(),
      );

      await _ajusteService.salvarAjuste(ajuste);

      messenger.showSnackBar(
        SnackBar(
          content: Text('✅ Dia marcado como $evento com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );

      await _gerarRelatorio();

    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('❌ Erro ao salvar ajuste: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _removerAjuste(
    BuildContext dialogContext,
    RelatorioDiario dia,
  ) async {
    Navigator.pop(dialogContext);

    final messenger = ScaffoldMessenger.of(context);

    try {
      await _ajusteService.removerAjuste(
        _relatorio!.funcionarioId,
        dia.data,
      );

      messenger.showSnackBar(
        const SnackBar(
          content: Text('✅ Ajuste removido com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );

      await _gerarRelatorio();

    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('❌ Erro ao remover ajuste: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // 🔥 APLICAR EVENTO A MÚLTIPLOS DIAS
  // ============================================================

  Future<void> _aplicarEventoMultiplo(
    BuildContext dialogContext,
    String? evento,
  ) async {
    Navigator.pop(dialogContext);

    final messenger = ScaffoldMessenger.of(context);

    try {
      final diasParaAplicar = _diasSelecionados.toList();
      int sucessos = 0;
      int erros = 0;

      for (var dia in diasParaAplicar) {
        try {
          final data = DateTime(_anoSelecionado, _mesSelecionado, dia);

          if (evento == null) {
            await _ajusteService.removerAjuste(
              _relatorio!.funcionarioId,
              data,
            );
          } else {
            final ajuste = AjustePonto(
              funcionarioId: _relatorio!.funcionarioId,
              data: data,
              evento: evento,
              observacao: 'Ajuste múltiplo pelo administrador',
              criadoPor: 'Admin',
              criadoEm: DateTime.now(),
              atualizadoEm: DateTime.now(),
            );
            await _ajusteService.salvarAjuste(ajuste);
          }
          sucessos++;
        } catch (e) {
          erros++;
          debugPrint('❌ Erro no dia $dia: $e');
        }
      }

      setState(() {
        _diasSelecionados.clear();
        _modoSelecaoMultipla = false;
      });

      await _gerarRelatorio();

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '✅ $sucessos dias atualizados${erros > 0 ? ", $erros falhas" : ""}',
          ),
          backgroundColor: erros > 0 ? Colors.orange : Colors.green,
        ),
      );

    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('❌ Erro ao aplicar evento múltiplo: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // 💰 TOTAIS DO RELATÓRIO
  // ============================================================
  Widget _buildTotaisRelatorio(RelatorioMensal relatorio) {
    final corHorasDevidas = relatorio.horasDevidas != '00:00'
        ? Colors.red
        : Colors.grey;
    final corHorasExtras = relatorio.horasExtrasTrabalhadas != '00:00'
        ? Colors.green
        : Colors.grey;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildTotalItem(
                'Total Previsto',
                relatorio.totalPrevisto,
                Colors.blue,
              ),
              _buildTotalItem(
                'Total Efetivo',
                relatorio.totalEfetivo,
                Colors.green,
              ),
              _buildTotalItem(
                'Horas Devidas',
                relatorio.horasDevidas,
                corHorasDevidas,
              ),
              _buildTotalItem(
                'Horas Extras',
                relatorio.horasExtrasTrabalhadas,
                corHorasExtras,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildTotalItem(
                'Extra 60%',
                relatorio.horasExtras60,
                Colors.orange,
              ),
              _buildTotalItem(
                'Extra 100%',
                relatorio.horasExtras100,
                Colors.purple,
              ),
              _buildTotalItem(
                'Subtotal',
                relatorio.subtotal,
                Colors.blue.shade700,
              ),
              _buildTotalItem('Total', relatorio.total, Colors.blue.shade900),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalItem(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🔥 UTILITÁRIOS
  // ============================================================

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}';
  }

  Duration _stringToDuration(String time) {
    final parts = time.split(':');
    if (parts.length == 2) {
      return Duration(
        hours: int.tryParse(parts[0]) ?? 0,
        minutes: int.tryParse(parts[1]) ?? 0,
      );
    }
    return Duration.zero;
  }

  String _durationToString(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  String _calcularDiferencaEntreHorarios(String inicio, String fim) {
    if (inicio.isEmpty || fim.isEmpty) return '00:00';
    try {
      final inicioDur = _stringToDuration(inicio);
      final fimDur = _stringToDuration(fim);
      final diff = fimDur - inicioDur;
      if (diff.isNegative) return '00:00';
      return _durationToString(diff);
    } catch (e) {
      return '00:00';
    }
  }

  String _somarTempos(String tempo1, String tempo2) {
    final dur1 = _stringToDuration(tempo1);
    final dur2 = _stringToDuration(tempo2);
    final soma = dur1 + dur2;
    return _durationToString(soma);
  }

  // ============================================================
  // 🔥 EXPORTAR EXCEL
  // ============================================================
  void _exportarExcel() async {
    if (_relatorio == null) return;

    try {
      final bytes = ExcelExportService.gerarExcelRelatorio(_relatorio!);
      if (bytes == null) {
        throw Exception('Erro ao gerar Excel');
      }

      final nomeArquivo =
          'espelho_ponto_${_relatorio!.funcionarioNome}_${_relatorio!.mes}_${_relatorio!.ano}.xlsx';

      if (kIsWeb) {
        final blob = html.Blob([
          bytes,
        ], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)..download = nomeArquivo;
        anchor.click();
        html.Url.revokeObjectUrl(url);
      } else {
        await ExcelExportHelper.salvarECompartilhar(bytes, nomeArquivo);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              kIsWeb
                  ? '✅ Excel exportado com sucesso!'
                  : '✅ Excel salvo e compartilhado!',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erro ao exportar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ============================================================
  // 🔥 COMPARTILHAR LINK
  // ============================================================
  void _compartilharLink() {
    if (_relatorio == null) return;

    final nome = _relatorio!.funcionarioNome;
    final mes = _getNomeMes(_relatorio!.mes);
    final ano = _relatorio!.ano;
    final funcionarioId = _relatorio!.funcionarioId;
    final mesNum = _relatorio!.mes;
    final anoNum = _relatorio!.ano;

    final linkLocal =
        '${Uri.base.origin}/#/relatorios?funcionarioId=$funcionarioId&mes=$mesNum&ano=$anoNum';
    final linkProducao =
        'https://app-ponto-ggc.web.app/relatorios?funcionarioId=$funcionarioId&mes=$mesNum&ano=$anoNum';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('🔗 Compartilhar Relatório'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Relatório de $nome - $mes/$ano',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              '📋 Selecione o tipo de link:',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildLinkOption(
              titulo: '🖥️ Desenvolvimento (Local)',
              link: linkLocal,
              cor: Colors.blue,
              detalhe: '✅ Funciona agora (porta ${Uri.base.port})',
            ),
            const SizedBox(height: 12),
            _buildLinkOption(
              titulo: '🚀 Produção (Publicado)',
              link: linkProducao,
              cor: Colors.green,
              detalhe: '✅ Funciona quando o app estiver publicado em produção',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '💡 Use o link de "Desenvolvimento" para testar agora.',
                      style: TextStyle(fontSize: 12, color: Colors.orange),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fechar'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _copiarLink(linkLocal);
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copiar Link Local'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _copiarLink(linkProducao);
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copiar Link Produção'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _abrirLink(linkLocal);
            },
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('Abrir Local'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkOption({
    required String titulo,
    required String link,
    required Color cor,
    required String detalhe,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: cor,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(link, style: TextStyle(fontSize: 11, color: cor)),
          const SizedBox(height: 4),
          Text(
            detalhe,
            style: TextStyle(fontSize: 10, color: cor.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }

  void _copiarLink(String link) async {
    try {
      await Clipboard.setData(ClipboardData(text: link));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('✅ Link copiado para a área de transferência!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _mostrarErro('Erro ao copiar', e.toString());
      }
    }
  }

  void _abrirLink(String link) async {
    try {
      final Uri url = Uri.parse(link);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Não foi possível abrir o link';
      }
    } catch (e) {
      if (mounted) {
        _mostrarErro('Erro ao abrir', e.toString());
      }
    }
  }

  void _mostrarErro(String titulo, String detalhe) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ $titulo: $detalhe'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
      ),
    );
  }
}