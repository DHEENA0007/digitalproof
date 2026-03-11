import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/providers/auth_provider.dart';
import 'dart:ui';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  int _currentStep = 0;

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _institutionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _orgNameController = TextEditingController();
  final _officialEmailController = TextEditingController();

  String _selectedRole = 'REGISTRANT';
  bool _obscurePassword = true;

  void _nextPage() {
    if (_currentStep == 0) {
      _pageController.nextPage(duration: 600.ms, curve: Curves.easeOutQuart);
      setState(() => _currentStep = 1);
    }
  }

  void _prevPage() {
    if (_currentStep == 1) {
      _pageController.previousPage(duration: 600.ms, curve: Curves.easeOutQuart);
      setState(() => _currentStep = 0);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'username': _usernameController.text.trim(),
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'role': _selectedRole,
      'profile_data': _selectedRole == 'REGISTRANT' 
        ? {'institution': _institutionController.text.trim(), 'phone': _phoneController.text.trim()}
        : {'org_name': _orgNameController.text.trim(), 'official_email': _officialEmailController.text.trim()}
    };

    final success = await ref.read(authProvider.notifier).register(data);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Account created! Welcome aboard.'),
          backgroundColor: AppTheme.accent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // Provided Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/auth_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          // Dark Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
              ),
            ),
          ),
          // Blur effect
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.transparent),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Custom Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildBackButton(),
                      _buildStepIndicator(),
                    ],
                  ),
                ),

                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildRoleSelectionStep(),
                      _buildFormStep(theme, authState),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: List.generate(2, (index) {
        return Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(left: 8),
          decoration: BoxDecoration(
            color: _currentStep >= index ? AppTheme.accent : Colors.white10,
            borderRadius: BorderRadius.circular(2),
          ),
        ).animate(target: _currentStep >= index ? 1 : 0).tint(color: AppTheme.accent);
      }),
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: _prevPage,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white10),
        ),
        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _buildRoleSelectionStep() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           const Hero(
            tag: 'app_logo',
            child: Icon(Icons.shield_rounded, color: AppTheme.accent, size: 48),
          ),
          const SizedBox(height: 24),
          const Text(
            'Who are you in\nour ecosystem?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ).animate().fadeIn().slideY(begin: 0.1, end: 0),
          const SizedBox(height: 12),
          Text(
            'Choose the profile that matches your intent.',
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16),
          ).animate(delay: 100.ms).fadeIn(),
          const SizedBox(height: 60),
          
          _buildRoleCard(
            'PARTICIPANT',
            'I want to attend events and collect verified proofs.',
            Icons.person_3_rounded,
            AppTheme.primary,
            'REGISTRANT',
          ).animate(delay: 200.ms).fadeIn().slideX(begin: 0.1, end: 0),
          
          const SizedBox(height: 20),
          
          _buildRoleCard(
            'ORGANIZER',
            'I host events and issue digital presence proofs.',
            Icons.hub_rounded,
            AppTheme.accent,
            'ORGANIZER',
          ).animate(delay: 350.ms).fadeIn().slideX(begin: 0.1, end: 0),
          
          const Spacer(),
          
          _buildPremiumButton('CONTINUE', _nextPage),
        ],
      ),
    );
  }

  Widget _buildRoleCard(String title, String desc, IconData icon, Color color, String value) {
    bool isSelected = _selectedRole == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = value),
      child: AnimatedContainer(
        duration: 400.ms,
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: isSelected ? color.withOpacity(0.6) : Colors.white10,
            width: 2,
          ),
          boxShadow: isSelected ? [
            BoxShadow(color: color.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10))
          ] : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.white10,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(desc, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle_rounded, color: Colors.white, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildFormStep(ThemeData theme, dynamic authState) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(32),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Profile Setup',
              style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
            ),
            Text(
              'Seal your digital identity',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16),
            ),
            const SizedBox(height: 40),
            
            _buildGlassInputSection([
              Row(
                children: [
                  Expanded(child: _buildModernField('First Name', _firstNameController, Icons.person_outline)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildModernField('Last Name', _lastNameController, Icons.person_outline)),
                ],
              ),
              const SizedBox(height: 20),
              _buildModernField('Global Username', _usernameController, Icons.alternate_email_rounded),
              const SizedBox(height: 20),
              _buildModernField('Email Index', _emailController, Icons.mail_outline_rounded, kbType: TextInputType.emailAddress),
              const SizedBox(height: 20),
              _buildModernField('Secret Key', _passwordController, Icons.key_rounded, isPassword: true),
            ]),
            
            const SizedBox(height: 24),
            
            Text(
              'ROLE SPECIFIC',
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2),
            ),
            const SizedBox(height: 12),
            
            _buildGlassInputSection([
              if (_selectedRole == 'REGISTRANT') ...[
                _buildModernField('Academic Institution', _institutionController, Icons.school_rounded),
                const SizedBox(height: 20),
                _buildModernField('Contact Signal', _phoneController, Icons.phone_android_rounded, kbType: TextInputType.phone),
              ] else ...[
                _buildModernField('Entity Name', _orgNameController, Icons.corporate_fare_rounded),
                const SizedBox(height: 20),
                _buildModernField('Official Channel', _officialEmailController, Icons.domain_verification_rounded, kbType: TextInputType.emailAddress),
              ],
            ]),
            
            if (authState.error != null) ...[
              const SizedBox(height: 24),
              _buildErrorMessage(authState.error!),
            ],
            
            const SizedBox(height: 60),
            
            authState.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
                : _buildPremiumButton('INITIALIZE ACCOUNT', _handleRegister),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassInputSection(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(children: children),
    ).animate().fadeIn().scale(begin: const Offset(0.98, 0.98));
  }

  Widget _buildModernField(String hint, TextEditingController controller, IconData icon, {bool isPassword = false, TextInputType? kbType}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword && _obscurePassword,
      keyboardType: kbType,
      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
      validator: (v) => v!.isEmpty ? 'Field required' : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontWeight: FontWeight.w400),
        prefixIcon: Icon(icon, color: AppTheme.accent.withOpacity(0.5), size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.white24, size: 18),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              )
            : null,
        filled: true,
        fillColor: Colors.black.withOpacity(0.2),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.02))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppTheme.accent, width: 1)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      ),
    );
  }

  Widget _buildPremiumButton(String text, VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: AppTheme.accent.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8))
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          padding: EdgeInsets.zero,
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.accent, Color(0xFF059669)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Container(
            alignment: Alignment.center,
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 15, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrb(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color, blurRadius: size, spreadRadius: size / 2)],
      ),
    );
  }

  Widget _buildErrorMessage(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(error, style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w700))),
        ],
      ),
    ).animate().shake();
  }
}
