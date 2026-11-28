// Data model na nagho-hold ng kumpletong detalye ng bawat NTC facility gaya ng pangalan, capacity, location, at image path.
class CampusFacility {
  final String id;
  final String name;
  final String category;
  final String location;
  final int capacity;
  final String imagePath;
  final String description;
  final List<String> amenities;

  const CampusFacility({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.capacity,
    required this.imagePath,
    required this.description,
    required this.amenities,
  });
}

// Data model para sa bawat submitted reservation request kasama ang requester info, role, date, time slot, at purpose.
class FacilityReservation {
  final String id;
  final String facilityId;
  final String facilityName;
  final String requesterName;
  final String requesterEmail;
  final String role;
  final String date;
  final String timeSlot;
  final String purpose;
  final String status;

  const FacilityReservation({
    required this.id,
    required this.facilityId,
    required this.facilityName,
    required this.requesterName,
    required this.requesterEmail,
    required this.role,
    required this.date,
    required this.timeSlot,
    required this.purpose,
    this.status = 'Confirmed',
  });
}