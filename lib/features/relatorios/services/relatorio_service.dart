// lib/features/relatorios/services/relatorio_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/relatorio_model.dart';
import 'package:app_ponto/features/relatorios/services/feriados_service.dart';
import 'package:app_ponto/features/relatorios/services/ajuste_ponto_service.dart';
import '../../ponto/models/registro_ponto_model.dart';

class RelatorioService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AjustePontoService _ajusteService = AjustePontoService();

  final Map<int, String> diasSemana = {
    1: 'Seg',
    2: 'Ter',
    3: 'Qua',
    4: 'Qui',
    5: 'Sex',
    6: 'Sáb',
    7: 'Dom',
  };

  String getHorarioPrevisto(int diaSemana) {
    if (diaSemana == 5) return '08:00';
    if (diaSemana == 6 || diaSemana == 7) return '00:00';
    return '09:00';
  }

  Future<RelatorioMensal> gerarRelatorioMensal({
    required String funcionarioId,
    required int mes,
    required int ano,
  }) async {
    final registros = await _buscarRegistros(funcionarioId, mes, ano);
    final funcionario = await _buscarFuncionario(funcionarioId);
    final dias = await _gerarDiasRelatorio(registros, mes, ano, funcionarioId);
    return _calcularTotais(dias, funcionario, mes, ano, funcionarioId);
  }

  Future<List<RegistroPonto>> _buscarRegistros(
    String funcionarioId,
    int mes,
    int ano,
  ) async {
    final inicio = DateTime(ano, mes, 1);
    final fim = DateTime(ano, mes + 1, 1);

    final snapshot = await _firestore
        .collection('registros_ponto')
        .where('funcionarioId', isEqualTo: funcionarioId)
        .where('dataHora', isGreaterThanOrEqualTo: inicio.toIso8601String())
        .where('dataHora', isLessThan: fim.toIso8601String())
        .get();

    return snapshot.docs.map((doc) {
      return RegistroPonto.fromFirestore(doc.data(), doc.id);
    }).toList();
  }

  Future<Map<String, dynamic>> _buscarFuncionario(String funcionarioId) async {
    final doc = await _firestore
        .collection('funcionarios')
        .doc(funcionarioId)
        .get();
    return doc.data() ?? {};
  }

  // 🔥 FUNÇÃO CORRIGIDA: RECEBE funcionarioId E BUSCA AJUSTES
  Future<List<RelatorioDiario>> _gerarDiasRelatorio(
    List<RegistroPonto> registros,
    int mes,
    int ano,
    String funcionarioId,
  ) async {
    final dias = <RelatorioDiario>[];
    final diasNoMes = DateTime(ano, mes + 1, 0).day;

    // 🔥 BUSCAR TODOS OS AJUSTES DO MÊS DE UMA VEZ
    final ajustesDoMes = await _ajusteService.buscarAjustesDoMes(
      funcionarioId,
      ano,
      mes,
    );

    for (int dia = 1; dia <= diasNoMes; dia++) {
      final data = DateTime(ano, mes, dia);
      final diaSemana = data.weekday;

      final registrosDia = registros
          .where(
            (r) =>
                r.dataHora.year == ano &&
                r.dataHora.month == mes &&
                r.dataHora.day == dia,
          )
          .toList();

      final entrada = registrosDia.firstWhere(
        (r) => r.tipo == TipoPonto.entrada,
        orElse: () => RegistroPonto(
          id: '',
          funcionarioId: '',
          funcionarioNome: '',
          dataHora: data,
          tipo: TipoPonto.entrada,
          latitude: 0,
          longitude: 0,
          endereco: '',
          metodoAutenticacao: '',
        ),
      );

      final saidaAlmoco = registrosDia.firstWhere(
        (r) => r.tipo == TipoPonto.saidaAlmoco,
        orElse: () => RegistroPonto(
          id: '',
          funcionarioId: '',
          funcionarioNome: '',
          dataHora: data,
          tipo: TipoPonto.saidaAlmoco,
          latitude: 0,
          longitude: 0,
          endereco: '',
          metodoAutenticacao: '',
        ),
      );

      final retornoAlmoco = registrosDia.firstWhere(
        (r) => r.tipo == TipoPonto.retornoAlmoco,
        orElse: () => RegistroPonto(
          id: '',
          funcionarioId: '',
          funcionarioNome: '',
          dataHora: data,
          tipo: TipoPonto.retornoAlmoco,
          latitude: 0,
          longitude: 0,
          endereco: '',
          metodoAutenticacao: '',
        ),
      );

      final saida = registrosDia.firstWhere(
        (r) => r.tipo == TipoPonto.saida,
        orElse: () => RegistroPonto(
          id: '',
          funcionarioId: '',
          funcionarioNome: '',
          dataHora: data,
          tipo: TipoPonto.saida,
          latitude: 0,
          longitude: 0,
          endereco: '',
          metodoAutenticacao: '',
        ),
      );

      final isFeriado = FeriadosService.isFeriado(data);
      final nomeFeriado = isFeriado ? FeriadosService.getNomeFeriado(data) : null;

      // 🔥 VERIFICAR SE TEM AJUSTE MANUAL PARA ESTE DIA
      final eventoAjustado = ajustesDoMes[dia];

      String? evento;
      final isAjusteManual = eventoAjustado != null; // 🔥 NOVO

      if (eventoAjustado != null) {
        // 🔥 PRIORIDADE: AJUSTE MANUAL DO ADMIN
        evento = eventoAjustado;
      } else if (isFeriado) {
        evento = 'FERIADO';
      } else if (entrada.id.isEmpty && diaSemana != 6 && diaSemana != 7) {
        evento = 'FALTA';
      } else if (diaSemana == 6 || diaSemana == 7) {
        evento = 'FOLGA';
      }

      // 🔥 CALCULAR TOTAL DO DIA (SÓ SE NÃO FOR AJUSTE MANUAL)
      Duration totalDuration = Duration.zero;
      String total = '00:00';

      // 🔥 SE FOR AJUSTE MANUAL, PULA TODO O CÁLCULO
      if (!isAjusteManual) {
        // 🔥 VERIFICAR SE TEM ENTRADA
        if (entrada.id.isNotEmpty) {
          // 🔥 CASO 1: TEM ENTRADA E SAÍDA
          if (saida.id.isNotEmpty) {
            final entradaHora = entrada.dataHora;
            final saidaHora = saida.dataHora;

            totalDuration = saidaHora.difference(entradaHora);

            if (saidaAlmoco.id.isNotEmpty && retornoAlmoco.id.isNotEmpty) {
              final intervalo = retornoAlmoco.dataHora.difference(
                saidaAlmoco.dataHora,
              );
              totalDuration = totalDuration - intervalo;
            }

            final horas = totalDuration.inHours;
            final minutos = totalDuration.inMinutes.remainder(60);
            total =
                '${horas.toString().padLeft(2, '0')}:${minutos.toString().padLeft(2, '0')}';
          }
          // 🔥 CASO 2: TEM ENTRADA E S.ALMOÇO (SEM R.ALMOÇO E SEM SAÍDA)
          else if (saidaAlmoco.id.isNotEmpty && retornoAlmoco.id.isEmpty) {
            final entradaHora = entrada.dataHora;
            final saidaHora = saidaAlmoco.dataHora;

            totalDuration = saidaHora.difference(entradaHora);

            final horas = totalDuration.inHours;
            final minutos = totalDuration.inMinutes.remainder(60);
            total =
                '${horas.toString().padLeft(2, '0')}:${minutos.toString().padLeft(2, '0')}';
          }
          // 🔥 CASO 3: TEM ENTRADA, S.ALMOÇO E R.ALMOÇO (SEM SAÍDA)
          else if (saidaAlmoco.id.isNotEmpty && retornoAlmoco.id.isNotEmpty && saida.id.isEmpty) {
            total = '00:00';
          }
          // 🔥 CASO 4: TEM ENTRADA E R.ALMOÇO (SEM S.ALMOÇO E SEM SAÍDA)
          else if (retornoAlmoco.id.isNotEmpty && saida.id.isEmpty) {
            final entradaHora = entrada.dataHora;
            final saidaHora = retornoAlmoco.dataHora;

            totalDuration = saidaHora.difference(entradaHora);

            final horas = totalDuration.inHours;
            final minutos = totalDuration.inMinutes.remainder(60);
            total =
                '${horas.toString().padLeft(2, '0')}:${minutos.toString().padLeft(2, '0')}';
          }
          // 🔥 CASO 5: SÓ TEM ENTRADA
          else {
            total = '00:00';
          }
        }
      }
      // 🔥 SE FOR AJUSTE MANUAL, total permanece '00:00'

      String previsto;
      if (isFeriado) {
        previsto = '00:00';
      } else {
        previsto = getHorarioPrevisto(diaSemana);
      }

      // 🔥 CALCULAR HORAS DEVIDAS, EXTRAS, EXTRA 60% E EXTRA 100% DO DIA
      final previstoDur = _stringToDuration(previsto);
      final efetivoDur = _stringToDuration(total);

      String horasDevidasDia = '00:00';
      String horasExtrasDia = '00:00';
      String extra60Dia = '00:00';
      String extra100Dia = '00:00';

      // 🔥 SÓ CALCULA SE NÃO FOR AJUSTE MANUAL
      if (!isAjusteManual) {
        // 🔥 VERIFICAR SE É FERIADO, DOMINGO OU SÁBADO
        final isFeriadoOuDomingo = isFeriado || diaSemana == 7;
        final isSabado = diaSemana == 6;

        // 🔥 Só calcula para dias com registro
        final temRegistro = entrada.id.isNotEmpty;

        if (temRegistro) {
          if (isFeriadoOuDomingo) {
            // 🔥 DOMINGO OU FERIADO: Tudo é EXTRA 100% e também vai para HORAS EXTRAS
            if (efetivoDur > Duration.zero) {
              extra100Dia = _durationToString(efetivoDur);
              // 🔥 Também adiciona nas HORAS EXTRAS
              horasExtrasDia = _durationToString(efetivoDur);
            }
          } else if (isSabado) {
            // 🔥 SÁBADO: Tudo é HORAS EXTRAS e EXTRA 60%
            if (efetivoDur > Duration.zero) {
              horasExtrasDia = _durationToString(efetivoDur);
              // 🔥 EXTRA 60% = Total Efetivo * 0.6
              final extra60 = (efetivoDur.inMinutes * 0.6).round();
              extra60Dia = _durationToString(Duration(minutes: extra60));
            }
          } else if (diaSemana != 6) {
            // 🔥 DIAS ÚTEIS (Segunda a Sexta, NÃO feriado)
            final diff = efetivoDur - previstoDur;
            if (diff.isNegative) {
              horasDevidasDia = _durationToString(diff.abs());
            } else if (diff > Duration.zero) {
              horasExtrasDia = _durationToString(diff);
              // 🔥 EXTRA 60% = Horas Extras * 0.6
              final extra60 = (diff.inMinutes * 0.6).round();
              extra60Dia = _durationToString(Duration(minutes: extra60));
            }
          }
        }
      }
      // 🔥 SE FOR AJUSTE MANUAL, todos os campos continuam '00:00'

      String localizacaoEntrada = '';
      if (entrada.id.isNotEmpty) {
        localizacaoEntrada = entrada.endereco;
      }

      String localizacaoSaida = '';
      if (saida.id.isNotEmpty) {
        localizacaoSaida = saida.endereco;
      } else if (retornoAlmoco.id.isNotEmpty) {
        localizacaoSaida = retornoAlmoco.endereco;
      } else if (saidaAlmoco.id.isNotEmpty) {
        localizacaoSaida = saidaAlmoco.endereco;
      } else if (entrada.id.isNotEmpty) {
        localizacaoSaida = entrada.endereco;
      }

      dias.add(
        RelatorioDiario(
          data: data,
          diaSemana: diasSemana[diaSemana]!,
          evento: evento,
          entrada: entrada.id.isNotEmpty ? _formatarHora(entrada.dataHora) : '',
          saidaAlmoco: saidaAlmoco.id.isNotEmpty
              ? _formatarHora(saidaAlmoco.dataHora)
              : '',
          retornoAlmoco: retornoAlmoco.id.isNotEmpty
              ? _formatarHora(retornoAlmoco.dataHora)
              : '',
          saida: saida.id.isNotEmpty ? _formatarHora(saida.dataHora) : '',
          total: total,
          totalPrevisto: previsto,
          localizacaoEntrada: localizacaoEntrada,
          localizacaoSaida: localizacaoSaida,
          isFeriado: isFeriado,
          nomeFeriado: nomeFeriado,
          // 🔥 NOVOS CAMPOS
          horasDevidas: horasDevidasDia,
          horasExtras: horasExtrasDia,
          extra60: extra60Dia,
          extra100: extra100Dia,
        ),
      );
    }

    return dias;
  }

  String _formatarHora(DateTime data) {
    return '${data.hour.toString().padLeft(2, '0')}:${data.minute.toString().padLeft(2, '0')}';
  }

  Duration _stringToDuration(String time) {
    if (time.isEmpty || time == '00:00') return Duration.zero;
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

  // 🔥 FUNÇÃO CORRIGIDA: RECEBE funcionarioId COMO PARÂMETRO
  RelatorioMensal _calcularTotais(
    List<RelatorioDiario> dias,
    Map<String, dynamic> funcionario,
    int mes,
    int ano,
    String funcionarioId,
  ) {
    // 🔥 SOMA DAS COLUNAS
    Duration totalHorasDevidas = Duration.zero;
    Duration totalHorasExtras = Duration.zero;
    Duration totalExtras60 = Duration.zero;
    Duration totalExtras100 = Duration.zero;
    Duration totalEfetivo = Duration.zero;

    for (var dia in dias) {
      // 🔥 SOMA OS VALORES JÁ CALCULADOS PARA CADA DIA
      totalHorasDevidas += _stringToDuration(dia.horasDevidas);
      totalHorasExtras += _stringToDuration(dia.horasExtras);
      totalExtras60 += _stringToDuration(dia.extra60);
      totalExtras100 += _stringToDuration(dia.extra100);
      totalEfetivo += _stringToDuration(dia.total);
    }

    final horasDevidas = _durationToString(totalHorasDevidas);
    final horasExtras = _durationToString(totalHorasExtras);

    final horasMensais = Duration(hours: 220);
    final horasMensaisStr = _durationToString(horasMensais);

    Duration subtotal;
    final temRegistros = dias.any(
      (dia) =>
          dia.entrada.isNotEmpty ||
          dia.saida.isNotEmpty ||
          dia.saidaAlmoco.isNotEmpty ||
          dia.retornoAlmoco.isNotEmpty,
    );

    if (temRegistros) {
      final horasMensaisDur = _stringToDuration(horasMensaisStr);
      final horasDevidasDur = _stringToDuration(horasDevidas);
      final horasExtrasDur = _stringToDuration(horasExtras);

      subtotal =
          horasMensaisDur -
          horasDevidasDur +
          horasExtrasDur +
          totalExtras60 +
          totalExtras100;
    } else {
      subtotal = Duration.zero;
    }

    return RelatorioMensal(
      funcionarioId: funcionarioId,
      funcionarioNome: funcionario['nome'] ?? '',
      cargo: funcionario['cargo'] ?? '',
      mes: mes,
      ano: ano,
      dias: dias,
      horasMensais: horasMensaisStr,
      totalPrevisto: '194:00',
      totalEfetivo: _durationToString(totalEfetivo),
      horasDevidas: horasDevidas,
      horasExtrasTrabalhadas: horasExtras,
      horasExtras60: _durationToString(totalExtras60),
      horasExtras100: _durationToString(totalExtras100),
      subtotal: _durationToString(subtotal),
      total: _durationToString(subtotal),
    );
  }
}