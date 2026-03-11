import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/features/checkin/checkin_screen.dart';
import 'package:intl/intl.dart';

class EventDetailScreen extends StatefulWidget {
  final dynamic event;
  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _isEnrolling = false;
  bool _isEnrolled = false;
  bool _isEventEnded = false;
  bool _isCheckedInToday = false;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    // Check if event ended
    try {
      final now = DateTime.now();
      final endDate = DateTime.parse(widget.event['end_date']);
      // Assuming end_date includes time or event ends at end of day
      // Simple check against end_date provided (YYYY-MM-DD usually)
      // A better check would use full datetime from backend
      
      // Let's also check time if available, but for now date comparison
      if (now.isAfter(endDate.add(const Duration(days: 1)))) {
        setState(() => _isEventEnded = true);
      }
    } catch (_) {}

    // Check registration status
    try {
      final response = await ApiClient().getRegistrations();
      final registrations = response.data as List;
      if (mounted) {
        setState(() {
          _isEnrolled = registrations.any((r) => r['event'] == widget.event['id']);
        });
        
        // If enrolled, check if checked in today
        if (_isEnrolled) {
          try {
             final statsRes = await ApiClient().getStats(widget.event['id']);
             if (mounted && statsRes.data != null && statsRes.data['checked_in_today'] == true) {
               setState(() => _isCheckedInToday = true);
             }
          } catch (_) {}
        }
      }
    } catch (e) {
      // Ignore
    }
  }

  Future<void> _enrollEvent() async {
    setState(() => _isEnrolling = true);
    try {
      await ApiClient().enrollEvent(widget.event['id']);
      setState(() {
        _isEnrolled = true;
        _isEnrolling = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Successfully enrolled!'),
            backgroundColor: AppTheme.accent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      setState(() => _isEnrolling = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to enroll. You may already be registered.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  String _formatTime(String timeStr) {
    try {
      final time = TimeOfDay(
        hour: int.parse(timeStr.split(':')[0]),
        minute: int.parse(timeStr.split(':')[1]),
      );
      return time.format(context);
    } catch (_) {
      return timeStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final event = widget.event;
    final isInternship = event['event_type'] == 'INTERNSHIP';
    final accentColor = isInternship ? AppTheme.accent : AppTheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // Premium Header
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accentColor.withOpacity(0.15),
                      accentColor.withOpacity(0.05),
                      AppTheme.background,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Decorative circles
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accentColor.withOpacity(0.08),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -20,
                      bottom: 40,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accentColor.withOpacity(0.06),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 100, 28, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              event['event_type'] ?? 'WORKSHOP',
                              style: TextStyle(
                                color: accentColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            event['title'] ?? 'Event',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                              fontSize: 28,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Info Row
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoChip(
                          context,
                          icon: Icons.calendar_today_rounded,
                          label: 'Date',
                          value: _formatDate(event['start_date']),
                          color: accentColor,
                        ),
                        Container(width: 1, height: 40, color: AppTheme.separator),
                        _buildInfoChip(
                          context,
                          icon: Icons.schedule_rounded,
                          label: 'Check-in',
                          value: '${_formatTime(event['checkin_start'])} - ${_formatTime(event['checkin_end'])}',
                          color: accentColor,
                        ),
                        Container(width: 1, height: 40, color: AppTheme.separator),
                        _buildInfoChip(
                          context,
                          icon: Icons.people_rounded,
                          label: 'Seats',
                          value: '${event['max_participants']}',
                          color: accentColor,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),

                  const SizedBox(height: 28),

                  // Description Section
                  _buildSectionTitle(context, 'DESCRIPTION'),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      event['description'] ?? 'No description provided.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                        color: AppTheme.textBody.withOpacity(0.8),
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 28),

                  // Verification Details
                  _buildSectionTitle(context, 'VERIFICATION'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow(
                          Icons.my_location_rounded,
                          'Geo-fence Radius',
                          '${event['radius']}m',
                          accentColor,
                        ),
                        const Divider(height: 24),
                        _buildDetailRow(
                          Icons.qr_code_2_rounded,
                          'Verification Mode',
                          event['verification_mode'] ?? 'BOTH',
                          accentColor,
                        ),
                        const Divider(height: 24),
                        _buildDetailRow(
                          Icons.timer_rounded,
                          'Grace Time',
                          '${event['grace_time']} min',
                          accentColor,
                        ),
                        if (isInternship) ...[
                          const Divider(height: 24),
                          _buildDetailRow(
                            Icons.calendar_month_rounded,
                            'Min. Attendance',
                            '${event['min_attendance_days']} days',
                            accentColor,
                          ),
                        ],
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 28),

                  // Location
                  _buildSectionTitle(context, 'LOCATION'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.location_on_rounded, color: accentColor),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Event Coordinates',
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Lat: ${event['latitude']}, Lon: ${event['longitude']}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppTheme.textBody.withOpacity(0.6),
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 500.ms),

                  const SizedBox(height: 40),

                  // Action Buttons
                  if (_isEventEnded)
                     Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.event_busy_rounded, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            'Event Ended',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 600.ms)
                  else if (_isCheckedInToday)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.green.withOpacity(0.5)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_rounded, color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'Checked In Today',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 600.ms).scale()
                  else if (_isEnrolled)
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(colors: [accentColor, accentColor.withOpacity(0.8)]),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => CheckInScreen(event: event)),
                          );
                          if (result == true) {
                            setState(() => _isCheckedInToday = true);
                          }
                        },
                        icon: const Icon(Icons.verified_rounded),
                        label: const Text('Check In Now', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ).animate().fadeIn(delay: 600.ms).scale()
                  else
                    _isEnrolling
                        ? const Center(child: CircularProgressIndicator())
                        : Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: AppTheme.primaryGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primary.withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: _enrollEvent,
                              icon: const Icon(Icons.how_to_reg_rounded),
                              label: const Text('Enroll in Event', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                            ),
                          ).animate().fadeIn(delay: 600.ms).scale(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: AppTheme.textBody.withOpacity(0.5),
        letterSpacing: 2.0,
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Flexible(
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: AppTheme.textBody.withOpacity(0.5), fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textHeading),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: TextStyle(color: AppTheme.textBody.withOpacity(0.7))),
        ),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textHeading),
        ),
      ],
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, y').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
