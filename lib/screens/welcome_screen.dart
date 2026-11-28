import 'package:flutter/material.dart';
import '../state/reservation_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/tanglaw_logo.dart';

// Landing screen kung saan pumipili ang user ng campus role (Student, Faculty, Dean, etc.) bago pumasok sa system.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _selectedRole = 'Student';

  final List<String> _roles = [
    'Student',
    'Faculty Member',
    'Professor',
    'Program Head',
    'Dean',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // Vina-validate muna ang full name ng user bago i-save ang napiling campus role at lumipat sa main dashboard.
  void _enterPortal() {
    if (_formKey.currentState!.validate()) {
      final state = ReservationScope.of(context);
      state.setUserProfile(_nameController.text, _selectedRole);
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Gumagamit ng LayoutBuilder para mag-adjust ang UI mula side-by-side desktop view patungong stacked mobile view.
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 850;
            return isWide ? _buildDesktopLayout() : _buildMobileLayout();
          },
        ),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        Expanded(flex: 6, child: _buildHeroBanner(isFullHeight: true)),
        Expanded(
          flex: 5,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: _buildLoginCard(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 270, child: _buildHeroBanner(isFullHeight: false)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: _buildLoginCard(),
          ),
        ],
      ),
    );
  }

  // Pinapatong nito gamit ang Stack ang NTC branding badge at welcome text sa ibabaw ng campus photo para maging engaging ang landing screen.
  Widget _buildHeroBanner({required bool isFullHeight}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/ntc.jpg',
          fit: BoxFit.cover,
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.ntcNavy.withValues(alpha: 0.88),
                AppTheme.ntcNavy.withValues(alpha: 0.45),
              ],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
        ),
        const Positioned(
          top: 24,
          left: 24,
          child: TanglawLogo(darkBackground: true, size: 42),
        ),
        Positioned(
          bottom: 28,
          left: 24,
          right: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.ntcGold,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'NATIONAL TEACHERS COLLEGE • MANILA',
                  style: TextStyle(
                    color: AppTheme.ntcNavy,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Smart Campus Facility\nScheduling & Reservation',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isFullHeight ? 32 : 22,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Browse real-time availability across 6 NTC campus venues and submit booking requests effortlessly.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Nagtataglay ng form validation at role dropdown para makilala kung sino ang gumagamit ng reservation portal.
  Widget _buildLoginCard() {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Access Campus Portal',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.ntcNavy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Identify your campus role to view and reserve NTC facilities.',
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'e.g., Juan Dela Cruz',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Campus Role',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                items: _roles
                    .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedRole = val);
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _enterPortal,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text(
                  'Enter TanglawReserve',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}