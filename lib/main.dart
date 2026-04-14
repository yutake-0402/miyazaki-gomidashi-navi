import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'services/app_state.dart';
import 'services/notification_service.dart';
import 'screens/area_select_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ja_JP', null);
  if (!kIsWeb) {
    await NotificationService().init();
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const TrashAlertApp(),
    ),
  );
}

class TrashAlertApp extends StatelessWidget {
  const TrashAlertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '宮崎ゴミ出しナビ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B35),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      home: const AreaSelectScreen(),
    );
  }
}
