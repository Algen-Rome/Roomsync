import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/screens/welcome_screen.dart';
import 'guest_filter_screen.dart';
import 'guest_room_details_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedFloor = 'All Rooms';
  String _selectedBuilding = 'Main';
  String? _selectedCapacity;
  bool _availableOnly = false;
  bool _hasProjector = false;
  String _searchQuery = '';

  final List<String> _floors = ['All Rooms', 'Ground', '2nd flr'];

  final List<Map<String, dynamic>> _rooms = [
    {
      'code': '201',
      'name': 'Room 201',
      'subtitle': 'Lecture · 40 seats',
      'building': 'Main',
      'floor': '2nd flr',
      'seats': 40,
      'type': 'Lecture',
      'hasProjector': true,
      'isAvailable': true,
    },
    {
      'code': '202',
      'name': 'Room 202',
      'subtitle': 'Free at 2:30 PM',
      'building': 'Main',
      'floor': '2nd flr',
      'seats': 35,
      'type': 'Lecture',
      'hasProjector': true,
      'isAvailable': false,
    },
    {
      'code': 'Lab1',
      'name': 'Computer Lab 1',
      'subtitle': '30 seats',
      'building': 'Main',
      'floor': 'Ground',
      'seats': 30,
      'type': 'Lab',
      'hasProjector': true,
      'isAvailable': true,
    },
    {
      'code': '101',
      'name': 'Room 101',
      'subtitle': 'Lecture · 18 seats',
      'building': 'Main',
      'floor': 'Ground',
      'seats': 18,
      'type': 'Lecture',
      'hasProjector': false,
      'isAvailable': true,
    },
    {
      'code': 'E201',
      'name': 'Engr Room 201',
      'subtitle': 'Lecture · 45 seats',
      'building': 'Engineering',
      'floor': '2nd flr',
      'seats': 45,
      'type': 'Lecture',
      'hasProjector': true,
      'isAvailable': true,
    },
    {
      'code': 'L301',
      'name': 'Study Room 301',
      'subtitle': 'Discussion · 12 seats',
      'building': 'Library',
      'floor': '2nd flr',
      'seats': 12,
      'type': 'Study',
      'hasProjector': true,
      'isAvailable': true,
    },
  ];
  List<Map<String, dynamic>> get _filteredRooms {
    return _rooms.where((room) {
      if (room['building'] != _selectedBuilding) return false;
      if (_selectedFloor != 'All Rooms' && room['floor'] != _selectedFloor) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final name = (room['name'] as String).toLowerCase();
        final code = (room['code'] as String).toLowerCase();
        if (!name.contains(q) && !code.contains(q)) return false;
      }
      if (_selectedCapacity != null) {
        final int seats = room['seats'] as int;
        if (_selectedCapacity == '10-20' && (seats < 10 || seats > 20)) {
          return false;
        }
        if (_selectedCapacity == '20-40' && (seats < 20 || seats > 40)) {
          return false;
        }
        if (_selectedCapacity == '40+' && seats <= 40) return false;
      }
      if (_availableOnly && !(room['isAvailable'] as bool)) return false;
      if (_hasProjector && !(room['hasProjector'] as bool)) return false;
      return true;
    }).toList();
  }

  int get _availableCount =>
      _filteredRooms.where((r) => r['isAvailable'] == true).length;

  String get _buildingDisplayName {
    if (_selectedBuilding == 'Main') return 'Orchid Main Building';
    return '$_selectedBuilding Building';
  }

  Future<void> _openFilterScreen() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => GuestFilterScreen(
          allRooms: _rooms,
          initialBuilding: _selectedBuilding,
          initialCapacity: _selectedCapacity,
          initialAvailableOnly: _availableOnly,
          initialHasProjector: _hasProjector,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _selectedBuilding = result['building'] ?? _selectedBuilding;
        _selectedCapacity = result['capacity'];
        _availableOnly = result['availableOnly'] ?? false;
        _hasProjector = result['hasProjector'] ?? false;
        _searchQuery = result['query'] ?? '';
      });
    }
  }

  void _clearFiltersAndReopen() {
    setState(() {
      _selectedBuilding = 'Main';
      _selectedFloor = 'All Rooms';
      _selectedCapacity = null;
      _availableOnly = false;
      _hasProjector = false;
      _searchQuery = '';
    });
    _openFilterScreen();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final bool isGuest = user == null;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 12.0),
              child: Row(
                children: [
                  const Icon(Icons.diamond, color: Color(0xFF243EA8), size: 22),
                  const SizedBox(width: 8),
                  const Text(
                    'RoomSync',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF243EA8),
                    ),
                  ),
                  const Spacer(),
                  if (!isGuest)
                    IconButton(
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Color(0xFF4B5563),
                        size: 22,
                      ),
                      tooltip: 'Log out',
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (!context.mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const WelcomeScreen(),
                          ),
                          (route) => false,
                        );
                      },
                    )
                  else
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const WelcomeScreen(),
                          ),
                        );
                      },
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFDE68A),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          size: 18,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Conditional Empty State vs. Active Room Directory
            if (_filteredRooms.isEmpty) ...[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(
                          color: Color(0xFFECEEFE),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.search_rounded,
                          size: 36,
                          color: Color(0xFF243EA8),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'No rooms found',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Try a different building or capacity.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 16.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _clearFiltersAndReopen,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF243EA8),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Clear filters',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ] else ...[
              // Interactive Building & Room Search Bar Pill
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: GestureDetector(
                  onTap: _openFilterScreen,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECEEFE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Color(0xFFEF4444),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _searchQuery.isNotEmpty
                                ? '$_buildingDisplayName · "$_searchQuery"'
                                : _buildingDisplayName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF243EA8),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(
                          Icons.tune_rounded,
                          color: Color(0xFF243EA8),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Floor Filter Tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  children: _floors.map((floor) {
                    final bool isSelected = _selectedFloor == floor;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10.0),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedFloor = floor),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF243EA8)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF243EA8)
                                  : const Color(0xFFE5E7EB),
                            ),
                          ),
                          child: Text(
                            floor,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF374151),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // Section Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Rooms right now',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                    Text(
                      '$_availableCount available',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF243EA8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Classroom Cards List
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20.0, 4.0, 20.0, 20.0),
                  itemCount: _filteredRooms.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final room = _filteredRooms[index];
                    final bool isAvailable = room['isAvailable'] as bool;

                    final Color badgeBg = isAvailable
                        ? const Color(0xFFD1FAE5)
                        : const Color(0xFFFEE2E2);
                    final Color badgeText = isAvailable
                        ? const Color(0xFF047857)
                        : const Color(0xFFB91C1C);

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GuestRoomDetailsScreen(room: room),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  room['code'] as String,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: badgeText,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    room['name'] as String,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    room['subtitle'] as String,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isAvailable ? 'Available' : 'Occupied',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: badgeText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bottom Guest CTA
              if (isGuest)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 16.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF243EA8),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Log in to get notified',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
