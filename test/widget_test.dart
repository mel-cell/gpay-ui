import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';

void main() {
  testWidgets('Saldo dapat disembunyikan dan ditampilkan kembali', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byTooltip('Sembunyikan saldo'));
    await tester.pump();
    expect(find.text('Rp1.500.000'), findsNothing);
    await tester.tap(find.byTooltip('Tampilkan saldo'));
    await tester.pump();
    expect(find.text('Rp1.500.000'), findsOneWidget);
  });

  testWidgets('Navigasi mempertahankan Beranda dan QRIS membuka aksi', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Keuangan'));
    await tester.pump();
    expect(find.text('Ringkasan pemasukan dan pengeluaran'), findsOneWidget);

    await tester.tap(find.text('Beranda'));
    await tester.pump();
    expect(find.text('Saldo tersedia'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Bayar dengan QRIS'));
    await tester.pumpAndSettle();
    expect(find.text('Arahkan kamera ke kode QR untuk membayar.'), findsOneWidget);
  });
}
