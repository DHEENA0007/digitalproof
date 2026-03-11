import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/theme.dart';
import 'package:geolocator/geolocator.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _latController = TextEditingController();
  final _lonController = TextEditingController();
  final _radiusController = TextEditingController(text: '100');
  final _maxParticipantsController = TextEditingController(text: '100');
  final _graceTimeController = TextEditingController(text: '5');
  final _minDaysController = TextEditingController(text: '1');

  String _eventType = 'WORKSHOP';
  String _verificationMode = 'BOTH';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _checkinStart = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _checkinEnd = const TimeOfDay(hour: 10, minute: 0);
  bool _isLoading = false;
  bool _isGettingLocation = false;

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);
    try {
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled.';
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied. We need them to set event coordinates.';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          _showPermissionSettingsDialog();
        }
        throw 'Location permissions are permanently denied. Please enable them in settings.';
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _latController.text = position.latitude.toString();
        _lonController.text = position.longitude.toString();
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location fetched successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  void _showPermissionSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'Location permissions are permanently denied. Please enable them in your device settings to use this feature.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Geolocator.openAppSettings();
              Navigator.pop(context);
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ApiClient().createEvent({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'event_type': _eventType,
        'start_date': '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}',
        'end_date': '${_endDate.year}-${_endDate.month.toString().padLeft(2, '0')}-${_endDate.day.toString().padLeft(2, '0')}',
        'checkin_start': '${_checkinStart.hour.toString().padLeft(2, '0')}:${_checkinStart.minute.toString().padLeft(2, '0')}:00',
        'checkin_end': '${_checkinEnd.hour.toString().padLeft(2, '0')}:${_checkinEnd.minute.toString().padLeft(2, '0')}:00',
        'grace_time': int.tryParse(_graceTimeController.text) ?? 5,
        'latitude': double.tryParse(_latController.text) ?? 0,
        'longitude': double.tryParse(_lonController.text) ?? 0,
        'radius': double.tryParse(_radiusController.text) ?? 100,
        'max_participants': int.tryParse(_maxParticipantsController.text) ?? 100,
        'verification_mode': _verificationMode,
        'min_attendance_days': int.tryParse(_minDaysController.text) ?? 1,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Event created successfully!'),
            backgroundColor: AppTheme.accent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to create event.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Create Event', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Event Type
              _buildSectionTitle('EVENT TYPE'),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildTypeChip('WORKSHOP', Icons.event_rounded, AppTheme.primary),
                  const SizedBox(width: 8),
                  _buildTypeChip('SEMINAR', Icons.campaign_rounded, const Color(0xFF7C3AED)),
                  const SizedBox(width: 8),
                  _buildTypeChip('INTERNSHIP', Icons.workspace_premium_rounded, AppTheme.accent),
                ],
              ).animate().fadeIn(),
              const SizedBox(height: 28),

              // Basic Info
              _buildSectionTitle('BASIC INFORMATION'),
              const SizedBox(height: 12),
              _buildField(
                controller: _titleController,
                hint: 'Event Title',
                icon: Icons.title_rounded,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              _buildField(
                controller: _descriptionController,
                hint: 'Description',
                icon: Icons.description_rounded,
                maxLines: 4,
              ),
              const SizedBox(height: 28),

              // Dates
              _buildSectionTitle('SCHEDULE'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildDatePicker(
                      label: 'Start Date',
                      date: _startDate,
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _startDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (d != null) setState(() => _startDate = d);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDatePicker(
                      label: 'End Date',
                      date: _endDate,
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _endDate,
                          firstDate: _startDate,
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (d != null) setState(() => _endDate = d);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTimePicker(
                      label: 'Check-in Start',
                      time: _checkinStart,
                      onTap: () async {
                        final t = await showTimePicker(context: context, initialTime: _checkinStart);
                        if (t != null) setState(() => _checkinStart = t);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTimePicker(
                      label: 'Check-in End',
                      time: _checkinEnd,
                      onTap: () async {
                        final t = await showTimePicker(context: context, initialTime: _checkinEnd);
                        if (t != null) setState(() => _checkinEnd = t);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildField(
                controller: _graceTimeController,
                hint: 'Grace Time (minutes)',
                icon: Icons.timer_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 28),

              // Location
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle('GEO-FENCING'),
                  TextButton.icon(
                    onPressed: _isGettingLocation ? null : _getCurrentLocation,
                    icon: _isGettingLocation 
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.my_location_rounded, size: 16),
                    label: Text(_isGettingLocation ? 'Fetching...' : 'Use Current Location'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      controller: _latController,
                      hint: 'Latitude',
                      icon: Icons.explore_rounded,
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildField(
                      controller: _lonController,
                      hint: 'Longitude',
                      icon: Icons.explore_off_rounded,
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildField(
                controller: _radiusController,
                hint: 'Radius (meters)',
                icon: Icons.my_location_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 28),

              // Verification
              _buildSectionTitle('VERIFICATION MODE'),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildModeChip('CODE', Icons.pin_rounded),
                  const SizedBox(width: 8),
                  _buildModeChip('QR', Icons.qr_code_2_rounded),
                  const SizedBox(width: 8),
                  _buildModeChip('BOTH', Icons.verified_rounded),
                ],
              ),
              const SizedBox(height: 28),

              // Capacity
              _buildSectionTitle('CAPACITY & REQUIREMENTS'),
              const SizedBox(height: 12),
              _buildField(
                controller: _maxParticipantsController,
                hint: 'Max Participants',
                icon: Icons.people_rounded,
                keyboardType: TextInputType.number,
              ),
              if (_eventType == 'INTERNSHIP') ...[
                const SizedBox(height: 12),
                _buildField(
                  controller: _minDaysController,
                  hint: 'Min Attendance Days',
                  icon: Icons.calendar_month_rounded,
                  keyboardType: TextInputType.number,
                ),
              ],
              const SizedBox(height: 40),

              // Submit
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(colors: [AppTheme.accent, const Color(0xFF059669)]),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accent.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.rocket_launch_rounded),
                        label: const Text('Create Event', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ),
              const SizedBox(height: 40),
            ],
          ),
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

  Widget _buildTypeChip(String type, IconData icon, Color color) {
    final isSelected = _eventType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _eventType = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.15) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isSelected ? color : Colors.transparent, width: 2),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : AppTheme.textBody.withOpacity(0.3), size: 22),
              const SizedBox(height: 6),
              Text(
                type,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: isSelected ? color : AppTheme.textBody.withOpacity(0.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeChip(String mode, IconData icon) {
    final isSelected = _verificationMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _verificationMode = mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary.withOpacity(0.15) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isSelected ? AppTheme.primary : Colors.transparent, width: 2),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? AppTheme.primary : AppTheme.textBody.withOpacity(0.3), size: 22),
              const SizedBox(height: 6),
              Text(
                mode,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? AppTheme.primary : AppTheme.textBody.withOpacity(0.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.textBody.withOpacity(0.4)),
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 16, color: AppTheme.textBody.withOpacity(0.4)),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 10, color: AppTheme.textBody.withOpacity(0.5), fontWeight: FontWeight.w600),
                ),
                Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker({
    required String label,
    required TimeOfDay time,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.schedule_rounded, size: 16, color: AppTheme.textBody.withOpacity(0.4)),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 10, color: AppTheme.textBody.withOpacity(0.5), fontWeight: FontWeight.w600),
                ),
                Text(
                  time.format(context),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
