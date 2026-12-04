import 'persistencia.dart';
import 'package:flutter/foundation.dart';
import 'banco_sqlite.dart' if (dart.library.js_interop) 'banco_web.dart';

class Ocorrencia {
  final int? id;
  final String local;
  final String problema;
  final bool resolvido;

  const Ocorrencia(this.local, this.problema, this.resolvido, {this.id});

  Map<String, Object> paraBanco() => {
    'local': local,
    'problema': problema,
    'resolvido': resolvido ? 1 : 0,
  };

  factory Ocorrencia.daLinha(Map<String, Object?> linha) => Ocorrencia(
    linha['local'] as String, linha['problema'] as String,
    linha['resolvido'] == 1, id: linha['id'] as int,
  );
}

class Registros extends ChangeNotifier {
  final Persistencia banco;

  Registros({Persistencia? banco}) : banco = banco ?? BancoRegistros();
  List<Ocorrencia> itens = [];
  bool carregando = true;
  bool falhou = false;

  Future<void> iniciar() async {
    carregando = true;
    falhou = false;
    notifyListeners();
    try {
      final linhas = await banco.abrir();
      itens = linhas.map(Ocorrencia.daLinha).toList();
    } catch (erro, pilha) {
      debugPrint('Erro ao abrir os registros: $erro\n$pilha');
      falhou = true;
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  Future<void> salvar(Ocorrencia item) async {
    if (item.id == null) {
      final id = await banco.inserir(item.paraBanco());
      itens.insert(0, Ocorrencia(item.local, item.problema, item.resolvido, id: id));
    } else {
      await banco.atualizar(item.id!, item.paraBanco());
      itens[itens.indexWhere((o) => o.id == item.id)] = item;
    }
    notifyListeners();
  }

  Future<void> excluir(int id) async {
    await banco.excluir(id);
    itens.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}
