import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

/// Onboarding welcome screen introducing CalloraLang with logo and tagline.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.authService,
  });

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: semantic.authGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: FadeSlideEntrance(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      Center(
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            color: Colors.white.withValues(alpha: 0.14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.26),
                              width: 1.5,
                            ),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: Image.asset(
                              'assets/images/app_logo.png',
                              fit: BoxFit.cover,
                              semanticLabel: 'CalloraLang logo',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Center(
                        child: HeroBadgePill(
                          icon: Icons.graphic_eq_rounded,
                          label: 'ENGLISH VOICE STUDIO',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'CalloraLang',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.9,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Speak English with Confidence.\nPractice Real Conversations Every Day.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: const Color(0xFFF3DFCB),
                          fontWeight: FontWeight.w500,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: const Column(
                          children: [
                            _FeatureRow(
                              icon: Icons.mic_rounded,
                              title: 'Live Voice Conversation',
                              subtitle: 'Speak via mic, hear natural audio replies.',
                            ),
                            SizedBox(height: 14),
                            _FeatureRow(
                              icon: Icons.psychology_outlined,
                              title: '6 AI Practice Scenarios',
                              subtitle:
                                  'Job interviews, office, calls, campus & more.',
                            ),
                            SizedBox(height: 14),
                            _FeatureRow(
                              icon: Icons.menu_book_rounded,
                              title: 'Daily Vocabulary & Progress',
                              subtitle:
                                  'Offline-first words, phrases, notes & history.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      FilledButton.icon(
                        key: const ValueKey('welcome_login_button'),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  LoginScreen(authService: authService),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFF7E8D8),
                          foregroundColor: const Color(0xFF2E170B),
                          minimumSize: const Size(double.infinity, 54),
                        ),
                        icon: const Icon(Icons.login_rounded, size: 20),
                        label: const Text('Sign In'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        key: const ValueKey('welcome_signup_button'),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  SignupScreen(authService: authService),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.42),
                          ),
                          minimumSize: const Size(double.infinity, 54),
                        ),
                        icon: const Icon(Icons.person_add_outlined, size: 20),
                        label: const Text('Create Free Account'),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        key: const ValueKey('welcome_guest_button'),
                        onPressed: () => authService.continueAsGuest(),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFEBD3BC),
                        ),
                        child: const Text('Continue as Guest (Offline)'),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Accounts & progress are saved locally on this device.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.62),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF3DEC9).withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          child: Icon(icon, color: const Color(0xFFF7E4D0), size: 20),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.76),
                  fontSize: 12.2,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
