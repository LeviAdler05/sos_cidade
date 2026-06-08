import 'package:sqflite/sqflite.dart' as sqflite;
import '../database/database_helper.dart';
import '../models/chamado.dart';

class ChamadoRepository {
  Future<sqflite.Database> get _db async => await DatabaseHelper.instance.database;

  Future<List<Chamado>> getChamados() async {
    final db = await _db;
    final result = await db.query(
      'chamados',
      orderBy: '''
      CASE
        WHEN prioridade = 'crítica' THEN 1
        WHEN prioridade = 'alta' THEN 2
        WHEN prioridade = 'média' THEN 3
        ELSE 4
      END,
      id DESC
      ''',
    );
    return result.map((e) => Chamado.fromMap(e)).toList();
  }

  Future<void> adicionarChamado(Chamado chamado) async {
    final db = await _db;
    await db.insert(
      'chamados',
      chamado.toMap(),
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );
  }

  Future<void> atualizarStatus(int id, String status) async {
    final db = await _db;
    await db.update(
      'chamados',
      {'status': status, 'sincronizado': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> alternarFavorito(int id, bool ehFavorito) async {
    final db = await _db;
    await db.update(
      'chamados',
      {'favorito': ehFavorito ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> marcarTodosComoSincronizados() async {
    final db = await _db;
    await db.update('chamados', {'sincronizado': 1});
  }
}
