import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

/// User profile, audio/voice settings, theme selector, and API transparency.
class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({
    super.key,
    required this.authService,
    required this.repository,
    required this.ttsController,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final AuthService authService;
  final ProgressRepository repository;
  final TtsController ttsController;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  void _toast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? context.semanticColors.coral : null,
        ),
      );
  }

  Future<void> _editName() async {
    final user = widget.authService.currentUser;
    if (user == null || user.isGuest) return;
    final ctrl = TextEditingController(text: user.name);
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profile Name'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: AuthService.validateName,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true) {
      final result = await widget.authService.updateProfileName(ctrl.text);
      _toast(result.message ?? 'Updated.', isError: !result.ok);
    }
    ctrl.dispose();
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out of CalloraLang?'),
        content: const Text(
          'Your local learning progress, vocabulary, and conversation history stay safely stored on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await widget.ttsController.stop();
      await widget.authService.logout();
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  Future<void> _confirmClearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear conversation history?'),
        content: const Text(
          'This removes all saved Voice Conversation and AI Practice chat transcripts from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.repository.clearConversationHistory();
      _toast('Conversation history cleared.');
    }
  }

  String _rateLabel(double rate) {
    if (rate <= 0.36) return 'Slow & Clear';
    if (rate <= 0.52) return 'Natural';
    return 'Faster';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.authService,
        widget.repository,
        widget.ttsController,
      ]),
      builder: (context, _) {
        final theme = Theme.of(context);
        final semantic = context.semanticColors;
        final user = widget.authService.currentUser ?? AuthService.guestUser;
        final rate = widget.repository.state.speechRate;
        final progress = widget.repository.state;

        return Scaffold(
          appBar: AppBar(title: const Text('Profile & Settings')),
          body: DecoratedBox(
            decoration: BoxDecoration(gradient: semantic.pageBackgroundGradient),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                GradientHeroBanner(
                  gradient: semantic.heroGradient,
                  padding: const EdgeInsets.all(22),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: const Color(0xFFF3DEC9),
                        foregroundColor: const Color(0xFF2D160B),
                        child: Text(
                          user.initials,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.isGuest ? 'Offline Guest Session' : user.email,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.82),
                              ),
                            ),
                            const SizedBox(height: 8),
                            HeroBadgePill(
                              icon: Icons.verified_user_outlined,
                              label: user.isGuest
                                  ? 'GUEST MODE'
                                  : 'LOCAL ACCOUNT',
                            ),
                          ],
                        ),
                      ),
                      if (!user.isGuest)
                        IconButton(
                          tooltip: 'Edit profile name',
                          onPressed: _editName,
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PremiumSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Appearance',
                        subtitle: 'Milk Chocolate (Light) & Dark Chocolate (Dark)',
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('System'),
                              icon: Icon(Icons.brightness_auto_outlined, size: 17),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Milk'),
                              icon: Icon(Icons.light_mode_outlined, size: 17),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode_outlined, size: 17),
                            ),
                          ],
                          selected: {widget.themeMode},
                          onSelectionChanged: (selection) {
                            widget.onThemeModeChanged(selection.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PremiumSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AccentIconBadge(
                            icon: Icons.record_voice_over_rounded,
                            color: semantic.royalBlue,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Voice Playback Speed',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  'Applies to Text-to-Speech across the entire app',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          MetaPill(
                            label: _rateLabel(rate),
                            backgroundColor: semantic.infoContainer,
                            foregroundColor: semantic.royalBlue,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Slider(
                        value: rate.clamp(0.25, 0.75),
                        min: 0.25,
                        max: 0.75,
                        divisions: 10,
                        label: '${(rate * 2).toStringAsFixed(1)}x',
                        onChanged: (value) {
                          widget.ttsController.setSpeechRate(value);
                          widget.repository.setSpeechRate(value);
                        },
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () {
                              widget.ttsController.speak(
                                'Welcome to CalloraLang. Let us practice speaking English clearly and confidently.',
                                id: 'settings_voice_test',
                                rate: rate,
                              );
                            },
                            icon: const Icon(Icons.volume_up_rounded, size: 18),
                            label: const Text('Test Voice'),
                          ),
                          const SizedBox(width: 10),
                          if (widget.ttsController.isSpeaking ||
                              widget.ttsController.isLoading)
                            OutlinedButton.icon(
                              onPressed: widget.ttsController.stop,
                              icon: const Icon(Icons.stop_rounded, size: 18),
                              label: const Text('Stop'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PremiumSurfaceCard(
                  accentColor: semantic.violet,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'External API & Engine Status',
                        subtitle: 'Transparency about local vs. cloud features',
                      ),
                      const SizedBox(height: 12),
                      _StatusLine(
                        icon: Icons.volume_up_outlined,
                        label: 'Text-to-Speech (TTS)',
                        status: 'On-device / Browser API (flutter_tts)',
                        color: semantic.teal,
                      ),
                      const SizedBox(height: 10),
                      _StatusLine(
                        icon: Icons.mic_none_rounded,
                        label: 'Speech Recognition (STT)',
                        status: 'Device mic engine (speech_to_text)',
                        color: semantic.teal,
                      ),
                      const SizedBox(height: 10),
                      _StatusLine(
                        icon: Icons.auto_awesome_outlined,
                        label: 'AI Replies & Auth',
                        status:
                            'Built-in offline engine. Cloud LLM & remote auth require an external API key/server.',
                        color: semantic.royalBlue,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PremiumSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Data & Session',
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: AccentIconBadge(
                          icon: Icons.history_rounded,
                          color: semantic.violet,
                          size: 38,
                          iconSize: 19,
                        ),
                        title: const Text('Clear Conversation History'),
                        subtitle: Text(
                          '${progress.conversationSessionsCount} saved voice/AI chats',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        enabled: progress.conversationSessionsCount > 0,
                        onTap: progress.conversationSessionsCount > 0
                            ? _confirmClearHistory
                            : null,
                      ),
                      const Divider(),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey('settings_logout_button'),
                          onPressed: _confirmLogout,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: semantic.coral,
                            side: BorderSide(
                              color: semantic.coral.withValues(alpha: 0.55),
                            ),
                          ),
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: Text(
                            user.isGuest ? 'Exit Guest Mode / Sign In' : 'Sign Out',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.icon,
    required this.label,
    required this.status,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontSize: 13.5,
                    ),
              ),
              Text(
                status,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: semantic.textMuted,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
