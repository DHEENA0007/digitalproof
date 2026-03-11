import 'package:flutter/material.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/theme.dart';

class InternshipStatsWidget extends StatefulWidget {
  final int eventId;
  const InternshipStatsWidget({super.key, required this.eventId});

  @override
  State<InternshipStatsWidget> createState() => _InternshipStatsWidgetState();
}

class _InternshipStatsWidgetState extends State<InternshipStatsWidget> {
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    try {
      final response = await ApiClient().getStats(widget.eventId);
      setState(() {
        _stats = response.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const SizedBox(height: 50, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
    if (_stats == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final percentage = (_stats!['percentage'] as num).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'OVERALL PROGRESS',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.textBody.withOpacity(0.4),
                letterSpacing: 1.2,
              ),
            ),
            Text(
              '${percentage.toInt()}%',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Stack(
          children: [
            Container(
              height: 10,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              height: 10,
              width: (MediaQuery.of(context).size.width - 88) * (percentage / 100),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.accent, AppTheme.accent.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(5),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accent.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(
              _stats!['eligible'] ? Icons.verified_rounded : Icons.info_outline_rounded,
              size: 14,
              color: _stats!['eligible'] ? AppTheme.accent : AppTheme.textBody.withOpacity(0.4),
            ),
            const SizedBox(width: 6),
            Text(
              _stats!['eligible'] 
                ? 'Ready to claim certificate' 
                : '${_stats!['required_days'] - _stats!['days_completed']} days to eligibility',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: _stats!['eligible'] ? AppTheme.accent : AppTheme.textBody.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
