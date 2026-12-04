import 'persistencia.dart';
import 'package:sqflite/sqflite.dart';

class BancoRegistros implements Persistencia {
  late Database banco;

  Future<List<Map<String, Object?>>> abrir() async {
    banco = await openDatabase('passo_livre.db', version: 1,
      onCreate: (db, versao) async {
        await db.execute('CREATE TABLE ocorrencias (id INTEGER PRIMARY KEY, local TEXT NOT NULL, problema TEXT NOT NULL, resolvido INTEGER NOT NULL)');
      },
    );
    return banco.query('ocorrencias', orderBy: 'id DESC');
  }

  Future<int> inserir(Map<String, Object> valores) => banco.insert('ocorrencias', valores);

  Future<void> atualizar(int id, Map<String, Object> valores) async {
    await banco.update('ocorrencias', valores, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> excluir(int id) async {
    await banco.delete('ocorrencias', where: 'id = ?', whereArgs: [id]);
  }
}
