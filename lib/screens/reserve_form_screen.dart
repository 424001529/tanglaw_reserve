import 'package:flutter/material.dart';
import '../models/campus_models.dart';
import '../state/reservation_provider.dart';
import '../theme/app_theme.dart';

// Reservation form screen na may input validation, dropdown selectors, date picker, at double-booking error handling.
class ReserveFormScreen extends StatefulWidget {
  const ReserveFormScreen({super.key});

  @override
  State<ReserveFormScreen> createState() => _ReserveFormScreenState();
}

class _ReserveFormScreenState extends State<ReserveFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _dateController = TextEditingController();
  final _purposeController = TextEditingController();

  String? _selectedFacilityId;
  String _selectedRole = 'Student';
  String _selectedTimeSlot = '08:00 AM - 10:00 AM';
  bool _initialized = false;

  final List<String> _roles = [
    'Student',
    'Faculty Member',
    'Professor',
    'Program Head',
    'Dean',
  ];

  final List<String> _timeSlots = [
    '08:00 AM - 10:00 AM',
    '10:00 AM - 12:00 PM',
    '01:00 PM - 03:00 PM',
    '03:00 PM - 05:00 PM',
    '08:00 AM - 12:00 PM',
    '01:00 PM - 05:00 PM',
  ];

  // Awtomatikong nilalagay nito ang pangalan, role, at napiling facility ng user pagkabukas ng form screen.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = ReservationScope.of(context);
      _nameController.text = state.currentUserName;
      _selectedRole = state.currentUserRole;

      final argFacilityId = ModalRoute.of(context)?.settings.arguments as String?;
      _selectedFacilityId = argFacilityId ?? state.facilities.first.id;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _dateController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  // Nagbubukas ng calendar date picker para siguradong valid at hindi nakalipas na petsa ang mapipili ng magpapareserve.
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      final formatted =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() => _dateController.text = formatted);
    }
  }

  // Vina-validate nito ang lahat ng required fields at nagpapakita ng AlertDialog error kapag may schedule conflict sa napiling facility.
  void _submitReservation() {
    if (!_formKey.currentState!.validate()) return;

    final state = ReservationScope.of(context);
    final selectedFacility = state.facilities.firstWhere((f) => f.id == _selectedFacilityId);

    final booking = FacilityReservation(
      id: 'RES-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      facilityId: selectedFacility.id,
      facilityName: selectedFacility.name,
      requesterName: _nameController.text.trim(),
      requesterEmail: _emailController.text.trim(),
      role: _selectedRole,
      date: _dateController.text.trim(),
      timeSlot: _selectedTimeSlot,
      purpose: _purposeController.text.trim(),
    );

    final errorMessage = state.addReservation(booking);

    if (errorMessage != null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.error_outline, color: AppTheme.bookedRed),
              SizedBox(width: 8),
              Text('Slot Unavailable'),
            ],
          ),
          content: Text(errorMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Choose Another Schedule'),
            ),
          ],
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reservation confirmed for ${selectedFacility.name}!'),
        backgroundColor: AppTheme.availableGreen,
      ),
    );
    Navigator.pushReplacementNamed(context, '/my-reservations');
  }

  @override
  Widget build(BuildContext context) {
    final state = ReservationScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Facility Reservation Form')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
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
                        'Submit Venue Request',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.ntcNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Complete all required fields below. Double-booked schedules are automatically prevented.',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedFacilityId,
                        decoration: const InputDecoration(
                          labelText: 'Select NTC Facility',
                          prefixIcon: Icon(Icons.meeting_room_outlined),
                        ),
                        items: state.facilities
                            .map(
                              (fac) => DropdownMenuItem(
                                value: fac.id,
                                child: Text('${fac.name} (${fac.capacity} pax)'),
                              ),
                            )
                            .toList(),
                        onChanged: (val) => setState(() => _selectedFacilityId = val),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Requester Full Name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (val) =>
                            val == null || val.trim().isEmpty ? 'Full name is required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'NTC Email Address',
                          hintText: 'name@ntc.edu.ph',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Email address is required';
                          }
                          if (!val.contains('@') || !val.contains('.')) {
                            return 'Enter a valid email address (e.g., user@ntc.edu.ph)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedRole,
                        decoration: const InputDecoration(
                          labelText: 'Campus Position / Role',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        items: _roles
                            .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedRole = val);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _dateController,
                        readOnly: true,
                        onTap: _pickDate,
                        decoration: const InputDecoration(
                          labelText: 'Reservation Date',
                          hintText: 'Tap to select date',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        validator: (val) =>
                            val == null || val.isEmpty ? 'Please pick a reservation date' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedTimeSlot,
                        decoration: const InputDecoration(
                          labelText: 'Preferred Time Slot',
                          prefixIcon: Icon(Icons.access_time_outlined),
                        ),
                        items: _timeSlots
                            .map((slot) => DropdownMenuItem(value: slot, child: Text(slot)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedTimeSlot = val);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _purposeController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Event / Activity Purpose',
                          hintText: 'e.g., CS Department Capstone Defense or Student Council Assembly',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        validator: (val) => val == null || val.trim().length < 5
                            ? 'Please provide a clear purpose (min. 5 characters)'
                            : null,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _submitReservation,
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text(
                          'Confirm Facility Reservation',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}