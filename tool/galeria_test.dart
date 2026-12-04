import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:passo_livre/telas/formulario.dart';
import 'package:passo_livre/telas/inicio.dart';
import 'package:passo_livre/main.dart';

void main() {
  setUpAll(() async {
    final fontes = [
      File(r'C:\Windows\Fonts\segoeui.ttf'),
      File('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'),
      File('/System/Library/Fonts/Supplemental/Arial.ttf'),
    ];
    final fonte = fontes.firstWhere((arquivo) => arquivo.existsSync());
    final bytes = await fonte.readAsBytes();
    await (FontLoader('Galeria')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    await (FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  Future<void> mostrar(WidgetTester tester, Widget tela) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final tema = temaPassoLivre();
    await tester.pumpWidget(RepaintBoundary(
      key: const ValueKey('captura'),
      child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: tema,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          textTheme: Theme.of(context).textTheme.apply(fontFamily: 'Galeria'),
        ),
        child: child!,
      ),
      home: tela,
    )));
    await tester.pumpAndSettle();
  }

  testWidgets('captura formulário com os dois erros visíveis', (tester) async {
    await mostrar(tester, const Formulario());
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Informe o local.'), findsOneWidget);
    expect(find.text('Descreva o problema.'), findsOneWidget);
    await expectLater(find.byKey(const ValueKey('captura')),
        matchesGoldenFile('../docs/telas/validacao.png'));
  });

  testWidgets('captura a explicação do ODS 11', (tester) async {
    await mostrar(tester, const Sobre());
    expect(find.textContaining('Cidades e comunidades sustentáveis'), findsOneWidget);
    await expectLater(find.byKey(const ValueKey('captura')),
        matchesGoldenFile('../docs/telas/ods11.png'));
  });
}
