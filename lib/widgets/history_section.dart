import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/history_record.dart';

class HistorySection extends StatelessWidget {
  final List<HistoryRecord> history;
  final bool isLoading;

  const HistorySection({
    super.key,
    required this.history,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadiusDirectional.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, color: Colors.orange.shade800),
              const SizedBox(width: 8),
              Text(
                '最近 5 天吃过啥',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsetsDirectional.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else if (history.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(20),
                child: Text(
                  '还没有决策记录',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ),
            )
          else
            ..._buildGroupedHistory(context),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedHistory(BuildContext context) {
    // Group history by date
    final Map<String, List<HistoryRecord>> grouped = {};
    final dateFormat = DateFormat('yyyy-MM-dd');

    for (final record in history) {
      final dateKey = dateFormat.format(record.decidedAt);
      grouped.putIfAbsent(dateKey, () => []).add(record);
    }

    // Sort dates in descending order
    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    final widgets = <Widget>[];
    for (final date in sortedDates) {
      final records = grouped[date]!;
      final displayDate = _formatDisplayDate(date);

      widgets.add(
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 8, bottom: 4),
          child: Text(
            displayDate,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
        ),
      );

      for (final record in records) {
        widgets.add(_buildHistoryItem(context, record));
      }
    }

    return widgets;
  }

  String _formatDisplayDate(String dateStr) {
    final date = DateTime.parse(dateStr);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final recordDate = DateTime(date.year, date.month, date.day);

    if (recordDate == today) {
      return '今天';
    } else if (recordDate == yesterday) {
      return '昨天';
    } else {
      return DateFormat('MM月dd日').format(date);
    }
  }

  Widget _buildHistoryItem(BuildContext context, HistoryRecord record) {
    final timeFormat = DateFormat('HH:mm');

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.orange.shade300,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              record.menuName,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          Text(
            timeFormat.format(record.decidedAt),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}
