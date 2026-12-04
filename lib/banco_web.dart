import 'persistencia.dart';
import 'package:sembast_web/sembast_web.dart';

class BancoRegistros implements Persistencia {
  final _registros = intMapStoreFactory.store('ocorrencias');
  late Database _banco;

  Future<List<Map<String, Object?>>> abrir() async {
    _banco = await databaseFactoryWeb.openDatabase('passo_livre');
    final registros = (await _registros.find(_banco)).toList();
    registros.sort((a, b) => b.key.compareTo(a.key));
    return [for (final registro in registros) {...registro.value, 'id': registro.key}];
  }

  Future<int> inserir(Map<String, Object> valores) => _registros.add(_banco, valores);

  Future<void> atualizar(int id, Map<String, Object> valores) async {
    await _registros.record(id).update(_banco, valores);
  }

  Future<void> excluir(int id) async {
    await _registros.record(id).delete(_banco);
  }
}
