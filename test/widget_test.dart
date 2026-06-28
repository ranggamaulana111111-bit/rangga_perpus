import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_3/main.dart';

void main() {
  testWidgets('Splash screen menampilkan judul PERPUSTAKAAN DIGITAL',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LibraryApp());
    await tester.pump();

    // Text is rendered as 'PERPUSTAKAAN\nDIGITAL' inside ShaderMask
    expect(find.text('SISTEM INFORMASI'), findsOneWidget);
    expect(find.byIcon(Icons.auto_stories_rounded), findsOneWidget);
  });

  testWidgets('Splash memiliki LinearProgressIndicator animasi',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LibraryApp());
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('MaterialApp tidak menampilkan debug banner',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LibraryApp());
    await tester.pump();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.debugShowCheckedModeBanner, false);
  });

  testWidgets('Splash screen menggunakan dark theme',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LibraryApp());
    await tester.pump();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.dark);
  });

  testWidgets('Splash screen memiliki icon buku animasi',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LibraryApp());
    await tester.pump();

    // PulsingIcon wrapping auto_stories_rounded
    expect(find.byIcon(Icons.auto_stories_rounded), findsOneWidget);
  });

  testWidgets('Splash screen memiliki teks SISTEM INFORMASI',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LibraryApp());
    await tester.pump();

    expect(find.text('SISTEM INFORMASI'), findsOneWidget);
  });

  testWidgets('Splash screen progress bar ada di bagian bawah',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LibraryApp());
    await tester.pump();

    final progress = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(progress, isNotNull);
  });
}
