import 'package:material_ui/material_ui.dart';

import '../services/progress_repository.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/design_elements.dart';
import 'voice_conversation_screen.dart';

/// Displays saved Voice Conversation & AI Practice chat sessions with resume
/// and delete controls.
class ConversationHistoryScreen extends StatelessWidget {
  const ConversationHistoryScreen({
    super.key,
    required this.repository,
    required this.ttsController,
    this.embedded = false,
  });

  final ProgressRepository repository;
  final TtsController ttsController;
  final bool embedded;

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return iso;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month}/${dt.year} $hh:$mm';
  }

  Widget _buildList(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final theme = Theme.of(context);
        final semantic = context.semanticColors;
        final history = repository.state.conversationHistory;

        if (history.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              PremiumSurfaceCard(
                padding: const EdgeInsets.all(26),
                child: Column(
                  children: [
                    AccentIconBadge(
                      icon: Icons.history_rounded,
                      color: semantic.caramel,
                      size: 54,
                      iconSize: 26,
                      borderRadius: 16,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'No saved conversations yet',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Start a Voice Conversation or AI Practice scenario to automatically save your chat transcript here.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          itemCount: history.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final session = history[index];
            final lastMsg =
                session.messages.isNotEmpty ? session.messages.last.text : '';
            return PremiumSurfaceCard(
              accentColor: semantic.milkChocolate,
              padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => VoiceConversationScreen(
                      repository: repository,
                      ttsController: ttsController,
                      initialSession: session,
                    ),
                  ),
                );
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AccentIconBadge(
                    icon: Icons.forum_outlined,
                    color: semantic.milkChocolate,
                    backgroundColor: semantic.infoContainer,
                    size: 42,
                    iconSize: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${session.userTurnCount} replies · ${_formatDate(session.updatedAtIso)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: semantic.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                        if (lastMsg.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            lastMsg,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete conversation',
                    onPressed: () {
                      repository.deleteConversationSession(session.id);
                    },
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 19,
                      color: semantic.textMuted,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (embedded) return _buildList(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Conversation History')),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: context.semanticColors.pageBackgroundGradient,
        ),
        child: _buildList(context),
      ),
    );
  }
}
