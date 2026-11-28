import 'package:flutter/material.dart';
import '../state/reservation_provider.dart';
import '../theme/app_theme.dart';

// Screen kung saan nakikita at nama-manage ang lahat ng active reservations at pwedeng mag-cancel ng booking.
class MyReservationsScreen extends StatelessWidget {
  const MyReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = ReservationScope.of(context);
    final bookings = state.reservations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Facility Reservations'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/reserve'),
            icon: const Icon(Icons.add, color: AppTheme.ntcGold),
            label: const Text('New Booking', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: bookings.isEmpty
              ? _buildEmptyState(context)
              // Nagdi-display ng listahan ng lahat ng active reservations kung saan pwedeng mag-cancel ang user gamit ang delete button.
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    final item = bookings[index];
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.availableBg,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${item.status} • ${item.id}',
                                    style: const TextStyle(
                                      color: AppTheme.availableGreen,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Cancel Reservation',
                                  icon: const Icon(Icons.delete_outline, color: AppTheme.bookedRed),
                                  onPressed: () {
                                    state.cancelReservation(item.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Reservation cancelled and slot reopened.'),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.facilityName,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.ntcNavy,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Schedule: ${item.date}  |  ${item.timeSlot}',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Reserved by: ${item.requesterName} (${item.role}) • ${item.requesterEmail}',
                              style: const TextStyle(color: Colors.black54, fontSize: 13),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.ntcBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Purpose: ${item.purpose}',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  // Nagpapakita ng malinis na empty-state screen na may shortcut button kapag wala pang active reservation ang user.
  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.event_busy_rounded, size: 64, color: Colors.black38),
          const SizedBox(height: 16),
          const Text(
            'No Active Reservations Yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.ntcNavy),
          ),
          const SizedBox(height: 8),
          const Text(
            'You currently have no scheduled NTC facility bookings.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/reserve'),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Book a Campus Facility'),
          ),
        ],
      ),
    );
  }
}