import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';
import 'signup_screen.dart';

/// Simple, animation-free onboarding screen introducing CalloraLang's core
/// English learning features.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.authService,
  });

  final AuthService authService;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const _features = <_OnboardingStep>[
    _OnboardingStep(
      icon: Icons.phone_in_talk_rounded,
      title: 'Practice Real Conversations',
      description:
          'Build confidence with everyday telephone scenarios, polite responses, and practical roleplay scripts.',
      highlight: 'Interviews, office calls, campus & daily life',
      colorKey: 'primary',
    ),
    _OnboardingStep(
      icon: Icons.mic_rounded,
      title: 'Listen & Speak Clearly',
      description:
          'Hear natural pronunciation with text-to-speech and practice speaking aloud at your own pace.',
      highlight: 'Live microphone practice with instant playback',
      colorKey: 'teal',
    ),
    _OnboardingStep(
      icon: Icons.menu_book_rounded,
      title: 'Grow Your Vocabulary',
      description:
          'Learn useful daily words and sentences, save your own notes, and track every milestone offline.',
      highlight: 'Progress saved safely on your device',
      colorKey: 'caramel',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    setState(() => _currentIndex = index);
    _pageController.jumpToPage(index);
  }

  void _handleNext() {
    if (_currentIndex < _features.length - 1) {
      _goToPage(_currentIndex + 1);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SignupScreen(authService: widget.authService),
      ),
    );
  }

  void _handleSkip() {
    Navigator.of(context).pop();
  }

  Color _accentFor(String colorKey, AppSemanticColors semantic) {
    return switch (colorKey) {
      'teal' => semantic.teal,
      'caramel' => semantic.caramel,
      _ => semantic.milkChocolate,
    };
  }

  Color _containerFor(String colorKey, AppSemanticColors semantic) {
    return switch (colorKey) {
      'teal' => semantic.successContainer,
      'caramel' => semantic.violetContainer,
      _ => semantic.infoContainer,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final isLast = _currentIndex == _features.length - 1;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('How CalloraLang Works'),
        actions: [
          TextButton(
            key: const ValueKey('onboarding_skip_button'),
            onPressed: _handleSkip,
            child: const Text('Skip'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _features.length,
                      onPageChanged: (index) {
                        setState(() => _currentIndex = index);
                      },
                      itemBuilder: (context, index) {
                        final step = _features[index];
                        final accent = _accentFor(step.colorKey, semantic);
                        final container =
                            _containerFor(step.colorKey, semantic);

                        return Center(
                          child: SingleChildScrollView(
                            child: PremiumSurfaceCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 32,
                              ),
                              borderRadius: 20,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AccentIconBadge(
                                    icon: step.icon,
                                    color: accent,
                                    backgroundColor: container,
                                    size: 76,
                                    iconSize: 36,
                                    borderRadius: 20,
                                  ),
                                  const SizedBox(height: 24),
                                  Text(
                                    'STEP ${index + 1} OF ${_features.length}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: accent,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    step.title,
                                    textAlign: TextAlign.center,
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    step.description,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: semantic.textMuted,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  MetaPill(
                                    label: step.highlight,
                                    backgroundColor: container,
                                    foregroundColor: accent,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_features.length, (index) {
                      final active = index == _currentIndex;
                      return Container(
                        width: active ? 24 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: active
                              ? colorScheme.primary
                              : semantic.cardBorder,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (_currentIndex > 0) ...[
                        Expanded(
                          child: OutlinedButton(
                            key: const ValueKey('onboarding_back_button'),
                            onPressed: () => _goToPage(_currentIndex - 1),
                            child: const Text('Back'),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: FilledButton(
                          key: const ValueKey('onboarding_next_button'),
                          onPressed: _handleNext,
                          child: Text(isLast ? 'Get Started' : 'Next'),
                        ),
                      ),
                    ],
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

class _OnboardingStep {
  const _OnboardingStep({
    required this.icon,
    required this.title,
    required this.description,
    required this.highlight,
    required this.colorKey,
  });

  final IconData icon;
  final String title;
  final String description;
  final String highlight;
  final String colorKey;
}
