import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/theme.dart';

class EventFraudScreen extends StatefulWidget {
  final int eventId;
  const EventFraudScreen({super.key, required this.eventId});

  @override
  State<EventFraudScreen> createState() => _EventFraudScreenState();
}

class _EventFraudScreenState extends State<EventFraudScreen> {
  bool _isLoading = true;
  List<dynamic> _alerts = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final response = await ApiClient().getFraudAlerts(widget.eventId);
      setState(() {
        _alerts = response.data['suspicious_users'];
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load fraud alerts')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Fraud Detection', style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: AppTheme.background,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _alerts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.security_rounded, size: 60, color: Colors.green),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'No suspicious activity detected',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppTheme.textBody.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn()
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _alerts.length,
                  itemBuilder: (context, index) {
                    final alert = _alerts[index];
                    final severity = alert['severity'];
                    final color = severity == 'CRITICAL'
                        ? Colors.red
                        : severity == 'HIGH'
                            ? Colors.orange
                            : Colors.amber;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: color.withOpacity(0.3)),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.05),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.warning_rounded, color: color, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'SEVERITY: $severity',
                                      style: TextStyle(
                                        color: color,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 10,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      alert['user'] ?? 'Unknown',
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  alert['reason'] ?? '',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.textBody.withOpacity(0.8),
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: Duration(milliseconds: 100 * index)).slideX(begin: 0.05, end: 0);
                  },
                ),
    );
  }
}
