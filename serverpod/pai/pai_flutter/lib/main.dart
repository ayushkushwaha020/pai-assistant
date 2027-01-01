// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pai_client/pai_client.dart';

import 'client.dart';
import 'screens/pai_home_shell.dart';
import 'screens/sign_in_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const PaiApp());
}

class PaiApp extends StatelessWidget {
  const PaiApp({super.key, this.initialBundle});

  final PaiDashboardBundle? initialBundle;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PAI ASSISTANT Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF070B14),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6),
          secondary: Color(0xFF8B5CF6),
          surface: Color(0xFF0D1424),
          error: Color(0xFFEF4444),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF0D1424),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFF1E293B)),
          ),
        ),
        useMaterial3: true,
      ),
      home: initialBundle != null
          ? PaiHomeShell(initialBundle: initialBundle)
          : const SignInScreen(child: PaiHomeShell()),
    );
  }
}
