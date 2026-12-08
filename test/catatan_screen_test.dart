import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panen/screens/catatan_screen.dart';
import 'package:panen/theme/app_theme.dart';

void main() {
  Widget buildTestApp() {
    return MaterialApp(
      theme: AppTheme.light,
      home: const CatatanScreen(),
    );
  }

  testWidgets('Menampilkan AppBar, TabBar Data & List Data, serta 9 Icon CRUD',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());

    expect(find.text('Kelompok 1 IF-A – PANEN'), findsOneWidget);
    expect(find.text('Data'), findsOneWidget);
    expect(find.text('List Data'), findsOneWidget);

    for (final label in [
      'First',
      'Prev',
      'Next',
      'Last',
      'Refresh',
      'Tambah',
      'Edit',
      'Hapus',
      'Cari',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    // Record awal pertama dimuat ke form Data
    expect(find.text('Data 1 dari 2'), findsOneWidget);
    expect(find.text('Beli pupuk NPK'), findsOneWidget);

    // Navigasi Next -> record kedua
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Data 2 dari 2'), findsOneWidget);
    expect(find.text('Panen cabai 120 kg'), findsOneWidget);

    // Pindah ke tab List Data dan cek tabel
    await tester.tap(find.text('List Data'));
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Untung Musim Ini'), findsOneWidget);
  });

  testWidgets('Tambah, Edit, Cari, dan Hapus catatan berfungsi',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());

    // Klik Tambah untuk masuk mode tambah
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    expect(find.text('Mode: Tambah Data Baru'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Keterangan Catatan'),
      'Jual jagung 50 kg',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Nominal (Rp)'),
      '500000',
    );
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    expect(find.text('Data 1 dari 3'), findsOneWidget);
    expect(find.text('Jual jagung 50 kg'), findsOneWidget);

    // Edit keterangan
    await tester.enterText(
      find.widgetWithText(TextField, 'Keterangan Catatan'),
      'Jual jagung manis 50 kg',
    );
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Jual jagung manis 50 kg'), findsOneWidget);

    // Hapus catatan terpilih
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Catatan?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Data 1 dari 2'), findsOneWidget);

    // Cari catatan
    await tester.tap(find.text('Cari'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Kata kunci (keterangan / kategori)'),
      'cabai',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Cari'));
    await tester.pumpAndSettle();
    expect(find.text('Filter: "cabai" (1 data)'), findsOneWidget);

    // Refresh untuk reset filter
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(find.text('Filter: "cabai" (1 data)'), findsNothing);
  });
}
