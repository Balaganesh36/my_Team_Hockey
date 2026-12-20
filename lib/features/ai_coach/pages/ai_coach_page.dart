import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/core_widgets.dart';
import '../data/mock_ai_coach_service.dart';
import '../widgets/coach_history_sheet.dart';
import '../widgets/coach_message_bubble.dart';
import '../widgets/coach_typing_indicator.dart';

class AICoachPage extends StatefulWidget {
  const AICoachPage({super.key});

  @override
  State<AICoachPage> createState() => _AICoachPageState();
}

class _AICoachPageState extends State<AICoachPage> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final FocusNode _inputFocusNode = FocusNode();
  bool _isTyping = false;
  bool _inputFocused = false;

  @override
  void initState() {
    super.initState();
    _inputFocusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted && _inputFocused != _inputFocusNode.hasFocus) {
      setState(() => _inputFocused = _inputFocusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _inputFocusNode.removeListener(_onFocusChange);
    _inputFocusNode.dispose();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String raw) async {
    final text = raw.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a hockey question first.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (_isTyping) return;
    AppHaptics.light();
    _inputCtrl.clear();
    FocusScope.of(context).unfocus();

    setState(() => _isTyping = true);
    final appState = AppStateScope.of(context);
    final future = appState.askAICoach(text);
    _scrollToBottom();

    await future;
    if (mounted) {
      setState(() => _isTyping = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollCtrl.hasClients) return;
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent + 180,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final conversation = appState.activeConversation;
    final isEmpty = conversation.messages.isEmpty && !_isTyping;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            // AI Coach Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.accentWhite,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.sports_hockey_rounded,
                      color: AppColors.onAccent,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI Hockey Coach', style: AppTextStyles.titleLarge()),
                        const SizedBox(height: 3),
                        const StatusBadge(
                          label: 'LOCAL DEMO ASSISTANT',
                          color: AppColors.accentWhite,
                          pulsing: false,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Chat history',
                    icon: const Icon(Icons.history_rounded),
                    onPressed: () => showCoachHistorySheet(context),
                  ),
                  IconButton(
                    tooltip: 'New chat',
                    icon: const Icon(
                      Icons.add_comment_outlined,
                      color: AppColors.accentWhite,
                    ),
                    onPressed: () => appState.createNewConversation(),
                  ),
                  if (conversation.messages.isNotEmpty)
                    IconButton(
                      tooltip: 'Clear chat',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.secondaryText,
                      ),
                      onPressed: () => appState.clearActiveConversation(),
                    ),
                ],
              ),
            ),
            const Divider(),

            // Chat Body / Empty Conversation State
            Expanded(
              child: isEmpty
                  ? _EmptyCoachView(onPromptTap: _sendMessage)
                  : ListView.builder(
                      controller: _scrollCtrl,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                      itemCount:
                          conversation.messages.length + (_isTyping ? 1 : 0),
                      itemBuilder: (context, idx) {
                        if (idx >= conversation.messages.length) {
                          return const Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: CoachTypingIndicator(),
                          );
                        }
                        final msg = conversation.messages[idx];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: CoachMessageBubble(
                            message: msg,
                            onFollowUpTap: _sendMessage,
                          )
                              .animate()
                              .fadeIn(
                                duration: 250.ms,
                                curve: Curves.easeOutCubic,
                              )
                              .slideY(
                                begin: 0.03,
                                end: 0,
                                duration: 250.ms,
                                curve: Curves.easeOutCubic,
                              ),
                        );
                      },
                    ),
            ),

            // Message Composer with focus border animation
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: AppColors.secondaryBackground,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _inputFocused
                              ? AppColors.accentWhite
                              : AppColors.border,
                          width: _inputFocused ? 1.4 : 1.0,
                        ),
                      ),
                      child: TextField(
                        controller: _inputCtrl,
                        focusNode: _inputFocusNode,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _sendMessage,
                        style: AppTextStyles.bodyLarge(),
                        decoration: const InputDecoration(
                          hintText:
                              'Ask about hockey skills, tactics, or warm-ups...',
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => _sendMessage(_inputCtrl.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: AppColors.primaryButtonText,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Icon(Icons.arrow_upward_rounded, size: 22),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCoachView extends StatelessWidget {
  final ValueChanged<String> onPromptTap;

  const _EmptyCoachView({required this.onPromptTap});

  @override
  Widget build(BuildContext context) {
    final questions = MockAICoachService.suggestedQuestions;
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      children: [
        DepthLayerCard(
          borderColor: AppColors.border,
          child: Row(
            children: [
              const Hockey3DBallVisual(size: 86),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FIELD HOCKEY\nAI ASSISTANT',
                      style: AppTextStyles.headlineLarge(),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Ask tactical, technical, or conditioning questions. Powered by local mock coaching guides.',
                      style: AppTextStyles.bodySmall(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 280.ms),
        const SizedBox(height: 24),
        Text('SUGGESTED QUESTIONS', style: AppTextStyles.label()),
        const SizedBox(height: 12),
        ...List.generate(questions.length, (idx) {
          final q = questions[idx];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              onTap: () => onPromptTap(q),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    size: 18,
                    color: AppColors.accentWhite,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(q, style: AppTextStyles.titleMedium()),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.mutedText,
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: (idx * 35).ms, duration: 250.ms)
                .slideY(begin: 0.02, end: 0),
          );
        }),
      ],
    );
  }
}
