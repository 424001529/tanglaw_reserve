import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/facility_detail_screen.dart';
import 'screens/my_reservations_screen.dart';
import 'screens/reserve_form_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/reservation_provider.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const TanglawReserveApp());
}

// Ito ang main entry widget ng TanglawReserve na nagbabalot sa buong app gamit ang ReservationScope para ma-access ang shared data kahit saang screen.
class TanglawReserveApp extends StatefulWidget {
  const TanglawReserveApp({super.key});

  @override
  State<TanglawReserveApp> createState() => _TanglawReserveAppState();
}

class _TanglawReserveAppState extends State<TanglawReserveApp> {
  final ReservationState _reservationState = ReservationState();

  @override
  Widget build(BuildContext context) {
    // Dito naka-register ang named routes at official NTC theme para malinis at madaling ma-navigate ang 5 screens ng system.
    return ReservationScope(
      state: _reservationState,
      child: MaterialApp(
        title: 'TanglawReserve - NTC Campus Facility Reservation',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const WelcomeScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/facility-detail': (context) => const FacilityDetailScreen(),
          '/reserve': (context) => const ReserveFormScreen(),
          '/my-reservations': (context) => const MyReservationsScreen(),
        },
      ),
    );
  }
}