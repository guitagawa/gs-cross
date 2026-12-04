# Passo Livre

**Guilherme Tagawa · RM 98306**  
FIAP · Sistemas de Informação · Desenvolvimento Cross-Platform com Flutter · CitizenTech

Uma calçada alagada ou uma rampa bloqueada pode obrigar quem usa cadeira de rodas a seguir pela pista. O Passo Livre permite que moradores registrem esses obstáculos, consultem os locais afetados e acompanhem quais problemas já foram resolvidos. O projeto se relaciona ao **ODS 11 — Cidades e comunidades sustentáveis** pelo foco na acessibilidade dos deslocamentos a pé.

## Executar o projeto

No GitHub, abra **Code → HTTPS** e copie a URL. No terminal, execute `git clone <URL copiada>` e entre na pasta clonada, onde está o arquivo `pubspec.yaml`. Com o SDK Flutter instalado, execute os comandos abaixo.

```shell
flutter pub get
flutter run
```

Para abrir diretamente no **Microsoft Edge** no Windows, use `flutter run -d edge --web-port=7357` após instalar as dependências. O arquivo `Abrir_no_Edge.bat` também executa essas duas etapas. Use a mesma porta e o mesmo perfil do navegador para consultar os dados da mesma origem.

## Usar o aplicativo

| Tela | O que fazer |
|---|---|
| Início | Conferir a quantidade total de registros e quantos estão em aberto. |
| Novo registro | Informar a rua, uma referência e o problema. Os dois campos são obrigatórios. |
| Registros | Consultar a lista e selecionar uma ocorrência. |
| Detalhes | Conferir o local, a descrição e a situação. Editar abre o formulário preenchido. Excluir solicita confirmação. |
| Sobre o ODS 11 | Consultar a relação entre o projeto e a acessibilidade urbana. |

## Arquitetura e armazenamento

As telas em `lib/telas/` observam `Registros`, um `ChangeNotifier` exposto com Provider. O formulário valida os campos antes de salvar. O Provider aguarda a operação no banco e notifica as telas após cadastro, edição ou exclusão. A lista usa `ListView.separated` e contempla carregamento, erro e lista vazia.

No Android, o aplicativo cria o banco SQLite `passo_livre.db` e a tabela `ocorrencias` na primeira abertura. No Edge, usa Sembast sobre IndexedDB, com o identificador como chave do registro. Os dois adaptadores implementam a mesma interface assíncrona em `lib/persistencia.dart`. Os dados ficam no aparelho ou no perfil do navegador onde foram cadastrados.

| Campo | Tipo no SQLite | Finalidade |
|---|---|---|
| id | INTEGER PRIMARY KEY | Identificador gerado pelo banco |
| local | TEXT NOT NULL | Rua e referência |
| problema | TEXT NOT NULL | Descrição do obstáculo |
| resolvido | INTEGER NOT NULL | 0 indica em aberto e 1 indica resolvido |

## Testes

```shell
flutter test
```

A suíte em `test/registros_test.dart` contém 12 testes unitários de conversão do modelo e comportamento do Provider. Ela verifica leitura inicial, notificações, identificadores, ordenação, edição, exclusão, restauração dos registros e falhas de leitura ou gravação. Cada teste usa um banco em memória independente.

## Galeria de telas

### Tela inicial
![Painel com total de registros e problemas em aberto](docs/telas/inicio.webp)

### Lista de registros
![Lista de ocorrências cadastradas](docs/telas/lista.webp)

### Formulário
![Formulário de cadastro de ocorrências](docs/telas/formulario.webp)

### Validação dos campos obrigatórios
![Formulário com os avisos de local e descrição obrigatórios](docs/telas/validacao.png)

### Detalhes
![Ocorrência com situação e ações de edição e exclusão](docs/telas/detalhes.webp)

### Sobre o ODS 11
![Explicação da relação entre acessibilidade urbana e ODS 11](docs/telas/ods11.png)

Para reproduzir as duas capturas de validação e ODS 11 usando os widgets Flutter, execute `flutter test --update-goldens tool/galeria_test.dart`. Essa rotina abre as telas e pressiona Salvar com os campos vazios para registrar a validação.
