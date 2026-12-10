import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_env.dart';
import '../../core/theme/app_theme.dart';
import '../providers/app_providers.dart';

class _ChatMessage {
  final bool isUser;
  final String text;
  final String? cardTitle;

  const _ChatMessage({required this.isUser, required this.text, this.cardTitle});
}

class AiCoachScreen extends ConsumerStatefulWidget {
  const AiCoachScreen({super.key});

  @override
  ConsumerState<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends ConsumerState<AiCoachScreen> {
  final _ctrl = TextEditingController();
  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      isUser: false,
      text:
          'Hi! I am your FITLIFE 360 Coach. Ask me about today\'s workout, exercise alternatives, or post-workout Indian meals. (General fitness guidance only — not medical advice.)',
    ),
  ];

  static const _suggestions = [
    'Which workout should I do today?',
    'What should I eat after exercise?',
    'Alternatives to Barbell Bench Press at home?',
    'What if I missed my workout?',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send(String prompt) {
    final q = prompt.trim();
    if (q.isEmpty) return;
    _ctrl.clear();

    final state = ref.read(appControllerProvider);
    final lower = q.toLowerCase();
    String reply;
    String? card;

    if (lower.contains('pain') || lower.contains('dizzy') || lower.contains('medicine')) {
      reply =
          'Safety first: I cannot diagnose medical conditions or prescribe medicines/supplements. Please pause intense exercise and consult a qualified doctor.';
    } else if (lower.contains('eat') || lower.contains('meal') || lower.contains('food')) {
      reply =
          'A balanced post-workout Indian meal pairs protein and complex carbs — for example: 2 whole wheat rotis + 1 katori moong dal + 100g paneer or grilled chicken + salad. Nutrition figures in our tracker are standard reference estimates.';
      card = 'Indian Nutrition Tip';
    } else if (lower.contains('alternative') || lower.contains('bench')) {
      reply =
          'If you are training at home without a barbell, swap Barbell Bench Press with Push-Ups (3×10-15) or Decline Push-Ups. Focus on controlled tempo!';
      card = 'Exercise Swap Card';
    } else if (lower.contains('miss')) {
      reply =
          'No problem at all! Consistency over weeks matters more than perfection. Try a 15-minute beginner bodyweight catch-up today instead of skipping the whole week.';
      card = 'Adaptive Catch-Up Plan';
    } else {
      reply =
          'Based on your active ${state.activeEnvironment.name.toUpperCase()} mode, I recommend 3-4 foundational movements with 45-60s rest. ${AppEnv.isSupabaseConfigured ? "" : "(Local rule-based coach active; connect Supabase Edge Function /ai-coach for live LLM responses.)"}';
      card = 'Today\'s Recommendation';
    }

    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: q));
      _messages.add(_ChatMessage(isUser: false, text: reply, cardTitle: card));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Personal Fitness Coach')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.secondaryBg,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: const Text(
              'Safety Notice: AI Coach does not diagnose medical conditions, prescribe medicines, or recommend extreme calorie deficits.',
              style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: _suggestions
                  .map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(label: Text(s), onPressed: () => _send(s)),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _messages.length,
              itemBuilder: (_, idx) {
                final m = _messages[idx];
                return Align(
                  alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 320),
                    decoration: BoxDecoration(
                      color: m.isUser ? AppColors.primaryAccent : AppColors.secondaryBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (m.cardTitle != null) ...[
                          Text(
                            m.cardTitle!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.highlight,
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(m.text, style: const TextStyle(fontSize: 13.5)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      onSubmitted: _send,
                      decoration: const InputDecoration(
                        hintText: 'Ask your AI trainer...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () => _send(_ctrl.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
