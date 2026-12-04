import 'package:flutter_test/flutter_test.dart';
import 'package:passo_livre/dados.dart';
import 'package:passo_livre/persistencia.dart';

class BancoEmMemoria implements Persistencia {
  final linhas = <int, Map<String, Object>>{};
  int proximo = 1;
  bool indisponivel = false;

  void verificar() {
    if (indisponivel) throw StateError('Banco indisponível');
  }

  @override
  Future<List<Map<String, Object?>>> abrir() async {
    verificar();
    return [for (final id in linhas.keys.toList().reversed)
      {...linhas[id]!, 'id': id}];
  }

  @override
  Future<int> inserir(Map<String, Object> valores) async {
    verificar();
    final id = proximo++;
    linhas[id] = Map.of(valores);
    return id;
  }

  @override
  Future<void> atualizar(int id, Map<String, Object> valores) async {
    verificar();
    linhas[id] = Map.of(valores);
  }

  @override
  Future<void> excluir(int id) async {
    verificar();
    linhas.remove(id);
  }
}

void main() {
  const aberta = Ocorrencia('Mooca', 'Rampa bloqueada', false);
  const fechada = Ocorrencia('Sé', 'Piso reparado', true);
  late BancoEmMemoria banco;
  late Registros dados;

  setUp(() {
    banco = BancoEmMemoria();
    dados = Registros(banco: banco);
  });
  tearDown(() => dados.dispose());

  test('prepara campos de cadastro sem impor um id', () {
    expect(aberta.paraBanco(), {'local': 'Mooca', 'problema': 'Rampa bloqueada', 'resolvido': 0});
  });

  test('recupera do banco o id e a situação resolvida', () {
    final item = Ocorrencia.daLinha({...fechada.paraBanco(), 'id': 8});
    expect([item.id, item.local, item.problema, item.resolvido],
        [8, 'Sé', 'Piso reparado', true]);
  });

  test('primeira abertura termina com lista vazia', () async {
    await dados.iniciar();
    expect(dados.itens, isEmpty);
    expect(dados.carregando, isFalse);
    expect(dados.falhou, isFalse);
  });

  test('notifica o início e o fim do carregamento', () async {
    final estados = <bool>[];
    dados.addListener(() => estados.add(dados.carregando));
    await dados.iniciar();
    expect(estados, [true, false]);
  });

  test('cadastro usa o id devolvido pelo banco', () async {
    banco.proximo = 17;
    await dados.salvar(aberta);
    expect(dados.itens.single.id, 17);
    expect(banco.linhas[17], aberta.paraBanco());
  });

  test('mostra o novo cadastro primeiro', () async {
    await dados.salvar(aberta);
    await dados.salvar(fechada);
    expect(dados.itens.map((item) => item.local), ['Sé', 'Mooca']);
  });

  test('edição atualiza o mesmo registro no banco e na lista', () async {
    await dados.salvar(aberta);
    final id = dados.itens.single.id!;
    await dados.salvar(Ocorrencia('Mooca', 'Rampa liberada', true, id: id));
    expect(dados.itens.single.resolvido, isTrue);
    expect(banco.linhas[id]!['problema'], 'Rampa liberada');
  });

  test('exclusão preserva os demais registros', () async {
    await dados.salvar(aberta);
    await dados.salvar(fechada);
    await dados.excluir(1);
    expect(dados.itens.single.id, 2);
    expect(banco.linhas.keys, [2]);
  });

  test('nova instância restaura os registros salvos', () async {
    await dados.salvar(aberta);
    final reaberto = Registros(banco: banco);
    addTearDown(reaberto.dispose);
    await reaberto.iniciar();
    expect(reaberto.itens.single.local, 'Mooca');
    expect(reaberto.itens.single.resolvido, isFalse);
  });

  test('falha de leitura encerra carregamento e permite tentar novamente', () async {
    banco.indisponivel = true;
    await dados.iniciar();
    expect(dados.falhou, isTrue);
    expect(dados.carregando, isFalse);
    banco.indisponivel = false;
    await dados.iniciar();
    expect(dados.falhou, isFalse);
  });

  test('falha de gravação preserva lista vazia', () async {
    banco.indisponivel = true;
    await expectLater(dados.salvar(aberta), throwsStateError);
    expect(dados.itens, isEmpty);
  });

  test('falha ao excluir preserva ocorrência na interface', () async {
    await dados.salvar(aberta);
    banco.indisponivel = true;
    await expectLater(dados.excluir(1), throwsStateError);
    expect(dados.itens.single.id, 1);
  });
}
