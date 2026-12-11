import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'room_details_screen.dart';

class FindRoomScreen extends StatefulWidget {
  final String initialBuilding;
  final String initialFloor;

  const FindRoomScreen({
    super.key,
    required this.initialBuilding,
    required this.initialFloor,
  });

  @override
  State<FindRoomScreen> createState() => _FindRoomScreenState();
}

class _FindRoomScreenState extends State<FindRoomScreen> {
  late String _selectedBuilding;
  late String _selectedFloor;
  String _selectedStatus = 'All';
  int _minSeats = 0;
  final Set<String> _selectedEquipment = {};

  final List<String> _statusOptions = ['All', 'Available', 'Soon'];
  final List<int> _seatOptions = [0, 20, 30, 40];

  @override
  void initState() {
    super.initState();
    _selectedBuilding = widget.initialBuilding;
    _selectedFloor = widget.initialFloor;
  }

  bool get _hasActiveCriteria =>
      _selectedBuilding != 'All' ||
      _selectedFloor != 'All' ||
      _selectedStatus != 'All' ||
      _minSeats > 0 ||
      _selectedEquipment.isNotEmpty;

  List<String> _matchedCriteriaFor(Map<String, dynamic> room) {
    final matched = <String>[];
    if (_selectedBuilding != 'All' &&
        '${room['building'] ?? ''}'.trim() == _selectedBuilding) {
      matched.add(_selectedBuilding);
    }
    if (_selectedFloor != 'All' &&
        '${room['floor'] ?? ''}'.trim() == _selectedFloor) {
      matched.add(_selectedFloor);
    }
    if (_selectedStatus != 'All' &&
        '${room['status'] ?? ''}'.trim() == _selectedStatus) {
      matched.add(_selectedStatus);
    }
    final seats = int.tryParse('${room['seats'] ?? 0}') ?? 0;
    if (_minSeats > 0 && seats >= _minSeats) {
      matched.add('$_minSeats+ seats');
    }
    final rawEquip = room['equipment'];
    final roomEquip = rawEquip is List
        ? rawEquip.map((e) => e.toString().toLowerCase()).toSet()
        : <String>{};
    for (final req in _selectedEquipment) {
      if (roomEquip.contains(req.toLowerCase())) {
        matched.add(req);
      }
    }
    return matched;
  }

  int get _totalActiveCriteriaCount {
    int count = 0;
    if (_selectedBuilding != 'All') count++;
    if (_selectedFloor != 'All') count++;
    if (_selectedStatus != 'All') count++;
    if (_minSeats > 0) count++;
    count += _selectedEquipment.length;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('rooms').snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];

        final buildings = <String>{
          'All',
          ...docs
              .map(
                (d) => '${(d.data() as Map<String, dynamic>)['building'] ?? ''}'
                    .trim(),
              )
              .where((b) => b.isNotEmpty),
        }.toList();

        final floors = <String>{
          'All',
          ...docs
              .map(
                (d) => '${(d.data() as Map<String, dynamic>)['floor'] ?? ''}'
                    .trim(),
              )
              .where((f) => f.isNotEmpty),
        }.toList();

        final allEquipment = <String>{
          'Aircon',
          'Whiteboard',
          'Projector',
          'Smart TV',
          'Desktop PCs',
          'Wi-Fi',
          for (final d in docs)
            if ((d.data() as Map<String, dynamic>)['equipment'] is List)
              ...((d.data() as Map<String, dynamic>)['equipment'] as List)
                  .map((e) => e.toString().trim())
                  .where((e) => e.isNotEmpty),
        }.toList();

        final allRooms = docs
            .map((d) => d.data() as Map<String, dynamic>)
            .toList();

        final totalCriteria = _totalActiveCriteriaCount;
        final exactMatches = <Map<String, dynamic>>[];
        final partialMatches = <MapEntry<Map<String, dynamic>, List<String>>>[];

        if (totalCriteria == 0) {
          exactMatches.addAll(allRooms);
        } else {
          for (final room in allRooms) {
            final matched = _matchedCriteriaFor(room);
            if (matched.length == totalCriteria) {
              exactMatches.add(room);
            } else if (matched.isNotEmpty) {
              partialMatches.add(MapEntry(room, matched));
            }
          }
          partialMatches.sort(
            (a, b) => b.value.length.compareTo(a.value.length),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 12.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Multi-criteria room finder',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      if (_hasActiveCriteria)
                        GestureDetector(
                          onTap: () => setState(() {
                            _selectedBuilding = 'All';
                            _selectedFloor = 'All';
                            _selectedStatus = 'All';
                            _minSeats = 0;
                            _selectedEquipment.clear();
                          }),
                          child: const Text(
                            'Clear all',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF243EA8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24.0, 4.0, 24.0, 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionLabel('Building'),
                        const SizedBox(height: 8),
                        _buildChoiceChips(
                          buildings,
                          _selectedBuilding,
                          (v) => setState(() => _selectedBuilding = v),
                        ),
                        const SizedBox(height: 16),
                        _buildSectionLabel('Floor'),
                        const SizedBox(height: 8),
                        _buildChoiceChips(
                          floors,
                          _selectedFloor,
                          (v) => setState(() => _selectedFloor = v),
                        ),
                        const SizedBox(height: 16),
                        _buildSectionLabel('Availability status'),
                        const SizedBox(height: 8),
                        _buildChoiceChips(
                          _statusOptions,
                          _selectedStatus,
                          (v) => setState(() => _selectedStatus = v),
                        ),
                        const SizedBox(height: 16),
                        _buildSectionLabel('Minimum seat capacity'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _seatOptions.map((seats) {
                            final isSelected = _minSeats == seats;
                            return GestureDetector(
                              onTap: () => setState(() => _minSeats = seats),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF243EA8)
                                      : const Color(0xFFEEF0F6),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  seats == 0 ? 'Any' : '$seats+ seats',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF374151),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        _buildSectionLabel('Required equipment'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: allEquipment.map((equip) {
                            final isSelected = _selectedEquipment.contains(
                              equip,
                            );
                            return FilterChip(
                              label: Text(equip),
                              selected: isSelected,
                              selectedColor: const Color(0xFF243EA8),
                              checkmarkColor: Colors.white,
                              backgroundColor: const Color(0xFFEEF0F6),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF374151),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide.none,
                              ),
                              onSelected: (val) => setState(() {
                                if (val) {
                                  _selectedEquipment.add(equip);
                                } else {
                                  _selectedEquipment.remove(equip);
                                }
                              }),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 22),
                        const Divider(color: Color(0xFFE5E7EB)),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 18,
                              color: Color(0xFF243EA8),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              totalCriteria == 0
                                  ? 'All suggested rooms (${exactMatches.length})'
                                  : 'Suggested — Matches all criteria (${exactMatches.length})',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (exactMatches.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: const Text(
                              'No room matches every single criterion. Check the partial matches below!',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          )
                        else
                          ...exactMatches.map(
                            (room) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _buildRoomSuggestionCard(
                                room,
                                badgeText: totalCriteria > 0
                                    ? 'Matches all criteria'
                                    : null,
                                isExact: true,
                              ),
                            ),
                          ),
                        if (totalCriteria > 0) ...[
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              const Icon(
                                Icons.tune_rounded,
                                size: 18,
                                color: Color(0xFFB45309),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Matches at least 1 criterion (${partialMatches.length})',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF111827),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (partialMatches.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                              ),
                              child: const Text(
                                'No partial matches found for the selected filters.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            )
                          else
                            ...partialMatches.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _buildRoomSuggestionCard(
                                  entry.key,
                                  badgeText:
                                      'Matched: ${entry.value.join(', ')}',
                                  isExact: false,
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context, {
                                'building': 'All',
                                'floor': 'All',
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF243EA8),
                              side: const BorderSide(color: Color(0xFFD1D5DB)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Reset',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context, {
                                'building': _selectedBuilding,
                                'floor': _selectedFloor,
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
                              'Apply to Home',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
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

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Color(0xFF111827),
      ),
    );
  }

  Widget _buildChoiceChips(
    List<String> options,
    String selectedValue,
    ValueChanged<String> onSelect,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final isSelected = selectedValue == opt;
        return GestureDetector(
          onTap: () => onSelect(opt),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF243EA8)
                  : const Color(0xFFEEF0F6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              opt,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF374151),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRoomSuggestionCard(
    Map<String, dynamic> room, {
    String? badgeText,
    required bool isExact,
  }) {
    final status = '${room['status'] ?? 'Available'}';
    final isAvail = status == 'Available';
    final equipList = room['equipment'] is List
        ? (room['equipment'] as List).join(' · ')
        : '';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => RoomDetailsScreen(room: room)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isExact && badgeText != null
                ? const Color(0xFF243EA8).withValues(alpha: 0.45)
                : const Color(0xFFE5E7EB),
            width: isExact && badgeText != null ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${room['name'] ?? ''}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isAvail
                        ? const Color(0xFFD1FAE5)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isAvail
                          ? const Color(0xFF047857)
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${room['building'] ?? ''} · ${room['floor'] ?? ''} · ${room['seats'] ?? 40} seats',
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
            if (equipList.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                equipList,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Color(0xFF4B5563)),
              ),
            ],
            if (badgeText != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isExact
                      ? const Color(0xFFEEF2FF)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isExact
                        ? const Color(0xFF243EA8)
                        : const Color(0xFFB45309),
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
