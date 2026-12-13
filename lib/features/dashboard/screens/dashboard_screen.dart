import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'room_details_screen.dart';
import 'find_room_screen.dart';
import 'search_results_screen.dart';
import 'my_schedule_screen.dart';
import 'notifications_screen.dart';
import 'student_profile_screen.dart';
import 'instructor_dashboard_screen.dart';
import '../../auth/screens/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedFloor = 'All';
  String _searchQuery = '';
  String _filterBuilding = 'All';
  int _selectedNavIndex = 0;
  Future<DocumentSnapshot>? _userDocFuture;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _userDocFuture = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final bool isGuest = user == null;

    if (!isGuest && _userDocFuture != null) {
      return FutureBuilder<DocumentSnapshot>(
        future: _userDocFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF243EA8)),
              ),
            );
          }
          final data = snapshot.data?.data() as Map<String, dynamic>?;
          if (data?['isArchived'] == true) {
            FirebaseAuth.instance.signOut();
            return Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Your account has been archived by an administrator.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => Navigator.of(
                          context,
                        ).popUntil((route) => route.isFirst),
                        child: const Text('Back to Login'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          if (data?['role'] == 'Instructor') {
            return const InstructorDashboardScreen();
          }
          return _buildStudentOrGuestScaffold(context, isGuest: false);
        },
      );
    }

    return _buildStudentOrGuestScaffold(context, isGuest: true);
  }

  Widget _buildStudentOrGuestScaffold(
    BuildContext context, {
    required bool isGuest,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('rooms').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF243EA8)),
            ),
          );
        }

        final liveRooms = snapshot.hasData
            ? snapshot.data!.docs
                  .map((doc) => doc.data() as Map<String, dynamic>)
                  .toList()
            : <Map<String, dynamic>>[];

        final filteredRooms = liveRooms.where((room) {
          final floor = '${room['floor'] ?? ''}';
          final building = '${room['building'] ?? ''}';
          final name = '${room['name'] ?? ''}';
          final code = '${room['code'] ?? ''}';

          final matchesFloor =
              _selectedFloor == 'All' || floor == _selectedFloor;
          final matchesBuilding =
              _filterBuilding == 'All' || building == _filterBuilding;
          final matchesSearch =
              _searchQuery.isEmpty ||
              name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              building.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              code.toLowerCase().contains(_searchQuery.toLowerCase());

          return matchesFloor && matchesBuilding && matchesSearch;
        }).toList();

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: !isGuest && _selectedNavIndex == 1
                ? SearchResultsScreen(allRooms: liveRooms)
                : !isGuest && _selectedNavIndex == 2
                ? const MyScheduleScreen()
                : !isGuest && _selectedNavIndex == 3
                ? StudentProfileScreen(allRooms: liveRooms)
                : _buildHomeBody(
                    context,
                    isGuest: isGuest,
                    liveRooms: liveRooms,
                    filteredRooms: filteredRooms,
                  ),
          ),
          bottomNavigationBar: isGuest ? null : _buildStudentBottomNav(),
        );
      },
    );
  }

  Widget _buildHomeBody(
    BuildContext context, {
    required bool isGuest,
    required List<Map<String, dynamic>> liveRooms,
    required List<Map<String, dynamic>> filteredRooms,
  }) {
    final dynamicFloors = <String>{
      'All',
      ...liveRooms
          .map((r) => '${r['floor'] ?? ''}'.trim())
          .where((f) => f.isNotEmpty),
    }.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              if (isGuest) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECEEFE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Guest Mode',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF243EA8),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: const Text(
                    'Log in',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF243EA8),
                    ),
                  ),
                ),
              ] else ...[
                IconButton(
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: Color(0xFF111827),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            NotificationsScreen(allRooms: liveRooms),
                      ),
                    );
                  },
                ),
                GestureDetector(
                  onTap: () => setState(() => _selectedNavIndex = 3),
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
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF0F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search,
                        color: Color(0xFF6B7280),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          onChanged: (val) =>
                              setState(() => _searchQuery = val),
                          decoration: const InputDecoration(
                            hintText: 'Search room or building',
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () async {
                  final result = await Navigator.push<Map<String, String>>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FindRoomScreen(
                        initialBuilding: _filterBuilding,
                        initialFloor: _selectedFloor,
                      ),
                    ),
                  );
                  if (result != null) {
                    setState(() {
                      _filterBuilding = result['building'] ?? 'All';
                      _selectedFloor = result['floor'] ?? 'All';
                    });
                  }
                },
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFF243EA8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            isGuest ? 'Available rooms' : 'Rooms right now',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            children: dynamicFloors.map((floor) {
              final isSelected = _selectedFloor == floor;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedFloor = floor),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF243EA8)
                          : const Color(0xFFEEF0F6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        floor,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF4B5563),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: filteredRooms.isEmpty
              ? _buildEmptyState(hasAnyRooms: liveRooms.isNotEmpty)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20.0, 0, 20.0, 24.0),
                  itemCount: filteredRooms.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final room = filteredRooms[index];
                    return _RoomCard(
                      room: room,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RoomDetailsScreen(room: room),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState({required bool hasAnyRooms}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: Color(0xFFECEEFE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.meeting_room_outlined,
                size: 38,
                color: Color(0xFF243EA8),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              hasAnyRooms ? 'No matching rooms' : 'No rooms added yet',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasAnyRooms
                  ? 'Try a different building, floor, or search term'
                  : 'Add campus rooms to the "rooms" collection in Firestore to see them live here.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            if (hasAnyRooms) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: 160,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedFloor = 'All';
                      _filterBuilding = 'All';
                      _searchQuery = '';
                    });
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
                    'Reset filter',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStudentBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedNavIndex,
        onTap: (index) => setState(() => _selectedNavIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF243EA8),
        unselectedItemColor: const Color(0xFF6B7280),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today_rounded),
            label: 'Schedule',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sentiment_satisfied_alt_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final Map<String, dynamic> room;
  final VoidCallback onTap;

  const _RoomCard({required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = '${room['status'] ?? 'Available'}';
    final isAvailable = status == 'Available';
    final isSoon = status == 'Soon';

    final badgeBg = isAvailable
        ? const Color(0xFFD1FAE5)
        : isSoon
        ? const Color(0xFFFEF3C7)
        : const Color(0xFFFEE2E2);
    final badgeText = isAvailable
        ? const Color(0xFF047857)
        : isSoon
        ? const Color(0xFFB45309)
        : const Color(0xFFB91C1C);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${room['code'] ?? ''}',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: badgeText,
                    ),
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
                    '${room['name'] ?? ''}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${room['building'] ?? ''} · ${room['seats'] ?? 0} seats',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${room['note'] ?? ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: badgeText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
