import 'package:flutter/material.dart';
import '../models/campus_models.dart';
import '../state/reservation_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/tanglaw_logo.dart';

// Main dashboard screen na nagpapakita ng 6 NTC facilities, live search/filters, at responsive sidebar navigation.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All facilities';
  String _selectedCapacityFilter = 'Any capacity';
  bool _onlyAvailable = false;

  final List<String> _categories = [
    'All facilities',
    'Meetings & workshops',
    'Events & assemblies',
    'Sports',
    'Learning & technology',
  ];

  final List<String> _capacityOptions = [
    'Any capacity',
    '15+ people',
    '50+ people',
    '100+ people',
    '200+ people',
  ];

  // Kino-convert nito ang napiling capacity dropdown text patungong numeric value para sa filtering logic.
  int _minCapacityValue() {
    switch (_selectedCapacityFilter) {
      case '15+ people':
        return 15;
      case '50+ people':
        return 50;
      case '100+ people':
        return 100;
      case '200+ people':
        return 200;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ReservationScope.of(context);
    final minCap = _minCapacityValue();

    // Fini-filter nito nang real-time ang 6 NTC facilities base sa search keyword, category chip, minimum capacity, at availability toggle.
    final filteredFacilities = state.facilities.where((fac) {
      final matchesSearch = fac.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          fac.location.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory == 'All facilities' || fac.category == _selectedCategory;
      final matchesCap = fac.capacity >= minCap;
      final isBooked = state.hasActiveBooking(fac.id);
      final matchesAvail = !_onlyAvailable || !isBooked;
      return matchesSearch && matchesCategory && matchesCap && matchesAvail;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return Scaffold(
          appBar: isDesktop
              ? null
              : AppBar(
                  title: const TanglawLogo(darkBackground: true, size: 32),
                  actions: [
                    IconButton(
                      icon: Badge(
                        label: Text('${state.reservations.length}'),
                        child: const Icon(Icons.event_note_rounded),
                      ),
                      onPressed: () => Navigator.pushNamed(context, '/my-reservations'),
                    ),
                  ],
                ),
          drawer: isDesktop ? null : Drawer(child: _buildSidebar(context, state)),
          body: Row(
            children: [
              if (isDesktop) SizedBox(width: 260, child: _buildSidebar(context, state)),
              Expanded(
                child: Column(
                  children: [
                    _buildTopFilterBar(isDesktop),
                    Expanded(
                      child: filteredFacilities.isEmpty
                          ? _buildEmptyFilterState()
                          : _buildFacilitiesGrid(
                              context,
                              state,
                              filteredFacilities,
                              constraints.maxWidth,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Nagre-render ng NTC Navy navigation sidebar kung saan makikita ang menu links, booking counter, at active user profile.
  Widget _buildSidebar(BuildContext context, ReservationState state) {
    return Container(
      color: AppTheme.ntcNavy,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: TanglawLogo(darkBackground: true, size: 36),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                'CAMPUS WORKSPACE',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
            _sidebarItem(
              icon: Icons.apartment_rounded,
              label: 'Facilities (6)',
              active: true,
              onTap: () {},
            ),
            _sidebarItem(
              icon: Icons.add_circle_outline_rounded,
              label: 'New Reservation',
              active: false,
              onTap: () => Navigator.pushNamed(context, '/reserve'),
            ),
            _sidebarItem(
              icon: Icons.event_available_rounded,
              label: 'My Reservations (${state.reservations.length})',
              active: false,
              onTap: () => Navigator.pushNamed(context, '/my-reservations'),
            ),
            const Spacer(),
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.ntcNavyLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: AppTheme.ntcGold, size: 20),
                  SizedBox(height: 8),
                  Text(
                    'Reservation Rule',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Select a facility card to inspect room amenities or book an open slot.',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.white12)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.ntcGold,
                    child: Text(
                      state.currentUserName[0].toUpperCase(),
                      style: const TextStyle(
                        color: AppTheme.ntcNavy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.currentUserName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          state.currentUserRole,
                          style: const TextStyle(color: AppTheme.ntcGold, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Switch Role',
                    icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 20),
                    onPressed: () => Navigator.pushReplacementNamed(context, '/'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sidebarItem({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: active ? Colors.white.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(icon, color: active ? AppTheme.ntcGold : Colors.white70, size: 20),
        title: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.white70,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  // Naglalaman ng search box, capacity dropdown, availability filter, at horizontal category tabs.
  Widget _buildTopFilterBar(bool isDesktop) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: isDesktop ? 360 : double.infinity,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search facilities or building floors...',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              ),
              SizedBox(
                width: 180,
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedCapacityFilter,
                  isDense: true,
                  decoration: const InputDecoration(isDense: true),
                  items: _capacityOptions
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCapacityFilter = val);
                  },
                ),
              ),
              FilterChip(
                label: const Text('Available only'),
                selected: _onlyAvailable,
                selectedColor: AppTheme.availableBg,
                onSelected: (val) => setState(() => _onlyAvailable = val),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppTheme.ntcNavy,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // Awtomatikong ina-adjust nito ang bilang ng columns (1, 2, o 3 columns) depende sa lapad ng screen para hindi magulo ang layout sa phone o laptop.
  Widget _buildFacilitiesGrid(
    BuildContext context,
    ReservationState state,
    List<CampusFacility> list,
    double screenWidth,
  ) {
    int crossAxisCount = 1;
    if (screenWidth >= 1150) {
      crossAxisCount = 3;
    } else if (screenWidth >= 650) {
      crossAxisCount = 2;
    }

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 18,
        mainAxisSpacing: 18,
        mainAxisExtent: 315,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final facility = list[index];
        final isBooked = state.hasActiveBooking(facility.id);

        return Card(
          elevation: 1.5,
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          child: InkWell(
            onTap: () {
              Navigator.pushNamed(
                context,
                '/facility-detail',
                arguments: facility,
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Image.asset(
                      facility.imagePath,
                      height: 165,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isBooked ? AppTheme.bookedBg : AppTheme.availableBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 8,
                              color: isBooked ? AppTheme.bookedRed : AppTheme.availableGreen,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isBooked ? 'Has Booking' : 'Available',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isBooked ? AppTheme.bookedRed : AppTheme.availableGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        facility.category.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.ntcGold,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        facility.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.ntcNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 15, color: Colors.black54),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              facility.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.groups_outlined, size: 16, color: Colors.black54),
                              const SizedBox(width: 4),
                              Text(
                                '${facility.capacity} people',
                                style: const TextStyle(fontSize: 12, color: Colors.black87),
                              ),
                            ],
                          ),
                          const Text(
                            'View & reserve →',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.ntcNavy,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Nagpapakita ng empty state kapag walang tumugmang facility sa search o filter at may button para i-reset ito.
  Widget _buildEmptyFilterState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 56, color: Colors.black38),
          const SizedBox(height: 12),
          const Text(
            'No matching NTC facilities found',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _selectedCategory = 'All facilities';
                _selectedCapacityFilter = 'Any capacity';
                _onlyAvailable = false;
              });
            },
            child: const Text('Reset Filters'),
          ),
        ],
      ),
    );
  }
}