import 'package:material_ui/material_ui.dart';

import 'screens/app_shell.dart';
import 'screens/welcome_screen.dart';
import 'services/auth_service.dart';
import 'services/progress_repository.dart';
import 'services/voice_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CalloraLangApp());
}

/// Root widget for CalloraLang with Milk & Dark Chocolate theming, local auth,
/// offline-first progress, and shared Text-to-Speech controller.
class CalloraLangApp extends StatefulWidget {
  const CalloraLangApp({
    super.key,
    this.store,
    this.authStore,
    this.startAsGuest = false,
  });

  final ProgressStore? store;
  final AuthStore? authStore;

  /// Convenience flag for tests that jump straight into the main dashboard.
  final bool startAsGuest;

  @override
  State<CalloraLangApp> createState() => _CalloraLangAppState();
}

class _CalloraLangAppState extends State<CalloraLangApp> {
  late final ProgressRepository _repository;
  late final AuthService _authService;
  late final TtsController _ttsController;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _repository = ProgressRepository(
      store: widget.store ?? SharedPreferencesProgressStore(),
    );
    _authService = AuthService(
      store: widget.authStore ?? SharedPreferencesAuthStore(),
      initialGuest: widget.startAsGuest,
    );
    _ttsController = TtsController();
    _repository.addListener(_handleProgressChanged);
    _repository.load();
    _authService.load();
  }

  @override
  void dispose() {
    _repository.removeListener(_handleProgressChanged);
    _repository.dispose();
    _authService.dispose();
    _ttsController.dispose();
    super.dispose();
  }

  void _handleProgressChanged() {
    if (!mounted) return;
    _ttsController.setSpeechRate(_repository.state.speechRate);
    final savedMode = _themeModeFromName(_repository.state.themeModeName);
    if (_themeMode == savedMode) return;
    setState(() => _themeMode = savedMode);
  }

  void _handleThemeModeChanged(ThemeMode mode) {
    if (_themeMode != mode) setState(() => _themeMode = mode);
    _repository.setThemeModeName(mode.name);
  }

  ThemeMode _themeModeFromName(String name) {
    return switch (name) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CalloraLang',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: ListenableBuilder(
        listenable: _authService,
        builder: (context, _) {
          if (!_authService.isLoaded) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (!_authService.isAuthenticated) {
            return WelcomeScreen(authService: _authService);
          }
          return AppShell(
            repository: _repository,
            authService: _authService,
            ttsController: _ttsController,
            themeMode: _themeMode,
            onThemeModeChanged: _handleThemeModeChanged,
          );
        },
      ),
    );
  }
}
