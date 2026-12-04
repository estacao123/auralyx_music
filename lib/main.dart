import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/player_state.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AuralyxColors.voidBlack,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const AuralyxApp());
}

class AuralyxApp extends StatefulWidget {
  const AuralyxApp({super.key});

  @override
  State<AuralyxApp> createState() => _AuralyxAppState();
}

class _AuralyxAppState extends State<AuralyxApp> {
  final PlayerState _player = PlayerState();
  bool _authenticated = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auralyx',
      debugShowCheckedModeBanner: false,
      theme: AuralyxTheme.darkTheme,
      home: _authenticated
          ? MainShell(
              player: _player,
              onLogout: () => setState(() => _authenticated = false),
            )
          : AuthScreen(onAuthenticated: () => setState(() => _authenticated = true)),
    );
  }
}
