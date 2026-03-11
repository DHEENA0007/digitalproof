import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/features/auth/login_screen.dart';
import 'package:frontend/providers/auth_provider.dart';
import 'package:intl/intl.dart';
import 'dart:ui';

class AdminPortalScreen extends ConsumerStatefulWidget {
  const AdminPortalScreen({super.key});

  @override
  ConsumerState<AdminPortalScreen> createState() => _AdminPortalScreenState();
}

class _AdminPortalScreenState extends ConsumerState<AdminPortalScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiClient _api = ApiClient();
  
  bool _isLoadingPending = true;
  List<dynamic> _pendingOrganizers = [];
  
  bool _isLoadingEvents = true;
  List<dynamic> _allEvents = [];

  bool _isLoadingOrganizers = true;
  List<dynamic> _allOrganizers = [];

  bool _isLoadingParticipants = true;
  List<dynamic> _allParticipants = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _fetchAllData();
  }

  Future<void> _fetchAllData() async {
    await Future.wait([
      _fetchPendingOrganizers(),
      _fetchAllEvents(),
      _fetchAllOrganizers(),
      _fetchAllParticipants(),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchPendingOrganizers() async {
    setState(() => _isLoadingPending = true);
    try {
      final response = await _api.getPendingOrganizers();
      if (mounted) {
        setState(() {
          _pendingOrganizers = response.data;
          _isLoadingPending = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingPending = false);
    }
  }

  Future<void> _fetchAllEvents() async {
    setState(() => _isLoadingEvents = true);
    try {
      final response = await _api.getEvents();
      if (mounted) {
        setState(() {
          _allEvents = (response.data as List);
          _isLoadingEvents = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingEvents = false);
    }
  }

  Future<void> _fetchAllOrganizers() async {
    setState(() => _isLoadingOrganizers = true);
    try {
      final response = await _api.getAllOrganizers();
      if (mounted) {
        setState(() {
          _allOrganizers = (response.data as List);
          _isLoadingOrganizers = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingOrganizers = false);
    }
  }

  Future<void> _fetchAllParticipants() async {
    setState(() => _isLoadingParticipants = true);
    try {
      final response = await _api.getAllParticipants();
      if (mounted) {
        setState(() {
          _allParticipants = (response.data as List);
          _isLoadingParticipants = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingParticipants = false);
    }
  }

  Future<void> _approveOrganizer(int id) async {
    try {
      await _api.approveOrganizer(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Organizer approved successfully'),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _fetchPendingOrganizers();
        _fetchAllOrganizers();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  Future<void> _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Dark slate background
      body: Stack(
        children: [
          // Background Decor
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primary.withOpacity(0.05),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildPremiumHeader(),
                _buildQuickDashboard(),
                _buildModernTabs(),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildApprovalsTab(),
                        _buildEventsTab(),
                        _buildOrganizersTab(),
                        _buildParticipantsTab(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumHeader() {
    final user = ref.read(authProvider).user;
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'HQ OVERWATCH',
                style: TextStyle(
                  color: AppTheme.primary.withOpacity(0.7),
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Admin Console',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: IconButton(
              onPressed: _logout,
              icon: const Icon(Icons.power_settings_new_rounded, color: Colors.redAccent, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickDashboard() {
    return Container(
      height: 100,
      margin: const EdgeInsets.only(bottom: 24),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          _buildStatCard('PENDING', _pendingOrganizers.length.toString(), Colors.orange),
          _buildStatCard('EVENTS', _allEvents.length.toString(), AppTheme.primary),
          _buildStatCard('ORGS', _allOrganizers.length.toString(), Colors.cyan),
          _buildStatCard('USERS', _allParticipants.length.toString(), AppTheme.accent),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildModernTabs() {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 16),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorColor: Colors.transparent,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white38,
        labelPadding: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        tabs: [
          _buildTab('Approvals', 0),
          _buildTab('Events', 1),
          _buildTab('Organizers', 2),
          _buildTab('Users', 3),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isSelected = _tabController.index == index;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.1)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
    );
  }

  Widget _buildApprovalsTab() {
    if (_isLoadingPending) return _buildLoading();
    if (_pendingOrganizers.isEmpty) return _buildEmptyState(Icons.verified_rounded, 'System Clear\nNo pending approvals.');

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _pendingOrganizers.length,
      itemBuilder: (context, index) => _buildOrganizerCard(_pendingOrganizers[index], isPending: true).animate().fadeIn(delay: (100 * index).ms).slideY(begin: 0.1, end: 0),
    );
  }

  Widget _buildEventsTab() {
    if (_isLoadingEvents) return _buildLoading();
    if (_allEvents.isEmpty) return _buildEmptyState(Icons.event_busy_rounded, 'No active events found.');

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _allEvents.length,
      itemBuilder: (context, index) => _buildEventCard(_allEvents[index]).animate().fadeIn(delay: (100 * index).ms).slideY(begin: 0.1, end: 0),
    );
  }

  Widget _buildOrganizersTab() {
    if (_isLoadingOrganizers) return _buildLoading();
    if (_allOrganizers.isEmpty) return _buildEmptyState(Icons.business_center_rounded, 'No registered organizers.');

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _allOrganizers.length,
      itemBuilder: (context, index) => _buildOrganizerCard(_allOrganizers[index], isPending: false).animate().fadeIn(delay: (100 * index).ms).slideY(begin: 0.1, end: 0),
    );
  }

  Widget _buildParticipantsTab() {
    if (_isLoadingParticipants) return _buildLoading();
    if (_allParticipants.isEmpty) return _buildEmptyState(Icons.people_alt_rounded, 'User list is empty.');

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _allParticipants.length,
      itemBuilder: (context, index) => _buildUserCard(_allParticipants[index]).animate().fadeIn(delay: (50 * index).ms).slideY(begin: 0.1, end: 0),
    );
  }

  Widget _buildOrganizerCard(dynamic org, {required bool isPending}) {
    final name = org['organization_name']?.toString() ?? 'U';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'O';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: _buildAvatar(initial, isPending ? Colors.orange : AppTheme.primary),
            title: Text(org['organization_name'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            subtitle: Text(org['full_name'] ?? 'Admin Account', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
            trailing: isPending 
              ? const Icon(Icons.pending_actions_rounded, color: Colors.orange)
              : const Icon(Icons.verified_user_rounded, color: AppTheme.success),
          ),
          if (isPending) 
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _approveOrganizer(org['id']),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                  ),
                  child: const Text('APPROVE ORGANIZATION', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1, fontSize: 12)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEventCard(dynamic event) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.05), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.event_rounded, color: AppTheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event['title'] ?? 'Global Event', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                Text('${event['start_date']} · ${event['organizer_name']}', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              ],
            ),
          ),
          _buildTag(event['event_type'] ?? 'EVENT'),
        ],
      ),
    );
  }

  Widget _buildUserCard(dynamic user) {
    final name = user['full_name']?.toString() ?? user['username']?.toString() ?? 'U';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: _buildAvatar(initial, AppTheme.accent),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(user['institution'] ?? 'Independent', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      ),
    );
  }

  Widget _buildAvatar(String initial, Color color) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 20),
        ),
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF64748B))),
    );
  }

  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 2));
  }

  Widget _buildEmptyState(IconData icon, String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[200]),
          const SizedBox(height: 16),
          Text(msg, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
