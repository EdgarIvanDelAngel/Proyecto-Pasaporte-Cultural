import 'package:flutter/material.dart';

import '../core/date_helper.dart';
import '../data/models/challenge_model.dart';
import 'cultural_badge.dart';

/// Tarjeta reutilizable para mostrar un reto cultural y su avance calculado.
class ChallengeProgressCard extends StatelessWidget {
  final ChallengeProgress item;
  final DateTime? referenceDate;

  const ChallengeProgressCard({
    super.key,
    required this.item,
    this.referenceDate,
  });

  @override
  Widget build(BuildContext context) {
    final now = referenceDate ?? DateTime.now();
    final challenge = item.challenge;
    final status = item.statusLabel(now);
    final isCompleted = item.isCompleted;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    challenge.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? Colors.green.shade50
                        : challenge.isFinished(now)
                        ? Colors.grey.shade200
                        : Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isCompleted
                          ? Colors.green.shade800
                          : challenge.isFinished(now)
                          ? Colors.grey.shade800
                          : Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              challenge.description,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CategoryBadge(category: challenge.category),
                Text(
                  '${DateHelper.formatDate(challenge.startDate)} – ${DateHelper.formatDate(challenge.endDate)}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.grey.shade700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Avance: ${item.progress} / ${item.goal} lugares distintos',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${item.percentage}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isCompleted
                        ? Colors.green.shade700
                        : challenge.category.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: item.ratio,
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isCompleted
                      ? Colors.green.shade600
                      : challenge.category.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
