import 'package:flutter/material.dart';
import '../models/campus_models.dart';
import '../state/reservation_provider.dart';
import '../theme/app_theme.dart';

// Screen na nagpapakita ng kumpletong detalye, amenities, at current reserved schedules ng napiling NTC facility.
class FacilityDetailScreen extends StatelessWidget {
  const FacilityDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Kinukuha nito ang pinasang CampusFacility object gamit ang route arguments para ipakita ang kumpletong amenities at booked schedules ng room.
    final facility = ModalRoute.of(context)!.settings.arguments as CampusFacility;
    final state = ReservationScope.of(context);
    final existingBookings = state.getBookingsForFacility(facility.id);

    return Scaffold(
      appBar: AppBar(title: Text(facility.name)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    facility.imagePath,
                    height: 280,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            facility.name,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.ntcNavy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${facility.location} • Max Capacity: ${facility.capacity} pax',
                            style: const TextStyle(color: Colors.black54, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/reserve',
                          arguments: facility.id,
                        );
                      },
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: const Text('Reserve Venue'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  facility.description,
                  style: const TextStyle(fontSize: 15, height: 1.5),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Included Amenities',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: facility.amenities
                      .map(
                        (item) => Chip(
                          avatar: const Icon(Icons.check_circle, size: 16, color: AppTheme.ntcNavy),
                          label: Text(item),
                          backgroundColor: Colors.white,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Current Reserved Schedules',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                if (existingBookings.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.availableBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle_outline, color: AppTheme.availableGreen),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'All time slots are currently open for reservation.',
                            style: TextStyle(
                              color: AppTheme.availableGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...existingBookings.map(
                    (b) => Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const Icon(Icons.lock_clock, color: AppTheme.bookedRed),
                        title: Text('${b.date} | ${b.timeSlot}'),
                        subtitle: Text('Reserved by ${b.requesterName} (${b.role}) - ${b.purpose}'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}