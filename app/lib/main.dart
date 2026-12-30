import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'list_page.dart';
import 'theme.dart';

// 10.0.2.2 is the computer itself, seen from the Android emulator.
// In a browser the backend serves the app, so the address is the page's own.
final _defaultServer = kIsWeb ? Uri.base.origin : 'http://10.0.2.2:3000';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DateFormat.useNativeDigitsByDefaultFor('ar', false); // 10 and not ١٠, like the other numbers in the app
  final settings = await SharedPreferences.getInstance();
  runApp(RepairDeskApp(settings: settings));
}

class RepairDeskApp extends StatefulWidget {
  const RepairDeskApp({super.key, required this.settings, this.api});

  final SharedPreferences settings;
  final Api? api; // tests pass their own

  @override
  State<RepairDeskApp> createState() => _RepairDeskAppState();
}

/// Holds the two settings of the app: the language and the server address.
class _RepairDeskAppState extends State<RepairDeskApp> {
  late String _language =
      widget.settings.getString('language') ?? (PlatformDispatcher.instance.locale.languageCode == 'ar' ? 'ar' : 'en');
  late Api _api = widget.api ?? Api(widget.settings.getString('server') ?? _defaultServer);

  void _switchLanguage() {
    setState(() => _language = _language == 'ar' ? 'en' : 'ar');
    widget.settings.setString('language', _language);
  }

  void _changeServer(String address) {
    setState(() => _api = Api(address));
    widget.settings.setString('server', address);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Repair Desk',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      locale: Locale(_language), // Arabic also turns the whole layout right-to-left
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: ListPage(api: _api, onSwitchLanguage: _switchLanguage, onServerChanged: _changeServer),
    );
  }
}
