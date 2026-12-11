import 'package:flutter/material.dart';
import 'find_room_screen.dart';
import 'room_details_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> allRooms;

  const SearchResultsScreen({super.key, required this.allRooms});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final _searchController = TextEditingController();
  String _selectedBuilding = 'All';
  String _selectedFloor = 'All';

  List<Map<String, dynamic>> get _filteredRooms {
    final query = _searchController.text.trim().toLowerCase();
    return widget.allRooms.where((room) {
      if (query.isNotEmpty) {
        final name = '${room['name'] ?? ''}'.toLowerCase();
        final code = '${room['code'] ?? ''}'.toLowerCase();
        final building = '${room['building'] ?? ''}'.toLowerCase();
        final floor = '${room['floor'] ?? ''}'.toLowerCase();
        if (!name.contains(query) &&
            !code.contains(query) &&
            !building.contains(query) &&
            !floor.contains(query)) {
          return false;
        }
      }
      if (_selectedBuilding != 'All' &&
          '${room['building'] ?? ''}'.trim() != _selectedBuilding) {
        return false;
      }
      if (_selectedFloor != 'All' &&
          '${room['floor'] ?? ''}'.trim() != _selectedFloor) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _openFilterModal() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => FindRoomScreen(
          initialBuilding: _selectedBuilding,
          initialFloor: _selectedFloor,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _selectedBuilding = result['building'] ?? 'All';
        _selectedFloor = result['floor'] ?? 'All';
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filteredRooms;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111827),
            ),
            decoration: InputDecoration(
              hintText: 'Search room number or name',
              hintStyle: const TextStyle(color: Color(0xFF6B7280)),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF374151),
                size: 20,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Color(0xFF6B7280),
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFEEF0F6),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${results.length} ${results.length == 1 ? 'room' : 'rooms'} found',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              GestureDetector(
                onTap: _openFilterModal,
                child: const Text(
                  'Filter',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF243EA8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'No matching rooms',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _selectedBuilding = 'All';
                              _selectedFloor = 'All';
                            });
                          },
                          child: const Text(
                            'Reset search & filters',
                            style: TextStyle(color: Color(0xFF243EA8)),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final room = results[index];
                      final status = '${room['status'] ?? 'Available'}';
                      final bool isAvailable =
                          (room['isAvailable'] as bool?) ??
                          (status == 'Available');

                      final Color badgeBg = isAvailable
                          ? const Color(0xFFD1FAE5)
                          : const Color(0xFFFEE2E2);
                      final Color badgeText = isAvailable
                          ? const Color(0xFF047857)
                          : const Color(0xFFB91C1C);

                      final subtitle = '${room['subtitle'] ?? ''}'.isNotEmpty
                          ? '${room['subtitle']}'
                          : '${room['building'] ?? ''} · ${room['floor'] ?? ''}';

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RoomDetailsScreen(room: room),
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
                                    '${room['code'] ?? ''}',
                                    style: TextStyle(
                                      fontSize: 13,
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
                                      '${room['name'] ?? ''}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      subtitle,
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
                                  status,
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
        ],
      ),
    );
  }
}
