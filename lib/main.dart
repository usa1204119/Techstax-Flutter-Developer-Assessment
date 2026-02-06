import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/theme.dart';
import 'auth/login_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://gbaxvhnqpharvjnfjckl.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdiYXh2aG5xcGhhcnZqbmZqY2tsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzAyNjE2NjMsImV4cCI6MjA4NTgzNzY2M30.IfExVgKNDZ9SvEgFr5MfNerevS7Nl8Xe2Dx9UYRBVYY',
  );

  runApp(const MiniTaskHub());
}

class MiniTaskHub extends StatefulWidget {
  const MiniTaskHub({super.key});

  @override
  State<MiniTaskHub> createState() => _MiniTaskHubState();

  static _MiniTaskHubState of(BuildContext context) =>
      context.findAncestorStateOfType<_MiniTaskHubState>()!;
}

class _MiniTaskHubState extends State<MiniTaskHub> {
  ThemeMode _themeMode = ThemeMode.dark;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Show splash for minimum 2 seconds
    await Future.delayed(const Duration(seconds: 3));
    
    if (mounted) {
      setState(() {
        _showSplash = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return const SplashScreen();
    }

    // Check current auth state after splash
    final session = Supabase.instance.client.auth.currentSession;
    
    if (session == null) {
      return const LoginScreen();
    } else {
      return const DashboardScreen();
    }
  }
}
