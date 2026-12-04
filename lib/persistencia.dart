abstract interface class Persistencia {
  Future<List<Map<String, Object?>>> abrir();
  Future<int> inserir(Map<String, Object> valores);
  Future<void> atualizar(int id, Map<String, Object> valores);
  Future<void> excluir(int id);
}
