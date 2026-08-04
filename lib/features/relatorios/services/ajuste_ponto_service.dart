import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ajuste_ponto_model.dart';

class AjustePontoService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔥 SALVAR AJUSTE
  Future<void> salvarAjuste(AjustePonto ajuste) async {
    if (ajuste.funcionarioId.isEmpty) {
      throw Exception('funcionarioId não pode ser vazio');
    }

    final docRef = _firestore
        .collection('ajustes_ponto')
        .doc(ajuste.funcionarioId)
        .collection(ajuste.data.year.toString())
        .doc(ajuste.data.month.toString())
        .collection('dias')
        .doc(ajuste.data.day.toString());

    await docRef.set(ajuste.toFirestore());
  }

  // 🔥 BUSCAR AJUSTE POR DIA
  Future<AjustePonto?> buscarAjustePorDia(
    String funcionarioId,
    DateTime data,
  ) async {
    try {
      if (funcionarioId.isEmpty) return null;

      final doc = await _firestore
          .collection('ajustes_ponto')
          .doc(funcionarioId)
          .collection(data.year.toString())
          .doc(data.month.toString())
          .collection('dias')
          .doc(data.day.toString())
          .get();

      if (doc.exists) {
        return AjustePonto.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // 🔥 BUSCAR AJUSTES DO MÊS
  Future<Map<int, String>> buscarAjustesDoMes(
    String funcionarioId,
    int ano,
    int mes,
  ) async {
    try {
      if (funcionarioId.isEmpty) return {};

      final snapshot = await _firestore
          .collection('ajustes_ponto')
          .doc(funcionarioId)
          .collection(ano.toString())
          .doc(mes.toString())
          .collection('dias')
          .get();

      final Map<int, String> resultados = {};
      for (var doc in snapshot.docs) {
        try {
          final dataStr = doc.data()['data'] as String?;
          final evento = doc.data()['evento'] as String?;
          
          if (dataStr != null && evento != null) {
            final data = DateTime.parse(dataStr);
            resultados[data.day] = evento;
          }
        } catch (e) {
          // Ignora erro em um documento específico
        }
      }
      return resultados;
    } catch (e) {
      return {};
    }
  }

  // 🔥 REMOVER AJUSTE
  Future<void> removerAjuste(
    String funcionarioId,
    DateTime data,
  ) async {
    try {
      if (funcionarioId.isEmpty) {
        throw Exception('funcionarioId não pode ser vazio');
      }

      await _firestore
          .collection('ajustes_ponto')
          .doc(funcionarioId)
          .collection(data.year.toString())
          .doc(data.month.toString())
          .collection('dias')
          .doc(data.day.toString())
          .delete();
    } catch (e) {
      rethrow;
    }
  }
}