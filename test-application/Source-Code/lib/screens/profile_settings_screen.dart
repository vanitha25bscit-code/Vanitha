import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

/// User profile, account security, app settings, dark mode, audio controls,
/// and local data management.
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
  late ThemeMode _themeMode;
  bool _clearingHistory = false;
  bool _resettingProgress = false;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.themeMode;
  }

  @override
  void didUpdateWidget(covariant ProfileSettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.themeMode != widget.themeMode &&
        widget.themeMode != _themeMode) {
      _themeMode = widget.themeMode;
    }
  }

  void _toast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1600),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? context.semanticColors.coral : null,
        ),
      );
  }

  void _setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      setState(() => _themeMode = mode);
    }
    widget.onThemeModeChanged(mode);
    widget.repository.setThemeModeName(mode.name);
  }

  Future<void> _setSpeechRate(double value) async {
    await widget.ttsController.setSpeechRate(value);
    widget.repository.setSpeechRate(value);
  }

  Future<void> _resetSpeechRate() async {
    await _setSpeechRate(0.48);
    if (mounted) _toast('Voice speed reset to Natural.');
  }

  Future<void> _testVoice() async {
    await widget.ttsController.speak(
      'Welcome to CalloraLang. Let us practice speaking English clearly and confidently.',
      id: 'settings_voice_test',
      rate: widget.repository.state.speechRate,
    );
    if (!mounted) return;
    if (widget.ttsController.state == TtsPlaybackState.error) {
      _toast(
        widget.ttsController.errorMessage ??
            'Audio playback is unavailable on this device.',
        isError: true,
      );
    }
  }

  Future<void> _editName() async {
    final user = widget.authService.currentUser;
    if (user == null) {
      _toast('Sign in to edit your profile.', isError: true);
      return;
    }
    var nameInput = user.name;
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profile Name'),
        content: Form(
          key: formKey,
          child: TextFormField(
            key: const ValueKey('settings_edit_name_field'),
            initialValue: user.name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            onChanged: (value) => nameInput = value,
            validator: AuthService.validateName,
            onFieldSubmitted: (value) {
              nameInput = value;
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop(true);
              }
            },
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('settings_edit_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('settings_edit_save_button'),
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
      final result = await widget.authService.updateProfileName(nameInput);
      if (mounted) {
        _toast(
          result.message ?? (result.ok ? 'Profile updated.' : 'Update failed.'),
          isError: !result.ok,
        );
      }
    }
  }

  Future<void> _changePassword() async {
    final user = widget.authService.currentUser;
    if (user == null || user.isGuest) return;

    var currentPassword = '';
    var newPassword = '';
    var confirmPassword = '';
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change Password'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const ValueKey('settings_current_password_field'),
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Current Password',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  onChanged: (value) => currentPassword = value,
                  validator: (value) => (value ?? '').isEmpty
                      ? 'Please enter your current password.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('settings_new_password_field'),
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                    prefixIcon: Icon(Icons.lock_reset_rounded),
                  ),
                  onChanged: (value) => newPassword = value,
                  validator: AuthService.validatePassword,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('settings_confirm_password_field'),
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                    prefixIcon: Icon(Icons.check_circle_outline_rounded),
                  ),
                  onChanged: (value) => confirmPassword = value,
                  validator: (value) {
                    if ((value ?? '').isEmpty) {
                      return 'Please confirm your new password.';
                    }
                    if (value != newPassword) {
                      return 'Passwords do not match.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('settings_password_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('settings_password_save_button'),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: const Text('Update Password'),
          ),
        ],
      ),
    );

    if (saved == true) {
      final result = await widget.authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (mounted) {
        _toast(
          result.message ??
              (result.ok ? 'Password changed.' : 'Password update failed.'),
          isError: !result.ok,
        );
      }
    }
    assert(confirmPassword.isEmpty || confirmPassword.isNotEmpty);
  }

  Future<void> _confirmClearHistory() async {
    if (_clearingHistory) return;
    if (widget.repository.state.conversationSessionsCount == 0) {
      _toast('No conversation history to clear.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear conversation history?'),
        content: const Text(
          'This removes all saved Voice Conversation and AI Practice chat transcripts from this device.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('settings_clear_history_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('settings_clear_history_confirm_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _clearingHistory = true);
    try {
      await widget.repository.clearConversationHistory();
      if (!mounted) return;
      if (widget.repository.lastError != null) {
        _toast('Could not clear conversation history.', isError: true);
      } else {
        _toast('Conversation history cleared.');
      }
    } finally {
      if (mounted) setState(() => _clearingHistory = false);
    }
  }

  Future<void> _confirmResetProgress() async {
    if (_resettingProgress) return;
    final semantic = context.semanticColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset learning progress?'),
        content: const Text(
          'This clears completed topics, learned and bookmarked phrases, notes, writing scores, and practice history from this device. Appearance, voice, and daily goal settings are kept.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('settings_reset_progress_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('settings_reset_progress_confirm_button'),
            style: FilledButton.styleFrom(
              backgroundColor: semantic.coral,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _resettingProgress = true);
    try {
      await widget.repository.resetLearnerData();
      if (!mounted) return;
      if (widget.repository.lastError != null) {
        _toast('Could not reset learning progress.', isError: true);
      } else {
        _toast('Learning progress reset. App settings were kept.');
      }
    } finally {
      if (mounted) setState(() => _resettingProgress = false);
    }
  }

  Future<void> _confirmLogout() async {
    if (_signingOut) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out of CalloraLang?'),
        content: const Text(
          'Your local learning progress, vocabulary, and conversation history stay safely stored on this device.',
        ),
        actions: [
          TextButton(
            key: const ValueKey('settings_logout_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('settings_logout_confirm_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _signingOut = true);
    try {
      await widget.ttsController.stop();
      await widget.authService.logout();
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  String _rateLabel(double rate) {
    if (rate <= 0.36) return 'Slow & Clear';
    if (rate <= 0.52) return 'Natural';
    return 'Faster';
  }

  String _goalLabel(String name) {
    return switch (name) {
      'light' => 'Light',
      'focused' => 'Focused',
      _ => 'Regular',
    };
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
        final progress = widget.repository.state;
        final rate = progress.speechRate;
        final tts = widget.ttsController;
        final platformDark =
            MediaQuery.platformBrightnessOf(context) == Brightness.dark;
        final isDark =
            _themeMode == ThemeMode.dark ||
            (_themeMode == ThemeMode.system && platformDark);
        final voiceActive = tts.isSpeaking || tts.isLoading || tts.isPaused;

        return Scaffold(
          appBar: AppBar(title: const Text('Profile & Settings')),
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: semantic.pageBackgroundGradient,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                GradientHeroBanner(
                  gradient: semantic.heroGradient,
                  padding: const EdgeInsets.all(22),
                  child: Row(
                    children: [
                      CircleAvatar(
                        key: const ValueKey('settings_profile_avatar'),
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
                              key: const ValueKey('settings_profile_name'),
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.isGuest
                                  ? 'Offline Guest Session'
                                  : user.email,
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
                      IconButton(
                        key: const ValueKey('settings_edit_profile_icon'),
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

                // Account Details
                PremiumSurfaceCard(
                  key: const ValueKey('settings_account_card'),
                  accentColor: semantic.caramel,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Account Details',
                        subtitle: 'Your local CalloraLang profile',
                      ),
                      const SizedBox(height: 14),
                      _DetailRow(
                        icon: Icons.person_outline_rounded,
                        label: 'Full Name',
                        value: user.name,
                        valueKey: const ValueKey('settings_account_name'),
                        color: semantic.caramel,
                      ),
                      const Divider(height: 20),
                      _DetailRow(
                        icon: Icons.mail_outline_rounded,
                        label: 'Email Address',
                        value: user.isGuest
                            ? 'Not linked (guest session)'
                            : user.email,
                        valueKey: const ValueKey('settings_account_email'),
                        color: semantic.teal,
                      ),
                      const Divider(height: 20),
                      _DetailRow(
                        icon: Icons.verified_user_outlined,
                        label: 'Account Type',
                        value: user.isGuest
                            ? 'Guest mode · saved on this device'
                            : 'Local account · saved on this device',
                        valueKey: const ValueKey('settings_account_type'),
                        color: semantic.milkChocolate,
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          MetaPill(
                            icon: Icons.school_outlined,
                            label:
                                '${progress.completedTopicsCount} topic${progress.completedTopicsCount == 1 ? '' : 's'}',
                          ),
                          MetaPill(
                            icon: Icons.local_fire_department_outlined,
                            label: '${progress.currentStreak()} day streak',
                          ),
                          MetaPill(
                            icon: Icons.style_outlined,
                            label:
                                '${progress.learnedWordsCount} word${progress.learnedWordsCount == 1 ? '' : 's'}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          key: const ValueKey('settings_edit_profile_button'),
                          onPressed: _editName,
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit Profile'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (!user.isGuest)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            key: const ValueKey(
                              'settings_change_password_button',
                            ),
                            onPressed: _changePassword,
                            icon: const Icon(
                              Icons.lock_reset_rounded,
                              size: 18,
                            ),
                            label: const Text('Change Password'),
                          ),
                        )
                      else
                        Text(
                          'Guest profiles can be renamed. Sign in with a local account to set a password.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: semantic.textMuted,
                            height: 1.4,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Appearance
                PremiumSurfaceCard(
                  key: const ValueKey('settings_appearance_card'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Appearance',
                        subtitle:
                            'Milk Chocolate (Light) & Dark Chocolate (Dark)',
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        key: const ValueKey('settings_dark_mode_switch'),
                        contentPadding: EdgeInsets.zero,
                        secondary: AccentIconBadge(
                          icon: Icons.dark_mode_outlined,
                          color: semantic.milkChocolate,
                          size: 38,
                          iconSize: 19,
                        ),
                        title: Text(
                          'Dark Mode',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          isDark
                              ? 'Dark Chocolate theme is active'
                              : 'Milk Chocolate light theme is active',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: semantic.textMuted,
                          ),
                        ),
                        value: isDark,
                        onChanged: (value) => _setThemeMode(
                          value ? ThemeMode.dark : ThemeMode.light,
                        ),
                      ),
                      const Divider(height: 22),
                      Text(
                        'THEME MODE',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: semantic.textMuted,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.65,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          key: const ValueKey('settings_theme_segments'),
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text(
                                'System',
                                key: ValueKey('settings_theme_system_label'),
                              ),
                              icon: Icon(
                                Icons.brightness_auto_outlined,
                                size: 17,
                              ),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text(
                                'Milk',
                                key: ValueKey('settings_theme_light_label'),
                              ),
                              icon: Icon(Icons.light_mode_outlined, size: 17),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text(
                                'Dark',
                                key: ValueKey('settings_theme_dark_label'),
                              ),
                              icon: Icon(Icons.dark_mode_outlined, size: 17),
                            ),
                          ],
                          selected: {_themeMode},
                          onSelectionChanged: (selection) =>
                              _setThemeMode(selection.first),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Daily Goal
                PremiumSurfaceCard(
                  key: const ValueKey('settings_daily_goal_card'),
                  accentColor: semantic.teal,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Daily Goal',
                        subtitle: 'Targets shown on your Home dashboard',
                        accentColor: semantic.teal,
                        trailing: MetaPill(
                          label: _goalLabel(progress.dailyGoalName),
                          backgroundColor: semantic.successContainer,
                          foregroundColor: semantic.teal,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<String>(
                          key: const ValueKey('settings_daily_goal_segments'),
                          segments: const [
                            ButtonSegment(
                              value: 'light',
                              label: Text(
                                'Light',
                                key: ValueKey('settings_goal_light_label'),
                              ),
                            ),
                            ButtonSegment(
                              value: 'regular',
                              label: Text(
                                'Regular',
                                key: ValueKey('settings_goal_regular_label'),
                              ),
                            ),
                            ButtonSegment(
                              value: 'focused',
                              label: Text(
                                'Focused',
                                key: ValueKey('settings_goal_focused_label'),
                              ),
                            ),
                          ],
                          selected: {progress.dailyGoalName},
                          onSelectionChanged: (selection) =>
                              _setDailyGoal(selection.first),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${progress.dailyTopicGoal} '
                        'topic${progress.dailyTopicGoal == 1 ? '' : 's'} · '
                        '${progress.dailyWordGoal} new words · '
                        '${progress.dailySpeakingGoal} speaking '
                        'drill${progress.dailySpeakingGoal == 1 ? '' : 's'} per day',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.textMuted,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Voice Playback
                PremiumSurfaceCard(
                  key: const ValueKey('settings_voice_card'),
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
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: semantic.textMuted,
                                  ),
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
                        key: const ValueKey('settings_speech_rate_slider'),
                        value: rate.clamp(0.25, 0.75),
                        min: 0.25,
                        max: 0.75,
                        divisions: 10,
                        label: '${(rate * 2).toStringAsFixed(1)}x',
                        onChanged: _setSpeechRate,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilledButton.tonalIcon(
                            key: const ValueKey('settings_test_voice_button'),
                            onPressed: _testVoice,
                            icon: const Icon(Icons.volume_up_rounded, size: 18),
                            label: const Text('Test Voice'),
                          ),
                          if (voiceActive)
                            OutlinedButton.icon(
                              key: const ValueKey('settings_stop_voice_button'),
                              onPressed: tts.stop,
                              icon: const Icon(Icons.stop_rounded, size: 18),
                              label: const Text('Stop'),
                            ),
                          TextButton.icon(
                            key: const ValueKey('settings_voice_reset_button'),
                            onPressed: _resetSpeechRate,
                            icon: const Icon(
                              Icons.restart_alt_rounded,
                              size: 18,
                            ),
                            label: const Text('Natural Speed'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Data & Session
                PremiumSurfaceCard(
                  key: const ValueKey('settings_data_card'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Data & Session',
                        subtitle: 'Stored privately on this device',
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        key: const ValueKey('settings_clear_history_tile'),
                        contentPadding: EdgeInsets.zero,
                        leading: AccentIconBadge(
                          icon: Icons.history_rounded,
                          color: semantic.violet,
                          size: 38,
                          iconSize: 19,
                        ),
                        title: const Text('Clear Conversation History'),
                        subtitle: Text(
                          '${progress.conversationSessionsCount} saved voice/AI chat${progress.conversationSessionsCount == 1 ? '' : 's'}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _clearingHistory ? null : _confirmClearHistory,
                      ),
                      const Divider(height: 18),
                      ListTile(
                        key: const ValueKey('settings_reset_progress_tile'),
                        contentPadding: EdgeInsets.zero,
                        leading: AccentIconBadge(
                          icon: Icons.restart_alt_rounded,
                          color: semantic.coral,
                          size: 38,
                          iconSize: 19,
                        ),
                        title: const Text('Reset Learning Progress'),
                        subtitle: const Text(
                          'Clear topics, words, phrases, notes & practice records',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _resettingProgress
                            ? null
                            : _confirmResetProgress,
                      ),
                      const Divider(height: 18),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey('settings_logout_button'),
                          onPressed: _signingOut ? null : _confirmLogout,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: semantic.coral,
                            side: BorderSide(
                              color: semantic.coral.withValues(alpha: 0.55),
                            ),
                          ),
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: Text(
                            user.isGuest
                                ? 'Exit Guest Mode / Sign In'
                                : 'Sign Out',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // App & engine information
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
                        status: 'Built-in offline engine. Cloud LLM & remote auth require an external API key/server.',
                        color: semantic.royalBlue,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 12),
                      const SizedBox(height: 10),
                      Text(
                        'CalloraLang v1.0.0 · Offline-first English practice',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.textMuted,
                          fontWeight: FontWeight.w600,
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

  Future<void> _setDailyGoal(String name) async {
    await widget.repository.setDailyGoalName(name);
    if (!mounted) return;
    if (widget.repository.lastError != null) {
      _toast('Could not update daily goal.', isError: true);
    } else {
      _toast('Daily goal set to ${_goalLabel(name)}.');
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.valueKey,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AccentIconBadge(
          icon: icon,
          color: color,
          size: 36,
          iconSize: 18,
          borderRadius: 11,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: semantic.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                key: valueKey,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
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
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontSize: 13.5),
              ),
              Text(
                status,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: semantic.textMuted, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
