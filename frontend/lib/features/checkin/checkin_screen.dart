import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/api_client.dart';
import 'package:frontend/core/theme.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class CheckInScreen extends ConsumerStatefulWidget {
  final dynamic event;
  const CheckInScreen({super.key, required this.event});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  final _codeController = TextEditingController();
  bool _isLoading = false;
  String _locationStatus = 'Checking location...';
  bool _isLocationValid = false;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _checkLocation();
  }

  Future<void> _checkLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locationStatus = 'Location services are disabled';
        _isLocationValid = false;
      });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationStatus = 'Location permissions denied';
          _isLocationValid = false;
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locationStatus = 'Permissions permanently denied';
        _isLocationValid = false;
      });
      if (mounted) {
        _showPermissionSettingsDialog();
      }
      return;
    }

    final position = await Geolocator.getCurrentPosition();
    setState(() {
      _currentPosition = position;
      _locationStatus = 'Location verified';
      _isLocationValid = true;
    });
  }

  void _showPermissionSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'Location permissions are permanently denied. Please enable them in your device settings to verify your presence.',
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

  Future<void> _handleCheckIn(String code) async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Waiting for location...')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await ApiClient().checkIn(
        widget.event['id'],
        code,
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      );

      if (mounted) {
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        String msg = 'Check-in failed. Please check code or location.';
        if (e.toString().contains('Already checked in')) {
           msg = 'You have already checked in today!';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg), 
            backgroundColor: msg.contains('already') ? Colors.orange : Colors.redAccent,
          ),
        );
      }
    } on DioError catch (e) {
      if (mounted) {
        String msg = 'Check-in failed. Please check code or location.';
        // Extract error message from backend response
        if (e.response?.data is Map) {
          final data = e.response!.data as Map;
          if (data.containsKey('error')) {
            msg = data['error'].toString();
          }
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: msg.toLowerCase().contains('already') ? Colors.orange : Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
       // Fallback for other errors
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, color: AppTheme.accent, size: 80)
                .animate()
                .scale(duration: 500.ms, curve: Curves.elasticOut),
            const SizedBox(height: 16),
            Text('Check-in Successful', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('Your presence has been recorded.'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(true); // Close screen with success
              },
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.event['title'], style: const TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 50),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.qr_code_scanner_rounded, size: 48, color: AppTheme.primary),
                  ).animate().scale(duration: 400.ms),
                  const SizedBox(height: 32),
                  Text(
                    'Verification required',
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enter the code provided by the organizer or scan the unique QR.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(color: AppTheme.textBody.withOpacity(0.6)),
                  ),
                  const SizedBox(height: 60),
                  
                  // Modern PIN Input
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(6, (index) {
                      return Container(
                        width: 45,
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blueGrey.withOpacity(0.1)),
                          boxShadow: [
                            if (_codeController.text.length == index)
                              BoxShadow(
                                color: AppTheme.primary.withOpacity(0.2),
                                blurRadius: 10,
                                spreadRadius: 1,
                              )
                          ],
                        ),
                        child: Center(
                          child: Text(
                            index < _codeController.text.length ? _codeController.text[index] : '',
                            style: GoogleFonts.firaCode(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                      );
                    }),
                  ).animate().fadeIn(delay: 200.ms),
                  
                  // Hidden TextField for input capture
                  Opacity(
                    opacity: 0.0,
                    child: TextField(
                      controller: _codeController,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      onChanged: (val) => setState(() {}),
                    ),
                  ),
                  
                  const SizedBox(height: 48),
                  _isLoading
                      ? const CircularProgressIndicator()
                      : Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withOpacity(0.2),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () => _handleCheckIn(_codeController.text),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                            child: const Text('Confirm Identity', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          ),
                        ).animate().scale(delay: 400.ms),
                  const SizedBox(height: 24),
                  TextButton.icon(
                    onPressed: _showScanner,
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: const Text('Open Camera Scanner', style: TextStyle(fontWeight: FontWeight.w700)),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.textBody.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildLocationStatusBar(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      height: 6,
      width: double.infinity,
      color: Colors.grey[100],
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: _isLocationValid ? 1.0 : 0.4,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildLocationStatusBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 28),
      decoration: BoxDecoration(
        color: _isLocationValid ? AppTheme.accent : Colors.redAccent,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Icon(
              _isLocationValid ? Icons.location_on_rounded : Icons.location_off_rounded,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isLocationValid ? 'Location Verified' : 'Location Required',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  Text(
                    _locationStatus,
                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                  ),
                ],
              ),
            ),
            if (_isLocationValid) 
              const Icon(Icons.verified_rounded, color: Colors.white, size: 24),
          ],
        ),
      ),
    );
  }

  void _showScanner() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: MobileScanner(
          onDetect: (capture) {
            final List<Barcode> barcodes = capture.barcodes;
            if (barcodes.isNotEmpty) {
              final String? code = barcodes.first.rawValue;
              if (code != null) {
                Navigator.pop(context);
                _handleCheckIn(code);
              }
            }
          },
        ),
      ),
    );
  }
}
