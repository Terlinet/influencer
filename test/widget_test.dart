import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

import 'package:terlinet_influencer/main.dart';

void main() {
  testWidgets('home page displays the TerlineT logo', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TerlineTApp());

    expect(find.text('E R L I N E'), findsOneWidget);
    expect(find.text('T'), findsNWidgets(2));
    expect(find.text('😄'), findsNWidgets(2));
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Como usar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Play opens the script editor', (tester) async {
    await tester.pumpWidget(const TerlineTApp());

    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('O que você vai apresentar?'), findsOneWidget);
    expect(find.text('Abrir câmera'), findsOneWidget);
  });

  testWidgets('Como usar opens the tutorial page', (tester) async {
    await tester.pumpWidget(const TerlineTApp());

    await tester.tap(find.text('Como usar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Guia de uso'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
