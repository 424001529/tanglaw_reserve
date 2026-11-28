import 'package:flutter/material.dart';
import '../models/campus_models.dart';

// Central state management class gamit ang ChangeNotifier para mag-update nang real-time ang lahat ng screens kapag may bago o na-cancel na booking.
class ReservationState extends ChangeNotifier {
  String _currentUserRole = 'Student';
  String _currentUserName = 'NTC Campus User';

  String get currentUserRole => _currentUserRole;
  String get currentUserName => _currentUserName;

  // Sine-save nito ang pangalan at campus role (Student, Faculty, Dean, etc.) ng user para automatic na naka-fill sa reservation form.
  void setUserProfile(String name, String role) {
    _currentUserName = name.trim().isEmpty ? 'NTC Campus User' : name.trim();
    _currentUserRole = role;
    notifyListeners();
  }

  // Master list ng 6 NTC campus facilities na naka-link sa kani-kanilang local image assets at amenities.
  final List<CampusFacility> facilities = const [
    CampusFacility(
      id: 'fac_1',
      name: 'Lecture Hall',
      category: 'Meetings & workshops',
      location: 'Main Building - 4th Floor',
      capacity: 50,
      imagePath: 'assets/images/lecture_hall.jpg',
      description:
          'Tiered acoustic lecture room ideal for departmental seminars, thesis defenses, and guest lectures.',
      amenities: ['Air-Conditioned', 'Acoustic Panels', 'Projector Ready', '50 Seats'],
    ),
    CampusFacility(
      id: 'fac_2',
      name: 'Social Hall',
      category: 'Events & assemblies',
      location: 'Main Building - 4th Floor',
      capacity: 200,
      imagePath: 'assets/images/social_hall.jpg',
      description:
          'Grand multi-purpose assembly hall equipped with a full stage, lighting rig, and wide projection screen.',
      amenities: ['Main Stage', 'LED Backdrop', 'PA Sound System', '200 Seats'],
    ),
    CampusFacility(
      id: 'fac_3',
      name: 'Sports Studio',
      category: 'Sports',
      location: 'IT Building - Ground Floor',
      capacity: 100,
      imagePath: 'assets/images/sports_studio.jpg',
      description:
          'Spacious mirrored studio designed for PE classes, dance rehearsals, wellness workshops, and indoor training.',
      amenities: ['Full-Wall Mirrors', 'Ventilated Hall', 'Non-Slip Flooring', '100 Pax'],
    ),
    CampusFacility(
      id: 'fac_4',
      name: 'Laboratory Room',
      category: 'Learning & technology',
      location: 'IT Building - 4th Floor',
      capacity: 100,
      imagePath: 'assets/images/laboratory_room.jpg',
      description:
          'High-capacity computer laboratory with networked workstations and instructor console for coding and hands-on labs.',
      amenities: ['60+ Desktop PCs', 'High-Speed LAN', 'Instructor Projector', 'Air-Conditioned'],
    ),
    CampusFacility(
      id: 'fac_5',
      name: 'Library',
      category: 'Meetings & workshops',
      location: 'IT Building - 2nd Floor',
      capacity: 150,
      imagePath: 'assets/images/library.jpg',
      description:
          'Quiet collaborative learning zone with wide study tables and discussion areas for research and academic groups.',
      amenities: ['Wi-Fi Access', 'Collaborative Tables', 'Quiet Study Zone', '150 Seats'],
    ),
    CampusFacility(
      id: 'fac_6',
      name: 'Conference / Meeting Room',
      category: 'Meetings & workshops',
      location: 'IT Building - 3rd Floor',
      capacity: 15,
      imagePath: 'assets/images/conference_room.jpg',
      description:
          'Executive boardroom setup tailored for faculty meetings, student council planning, and committee briefings.',
      amenities: ['Boardroom Table', 'Natural Lighting', 'Whiteboard Wall', '15 Seats'],
    ),
  ];

  // Naglalaman ng initial sample booking para ma-demonstrate agad ang occupied status badge at conflict detection.
  final List<FacilityReservation> _reservations = [
    const FacilityReservation(
      id: 'RES-1001',
      facilityId: 'fac_2',
      facilityName: 'Social Hall',
      requesterName: 'Dr. Elena Santos',
      requesterEmail: 'esantos@ntc.edu.ph',
      role: 'Dean',
      date: '2026-12-05',
      timeSlot: '08:00 AM - 12:00 PM',
      purpose: 'College of Education General Assembly',
    ),
  ];

  List<FacilityReservation> get reservations => List.unmodifiable(_reservations);

  // Chine-check kung may active reservation na ang isang facility para ma-update ang status badge nito sa dashboard.
  bool hasActiveBooking(String facilityId) {
    return _reservations.any((r) => r.facilityId == facilityId);
  }

  // Kinukuha ang lahat ng naka-schedule na bookings para sa specific facility upang ipakita sa details screen.
  List<FacilityReservation> getBookingsForFacility(String facilityId) {
    return _reservations.where((r) => r.facilityId == facilityId).toList();
  }

  // Chine-check muna nito kung may kaparehong facility, date, at time slot para maiwasan ang double-booking conflict bago i-save ang reservation.
  String? addReservation(FacilityReservation newBooking) {
    final isConflict = _reservations.any(
      (r) =>
          r.facilityId == newBooking.facilityId &&
          r.date == newBooking.date &&
          r.timeSlot == newBooking.timeSlot,
    );

    if (isConflict) {
      return 'Schedule Conflict: ${newBooking.facilityName} is already reserved on ${newBooking.date} (${newBooking.timeSlot}).';
    }

    _reservations.insert(0, newBooking);
    notifyListeners();
    return null;
  }

  // Tinatanggal nito ang na-cancel na reservation sa listahan at nagno-notify sa UI para bumalik agad sa Available ang status ng facility.
  void cancelReservation(String reservationId) {
    _reservations.removeWhere((r) => r.id == reservationId);
    notifyListeners();
  }
}

// InheritedNotifier wrapper na nagpapadali sa pag-share ng ReservationState sa lahat ng child screens nang walang third-party package.
class ReservationScope extends InheritedNotifier<ReservationState> {
  const ReservationScope({
    super.key,
    required ReservationState state,
    required super.child,
  }) : super(notifier: state);

  static ReservationState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ReservationScope>();
    assert(scope != null, 'No ReservationScope found in context');
    return scope!.notifier!;
  }
}