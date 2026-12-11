import 'package:flutter/material.dart';

class GuestFilterScreen extends StatefulWidget {
  final List<Map<String, dynamic>> allRooms;
  final String initialBuilding;
  final String? initialCapacity;
  final bool initialAvailableOnly;
  final bool initialHasProjector;

  const GuestFilterScreen({
    super.key,
    required this.allRooms,
    this.initialBuilding = 'Main',
    this.initialCapacity,
    this.initialAvailableOnly = false,
    this.initialHasProjector = false,
  });

  @override
  State<GuestFilterScreen> createState() => _GuestFilterScreenState();
}

class _GuestFilterScreenState extends State<GuestFilterScreen> {
  final _searchController = TextEditingController();
  late String _selectedBuilding;
  String? _selectedCapacity;
  late bool _availableOnly;
  late bool _hasProjector;

  final List<String> _buildings = ['Main', 'Engineering', 'Library'];
  final List<String> _capacities = ['10-20', '20-40', '40+'];

  @override
  void initState() {
    super.initState();
    _selectedBuilding = widget.initialBuilding;
    _selectedCapacity = widget.initialCapacity;
    _availableOnly = widget.initialAvailableOnly;
    _hasProjector = widget.initialHasProjector;
  }

  List<Map<String, dynamic>> get _matchingRooms {
    final query = _searchController.text.trim().toLowerCase();
    return widget.allRooms.where((room) {
      if (query.isNotEmpty) {
        final name = (room['name'] as String).toLowerCase();
        final code = (room['code'] as String).toLowerCase();
        final building = (room['building'] as String).toLowerCase();
        if (!name.contains(query) &&
            !code.contains(query) &&
            !building.contains(query)) {
          return false;
        }
      }

      if (room['building'] != _selectedBuilding) return false;

      if (_selectedCapacity != null) {
        final int seats = room['seats'] as int;
        if (_selectedCapacity == '10-20' && (seats < 10 || seats > 20)) {
          return false;
        }
        if (_selectedCapacity == '20-40' && (seats < 20 || seats > 40)) {
          return false;
        }
        if (_selectedCapacity == '40+' && seats <= 40) {
          return false;
        }
      }

      if (_availableOnly && !(room['isAvailable'] as bool? ?? false)) return false;
      if (_hasProjector && !(room['hasProjector'] as bool)) return false;

      return true;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF243EA8) : const Color(0xFFECEEFE),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF1F2937),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matchingRooms;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Title & Close Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Find a room',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF4B5563)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Search Input
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Room number or building',
                  hintStyle: const TextStyle(color: Color(0xFF6B7280)),
                  filled: true,
                  fillColor: const Color(0xFFEEF0F6),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Building Section
              const Text(
                'Building',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _buildings.map((building) {
                  return _buildFilterChip(
                    label: building,
                    isSelected: _selectedBuilding == building,
                    onTap: () => setState(() => _selectedBuilding = building),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Capacity Section
              const Text(
                'Capacity',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _capacities.map((cap) {
                  final isSelected = _selectedCapacity == cap;
                  return _buildFilterChip(
                    label: cap,
                    isSelected: isSelected,
                    onTap: () => setState(() {
                      _selectedCapacity = isSelected ? null : cap;
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Show Only Section
              const Text(
                'Show only',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildFilterChip(
                    label: 'Available now',
                    isSelected: _availableOnly,
                    onTap: () =>
                        setState(() => _availableOnly = !_availableOnly),
                  ),
                  _buildFilterChip(
                    label: 'Has projector',
                    isSelected: _hasProjector,
                    onTap: () => setState(() => _hasProjector = !_hasProjector),
                  ),
                ],
              ),

              const Spacer(),

              // Bottom CTA ("Show X rooms")
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, {
                      'building': _selectedBuilding,
                      'capacity': _selectedCapacity,
                      'availableOnly': _availableOnly,
                      'hasProjector': _hasProjector,
                      'query': _searchController.text.trim(),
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
                  child: Text(
                    'Show ${matches.length} ${matches.length == 1 ? 'room' : 'rooms'}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
