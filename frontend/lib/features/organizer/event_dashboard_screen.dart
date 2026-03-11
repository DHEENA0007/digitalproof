import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/features/organizer/event_fraud_screen.dart';

class EventDashboardScreen extends StatefulWidget {
  final dynamic event;
  const EventDashboardScreen({super.key, required this.event});

  @override
  State<EventDashboardScreen> createState() => _EventDashboardScreenState();
}

class _EventDashboardScreenState extends State<EventDashboardScreen> {
  String? _currentCode;
  bool _isRotating = false;
  List<dynamic> _registrations = [];
  bool _isLoading = true;
  Timer? _codeTimer;
  int _autoRotateSeconds = 0;
  Timer? _dataRefreshTimer;

  @override
  void initState() {
    super.initState();
    _currentCode = widget.event['dynamic_code'];
    _fetchRegistrations();
    // Periodically refresh data to keep code up to date
    _dataRefreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _fetchLatestEventData();
    });
  }

  @override
  void dispose() {
    _codeTimer?.cancel();
    _dataRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchLatestEventData() async {
    try {
      final response = await ApiClient().getEventDetail(widget.event['id']);
      if (mounted) {
        setState(() {
          _currentCode = response.data['dynamic_code'];
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchRegistrations() async {
    try {
      final response = await ApiClient().getRegistrations();
      if (mounted) {
        setState(() {
          _registrations = (response.data as List)
              .where((r) => r['event'] == widget.event['id'])
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _rotateCode() async {
    setState(() => _isRotating = true);
    try {
      final response = await ApiClient().rotateCode(widget.event['id']);
      setState(() {
        _currentCode = response.data['code'];
        _isRotating = false;
        _autoRotateSeconds = 900; // 15 minutes
      });

      // Start countdown timer
      _codeTimer?.cancel();
      _codeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_autoRotateSeconds > 0) {
          if (mounted) setState(() => _autoRotateSeconds--);
        } else {
          timer.cancel();
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isRotating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to rotate code')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final event = widget.event;
    final isInternship = event['event_type'] == 'INTERNSHIP';
    final color = isInternship ? AppTheme.accent : AppTheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(event['title'] ?? 'Event', style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EventFraudScreen(eventId: event['id']),
                ),
              );
            },
            icon: Stack(
              children: [
                const Icon(Icons.security_rounded, color: Colors.redAccent),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            tooltip: 'Fraud Detection',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dynamic Code Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withOpacity(0.1),
                    color.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: color.withOpacity(0.15)),
              ),
              child: Column(
                children: [
                  Text(
                    'DYNAMIC EVENT CODE',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      if (_currentCode != null) {
                        Clipboard.setData(ClipboardData(text: _currentCode!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Code copied!'),
                            backgroundColor: color,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        _currentCode ?? '------',
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 12,
                          color: color,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ).animate().fadeIn().scale(),
                  if (_autoRotateSeconds > 0) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Expires in ${_autoRotateSeconds ~/ 60}:${(_autoRotateSeconds % 60).toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: 12,
                        color: color.withOpacity(0.7),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _isRotating
                      ? const CircularProgressIndicator()
                      : ElevatedButton.icon(
                          onPressed: _rotateCode,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Generate New Code', style: TextStyle(fontWeight: FontWeight.w700)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: color,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          ),
                        ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 28),

            // Stats
            _buildSectionTitle('ATTENDANCE OVERVIEW'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDashStat(
                    'Registered',
                    '${_registrations.length}',
                    Icons.people_rounded,
                    AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDashStat(
                    'Approved',
                    '${_registrations.where((r) => r['status'] == 'APPROVED').length}',
                    Icons.check_circle_rounded,
                    AppTheme.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDashStat(
                    'Pending',
                    '${_registrations.where((r) => r['status'] == 'PENDING').length}',
                    Icons.pending_rounded,
                    Colors.orange,
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 28),

            // Event Info
            _buildSectionTitle('EVENT DETAILS'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildDetailRow(Icons.calendar_today_rounded, 'Dates', '${event['start_date']} — ${event['end_date']}'),
                  const Divider(height: 24),
                  _buildDetailRow(Icons.schedule_rounded, 'Check-in Window', '${event['checkin_start']} - ${event['checkin_end']}'),
                  const Divider(height: 24),
                  _buildDetailRow(Icons.my_location_rounded, 'Radius', '${event['radius']}m'),
                  const Divider(height: 24),
                  _buildDetailRow(Icons.verified_rounded, 'Mode', event['verification_mode'] ?? 'BOTH'),
                  if (isInternship) ...[
                    const Divider(height: 24),
                    _buildDetailRow(Icons.calendar_month_rounded, 'Min Days', '${event['min_attendance_days']}'),
                  ],
                ],
              ),
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 28),

            // Registrants List
            _buildSectionTitle('REGISTRANTS'),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_registrations.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(Icons.person_off_rounded, size: 40, color: AppTheme.textBody.withOpacity(0.2)),
                    const SizedBox(height: 8),
                    Text(
                      'No registrations yet',
                      style: TextStyle(color: AppTheme.textBody.withOpacity(0.5)),
                    ),
                  ],
                ),
              )
            else
              ...List.generate(_registrations.length, (index) {
                final reg = _registrations[index];
                final statusColor = reg['status'] == 'APPROVED'
                    ? AppTheme.accent
                    : reg['status'] == 'REJECTED'
                        ? Colors.red
                        : Colors.orange;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.primary, fontSize: 13),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reg['user_name'] ?? 'User #${reg['user']}',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              reg['registered_at']?.toString().split('T')[0] ?? '',
                              style: TextStyle(fontSize: 12, color: AppTheme.textBody.withOpacity(0.5)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          reg['status'] ?? 'PENDING',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: Duration(milliseconds: 50 * index));
              }),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: AppTheme.textBody.withOpacity(0.5),
        letterSpacing: 2.0,
      ),
    );
  }

  Widget _buildDashStat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textBody.withOpacity(0.5), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: TextStyle(color: AppTheme.textBody.withOpacity(0.7))),
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
