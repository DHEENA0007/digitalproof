import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/features/attendance/attendance_history_screen.dart';
import 'package:frontend/features/attendance/internship_stats_widget.dart';
import 'package:frontend/features/certificates/certificate_screen.dart';
import 'package:frontend/features/certificates/public_verify_screen.dart';
import 'package:frontend/features/checkin/checkin_screen.dart';
import 'package:frontend/features/event_detail/event_detail_screen.dart';
import 'package:frontend/features/profile/profile_screen.dart';
import 'package:frontend/providers/auth_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<dynamic> _events = [];
  List<dynamic> _myRegistrations = [];
  bool _isLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Fetch user details once on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authProvider.notifier).fetchUser();
    });
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final eventsRes = await ApiClient().getEvents();
      final regRes = await ApiClient().getRegistrations();
      if (mounted) {
        setState(() {
          _events = eventsRes.data;
          _myRegistrations = regRes.data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool _isRegistered(int eventId) {
    return _myRegistrations.any((r) => r['event'] == eventId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeView(),
          const AttendanceHistoryScreen(),
          const PublicVerifyScreen(),
          const CertificateScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _buildGlassNavigationBar(),
    );
  }

  Widget _buildGlassNavigationBar() {
    return Container(
      height: 90,
      margin: const EdgeInsets.only(bottom: 24, left: 20, right: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: AppTheme.textBody.withOpacity(0.35),
          showUnselectedLabels: false,
          showSelectedLabels: true,
          selectedFontSize: 10,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), label: 'History'),
            BottomNavigationBarItem(icon: Icon(Icons.qr_code_2_rounded), label: 'Verify'),
            BottomNavigationBarItem(icon: Icon(Icons.verified_rounded), label: 'Certs'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeView() {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        toolbarHeight: 80,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user?.firstName ?? 'User'}',
              style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.textBody.withOpacity(0.6)),
            ),
            Text('Digital Proof', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.textHeading),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchData,
              child: ListView(
                padding: const EdgeInsets.only(top: 16, bottom: 120),
                children: [
                  // Quick Stats
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        _buildQuickStat(
                          icon: Icons.event_available_rounded,
                          label: 'Events',
                          value: '${_events.length}',
                          color: AppTheme.primary,
                        ),
                        const SizedBox(width: 12),
                        _buildQuickStat(
                          icon: Icons.how_to_reg_rounded,
                          label: 'Enrolled',
                          value: '${_myRegistrations.length}',
                          color: AppTheme.accent,
                        ),
                        const SizedBox(width: 12),
                        _buildQuickStat(
                          icon: Icons.verified_rounded,
                          label: 'Certificates',
                          value: '-', // Could fetch cert count if needed
                          color: const Color(0xFF7C3AED),
                        ),
                      ],
                    ),
                  ).animate().fadeIn().slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 32),

                  // My Registered Events
                  if (_myRegistrations.isNotEmpty) ...[
                    _buildSectionHeader('MY EVENTS'),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 160,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _myRegistrations.length,
                        itemBuilder: (context, index) {
                          final reg = _myRegistrations[index];
                          final event = _events.firstWhere(
                            (e) => e['id'] == reg['event'],
                            orElse: () => null,
                          );
                          if (event == null) return const SizedBox.shrink();
                          return _buildMyEventCard(event, reg);
                        },
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],

                  // Browse Events
                  _buildSectionHeader('BROWSE EVENTS'),
                  const SizedBox(height: 12),
                  if (_events.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(Icons.event_busy_rounded, size: 48, color: AppTheme.textBody.withOpacity(0.2)),
                          const SizedBox(height: 12),
                          Text(
                            'No events available',
                            style: TextStyle(color: AppTheme.textBody.withOpacity(0.5)),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _events.length,
                      itemBuilder: (context, index) {
                        final event = _events[index];
                        return _buildModernEventItem(event, index).animate().fadeIn(
                          delay: Duration(milliseconds: 100 * index),
                        ).slideX(begin: 0.05, end: 0);
                      },
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildQuickStat({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10, color: AppTheme.textBody.withOpacity(0.5), fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppTheme.textBody.withOpacity(0.5),
          fontWeight: FontWeight.w800,
          letterSpacing: 2.0,
        ),
      ),
    );
  }

  Widget _buildMyEventCard(dynamic event, dynamic registration) {
    final isInternship = event['event_type'] == 'INTERNSHIP';
    final color = isInternship ? AppTheme.accent : AppTheme.primary;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CheckInScreen(event: event)),
        );
      },
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isInternship ? Icons.workspace_premium_rounded : Icons.event_available_rounded,
                  color: color,
                  size: 24,
                ),
                const SizedBox(height: 12),
                Text(
                  event['title'] ?? '',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppTheme.textHeading),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.touch_app_rounded, size: 14, color: color),
                const SizedBox(width: 4),
                Text(
                  'Check In',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernEventItem(dynamic event, int index) {
    final theme = Theme.of(context);
    final isInternship = event['event_type'] == 'INTERNSHIP';
    final color = isInternship ? AppTheme.accent : AppTheme.primary;
    final isRegistered = _isRegistered(event['id']);

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => EventDetailScreen(event: event)),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isInternship ? Icons.workspace_premium_rounded : Icons.event_available_rounded,
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event['title'], style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(
                        '${event['start_date']} · ${event['checkin_start']} - ${event['checkin_end']}',
                        style: theme.textTheme.bodySmall?.copyWith(color: AppTheme.textBody.withOpacity(0.5)),
                      ),
                    ],
                  ),
                ),
                if (isRegistered)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Enrolled',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppTheme.accent),
                    ),
                  )
                else
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
              ],
            ),
            if (isInternship && isRegistered) ...[
              const SizedBox(height: 20),
              InternshipStatsWidget(eventId: event['id']),
            ],
          ],
        ),
      ),
    );
  }
}
