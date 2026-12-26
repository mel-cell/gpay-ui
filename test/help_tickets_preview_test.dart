import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/screens/help_tickets_screen.dart';

void main() {
  testWidgets('Preview displays active ticket', (tester) async {
    await tester.pumpWidget(previewHelpTicketsScreen());
    await tester.pump();
    expect(find.text('Proses investigasi akun'), findsOneWidget);
    expect(find.text('Belum ada tiket saat ini'), findsNothing);
  });
}
