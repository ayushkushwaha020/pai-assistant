import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'providers/pai_state.dart';
import 'routing/app_router.dart';

void main() {
  final state = PaiStateProvider();
  runApp(PaiMobileApp(state: state));
}

class PaiMobileApp extends StatelessWidget {
  final PaiStateProvider state;
  const PaiMobileApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PAI MOBILE',
      debugShowCheckedModeBanner: false,
      theme: PaiTheme.darkTheme,
      home: PaiMobileShell(state: state),
    );
  }
}
