import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repair_desk/api.dart';
import 'package:repair_desk/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> message({required int id, required String customer, required String aiStatus}) => {
  'id': id,
  'customer': customer,
  'text': 'My brakes stopped working',
  'received_at': '2026-01-10T06:15:00.000Z',
  'status': 'new',
  'urgency': 'high',
  'category': 'repair',
  'summary_en': aiStatus == 'done' ? 'Brakes do not work' : '',
  'summary_ar': aiStatus == 'done' ? 'الفرامل لا تعمل' : '',
  'ai_status': aiStatus,
  'suggested_reply': '',
  'reply': '',
};

void main() {
  final sent = <String>[]; // every change the app sends to the backend

  Future<void> startApp(WidgetTester tester, List<Map<String, dynamic>> messages) async {
    sent.clear();
    tester.view.physicalSize = const Size(1170, 2532); // a phone, not the wide default screen
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'language': 'en'});
    final backend = MockClient((request) async {
      final headers = {'content-type': 'application/json; charset=utf-8'};
      if (request.method == 'GET') return http.Response(jsonEncode({'messages': messages}), 200, headers: headers);
      sent.add('${request.method} ${request.url.path} ${request.body}');
      return http.Response(jsonEncode({...messages.first, ...jsonDecode(request.body)}), 200, headers: headers);
    });
    final settings = await SharedPreferences.getInstance();
    await tester.pumpWidget(RepairDeskApp(settings: settings, api: Api('http://test', backend)));
    await tester.pumpAndSettle();
  }

  testWidgets('on a phone that has no backend yet, the owner can type its address', (tester) async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    final settings = await SharedPreferences.getInstance();
    final nothingThere = MockClient((_) async => throw http.ClientException('no answer'));
    await tester.pumpWidget(RepairDeskApp(settings: settings, api: Api('http://test', nothingThere)));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Server address'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '192.168.1.20:3000/');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(settings.getString('server'), 'http://192.168.1.20:3000');
  });

  testWidgets('switching to Arabic turns the page right-to-left and shows the Arabic summary', (tester) async {
    await startApp(tester, [message(id: 1, customer: 'Lina', aiStatus: 'done')]);
    expect(find.text('Brakes do not work'), findsOneWidget);

    await tester.tap(find.text('عربي'));
    await tester.pumpAndSettle();

    expect(find.text('الفرامل لا تعمل'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('Lina'))), TextDirection.rtl);
  });

  testWidgets('when the AI failed, the owner can still write a reply and finish the message', (tester) async {
    await startApp(tester, [message(id: 1, customer: 'Lina', aiStatus: 'failed')]);
    await tester.tap(find.text('Lina'));
    await tester.pumpAndSettle();
    expect(find.textContaining('The AI could not read this message'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Please do not ride it.');
    await tester.pump();
    await tester.tap(find.text('Save reply'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Please do not ride it. We will call you.');
    await tester.pump();
    await tester.tap(find.text('Done')); // also saves the last edit
    await tester.pumpAndSettle();

    expect(sent, [
      'PATCH /api/messages/1 {"reply":"Please do not ride it."}',
      'PATCH /api/messages/1 {"status":"done","reply":"Please do not ride it. We will call you."}',
    ]);
  });
}
