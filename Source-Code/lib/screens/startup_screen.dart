import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/place_repository.dart';
import '../theme/app_theme.dart';
import 'home_shell.dart';
import 'onboarding_screen.dart';
import 'splash_screen.dart';

class StartupScreen extends StatefulWidget {
  const StartupScreen({
    super.key,
    this.repository,
  });

  final PlaceRepository? repository;

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  static const _onboardingCompleteKey = 'safemate.onboarding.complete';

  bool _isLoading = true;
  bool _showOnboarding = false;
  String? _startupError;
  String? _onboardingError;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final preferencesFuture = SharedPreferences.getInstance();
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      final preferences = await preferencesFuture;
      if (!mounted) return;
      setState(() {
        _showOnboarding = preferences.getBool(_onboardingCompleteKey) != true;
        _isLoading = false;
        _startupError = null;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _startupError = 'SafeMate could not check its saved preferences.';
      });
    }
  }

  Future<bool> _completeOnboarding() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setBool(_onboardingCompleteKey, true);
      if (!saved) {
        if (!mounted) return false;
        setState(() {
          _onboardingError = 'Could not save this setting. Please try again.';
        });
        return false;
      }
      if (!mounted) return false;
      setState(() {
        _showOnboarding = false;
        _onboardingError = null;
      });
      return true;
    } on Exception {
      if (!mounted) return false;
      setState(() {
        _onboardingError = 'Could not save this setting. Please try again.';
      });
      return false;
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _startupError = null;
    });
    _initialize();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SplashScreen();
    }
    if (_startupError != null) {
      return _StartupError(message: _startupError!, onRetry: _retry);
    }
    if (_showOnboarding) {
      return OnboardingScreen(
        onFinish: _completeOnboarding,
        errorMessage: _onboardingError,
      );
    }
    return SafeMateShell(repository: widget.repository);
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 42, color: AppTheme.purple),
                  const SizedBox(height: 14),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
