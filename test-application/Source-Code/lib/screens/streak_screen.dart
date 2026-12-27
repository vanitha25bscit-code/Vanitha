import 'package:material_ui/material_ui.dart';

import '../models/progress_models.dart';
import '../services/progress_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';

/// Daily study streak dashboard with a rolling week strip and 4-week calendar.
class StreakScreen extends StatelessWidget {
  const StreakScreen({
    super.key,
    required this.repository,
    this.now,
  });

  final ProgressRepository repository;
  final DateTime? now;

  static const _weekdayLabels = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final theme = Theme.of(context);
        final semantic = context.semanticColors;
        final progress = repository.state;
        final today = now ?? DateTime.now();
        final current = progress.currentStreak(today: today);
        final longest = progress.longestStreak;
        final studiedToday = progress.studiedOn(today);
        final todayUtc = DateTime.utc(today.year, today.month, today.day);

        final lastSeven = List<DateTime>.generate(
          7,
          (index) => todayUtc.subtract(Duration(days: 6 - index)),
        );
        final lastFourWeeks = List<DateTime>.generate(
          28,
          (index) => todayUtc.subtract(Duration(days: 27 - index)),
        );
        final activeThisWeek = lastSeven
            .where((day) => progress.studiedOn(day))
            .length;
        final activeInFourWeeks = lastFourWeeks
            .where((day) => progress.studiedOn(day))
            .length;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            title: const Text('Study Streak'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              GradientHeroBanner(
                gradient: semantic.heroGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HeroBadgePill(
                      icon: Icons.local_fire_department_rounded,
                      label: 'DAILY STUDY STREAK',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$current day${current == 1 ? '' : 's'} in a row',
                                key: const ValueKey('streak_current_count'),
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  height: 1.15,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                current == 0
                                    ? 'Complete one lesson, quiz, flashcard, or writing task today to start your streak.'
                                    : studiedToday
                                        ? 'Today is logged. Keep the habit going tomorrow!'
                                        : 'Study today to keep your streak alive.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.87),
                                  height: 1.46,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.24),
                            ),
                          ),
                          child: const Icon(
                            Icons.local_fire_department_rounded,
                            color: Color(0xFFF7E8D8),
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        HeroBadgePill(
                          icon: Icons.bolt_rounded,
                          label: 'CURRENT $current DAYS',
                        ),
                        HeroBadgePill(
                          icon: Icons.emoji_events_outlined,
                          label: 'LONGEST $longest DAYS',
                        ),
                        HeroBadgePill(
                          icon: Icons.calendar_today_rounded,
                          label: '${progress.studyDates.length} TOTAL DAYS',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              SectionHeader(
                title: 'Last 7 Days',
                subtitle: '$activeThisWeek of 7 days studied',
                accentColor: semantic.caramel,
              ),
              const SizedBox(height: 12),
              PremiumSurfaceCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                child: Row(
                  children: [
                    for (final day in lastSeven)
                      Expanded(
                        child: _DayCircle(
                          day: day,
                          label: _weekdayLabels[day.weekday - 1],
                          studied: progress.studiedOn(day),
                          isToday: UserProgress.dateKey(day) ==
                              UserProgress.dateKey(today),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              SectionHeader(
                title: 'Last 4 Weeks',
                subtitle: '$activeInFourWeeks of 28 days studied',
                accentColor: semantic.teal,
              ),
              const SizedBox(height: 12),
              PremiumSurfaceCard(
                padding: const EdgeInsets.all(14),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: lastFourWeeks.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    crossAxisSpacing: 7,
                    mainAxisSpacing: 7,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    final day = lastFourWeeks[index];
                    final studied = progress.studiedOn(day);
                    final isToday = UserProgress.dateKey(day) ==
                        UserProgress.dateKey(today);
                    final tileColor = studied
                        ? semantic.teal
                        : semantic.subtleSurface;
                    final foreground =
                        studied ? Colors.white : semantic.textMuted;
                    return Container(
                      key: ValueKey(
                        'streak_day_${UserProgress.dateKey(day)}',
                      ),
                      decoration: BoxDecoration(
                        color: tileColor,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: isToday
                              ? semantic.caramel
                              : semantic.cardBorder,
                          width: isToday ? 1.6 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: studied
                          ? Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: foreground,
                            )
                          : Text(
                              '${day.day}',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: foreground,
                              ),
                            ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),

              PremiumSurfaceCard(
                accentColor: studiedToday ? semantic.teal : semantic.caramel,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    AccentIconBadge(
                      icon: studiedToday
                          ? Icons.check_circle_rounded
                          : Icons.today_outlined,
                      color: studiedToday ? semantic.teal : semantic.caramel,
                      backgroundColor: studiedToday
                          ? semantic.successContainer
                          : semantic.violetContainer,
                      size: 46,
                      iconSize: 23,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            studiedToday
                                ? 'Today\'s study is logged'
                                : 'No study activity logged today yet',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            studiedToday
                                ? 'Great work! Every lesson, quiz, flashcard review, or writing check counts toward your streak.'
                                : 'Open any topic, quiz, flashcard deck, or writing task. Your streak updates automatically when you learn or practice.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: semantic.textMuted,
                              height: 1.42,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              SectionHeader(
                title: 'How Streaks Work',
                subtitle: 'Small daily steps build real English confidence',
                accentColor: semantic.milkChocolate,
              ),
              const SizedBox(height: 12),
              const PremiumSurfaceCard(
                padding: EdgeInsets.all(18),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.auto_awesome_rounded,
                      text: 'Any learning action logs the day: completing a topic, practicing phrases, learning words, reviewing flashcards, saving notes, or checking writing.',
                    ),
                    SizedBox(height: 14),
                    _InfoRow(
                      icon: Icons.local_fire_department_outlined,
                      text: 'Your current streak counts consecutive days ending today or yesterday so you do not lose it before the day is over.',
                    ),
                    SizedBox(height: 14),
                    _InfoRow(
                      icon: Icons.offline_pin_rounded,
                      text: 'Streak dates are stored locally on this device with your other offline progress.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DayCircle extends StatelessWidget {
  const _DayCircle({
    required this.day,
    required this.label,
    required this.studied,
    required this.isToday,
  });

  final DateTime day;
  final String label;
  final bool studied;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isToday ? semantic.caramel : semantic.textMuted,
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          key: ValueKey('streak_week_${UserProgress.dateKey(day)}'),
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: studied ? semantic.teal : semantic.subtleSurface,
            shape: BoxShape.circle,
            border: Border.all(
              color: isToday ? semantic.caramel : semantic.cardBorder,
              width: isToday ? 1.8 : 1,
            ),
          ),
          child: Icon(
            studied ? Icons.check_rounded : Icons.remove_rounded,
            size: 17,
            color: studied ? Colors.white : semantic.textMuted,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${day.day}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: semantic.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: semantic.caramel),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: semantic.textMuted,
              height: 1.44,
            ),
          ),
        ),
      ],
    );
  }
}
