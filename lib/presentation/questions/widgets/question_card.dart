import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/question.dart';

class QuestionCard extends StatelessWidget {
  final Question question;
  final String? selectedAnswer;
  final bool hasAnswered;
  final ValueChanged<String> onSelectAnswer;
  final VoidCallback onNext;

  const QuestionCard({
    super.key,
    required this.question,
    required this.selectedAnswer,
    required this.hasAnswered,
    required this.onSelectAnswer,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question.questionText,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 24),
        ...question.options.map((option) {
          final isSelected = selectedAnswer == option;
          final isCorrect = option == question.correctAnswer;
          final showResult = hasAnswered;

          Color backgroundColor = AppColors.surface;
          Color borderColor = AppColors.cardBorder;

          if (showResult) {
            if (isCorrect) {
              backgroundColor = AppColors.success.withValues(alpha: 0.1);
              borderColor = AppColors.success;
            } else if (isSelected && !isCorrect) {
              backgroundColor = AppColors.error.withValues(alpha: 0.1);
              borderColor = AppColors.error;
            }
          } else if (isSelected) {
            backgroundColor = AppColors.primary.withValues(alpha: 0.1);
            borderColor = AppColors.primary;
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: hasAnswered
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      onSelectAnswer(option);
                    },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                    width: (isSelected || (showResult && isCorrect)) ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        option,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (showResult && isCorrect)
                      const Icon(Icons.check_circle,
                          color: AppColors.success, size: 24),
                    if (showResult && isSelected && !isCorrect)
                      const Icon(Icons.cancel,
                          color: AppColors.error, size: 24),
                  ],
                ),
              ),
            ),
          );
        }),
        // Excerpt from the text after answering
        if (hasAnswered && question.excerpt != null) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.menu_book_rounded,
                        size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Extrait du texte',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '« ${question.excerpt} »',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                ),
              ],
            ),
          ),
        ],
        const Spacer(),
        if (hasAnswered)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onNext,
              child: const Text('Suivant'),
            ),
          ),
      ],
    );
  }
}
