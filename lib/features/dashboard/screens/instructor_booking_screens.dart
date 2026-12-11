import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReserveRoomFormScreen extends StatefulWidget {
  const ReserveRoomFormScreen({super.key});

  @override
  State<ReserveRoomFormScreen> createState() => _ReserveRoomFormScreenState();
}

class _ReserveRoomFormScreenState extends State<ReserveRoomFormScreen> {
  String? _selectedRoomId;
  DateTime _selectedDate = DateTime.now();
  String _selectedTimeSlot = '08:00 - 10:00 AM';
  final _purposeController = TextEditingController();

  final List<String> _timeSlots = const [
    '07:00 - 09:00 AM',
    '08:00 - 10:00 AM',
    '09:00 - 11:00 AM',
    '10:00 - 12:00 PM',
    '01:00 - 03:00 PM',
    '02:00 - 04:00 PM',
    '03:00 - 05:00 PM',
    '05:00 - 07:00 PM',
    '07:00 - 09:00 PM',
  ];

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}';

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('rooms').snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final rooms = docs.map((d) {
          final data = d.data() as Map<String, dynamic>;
          return {
            'id': d.id,
            'code': '${data['code'] ?? d.id}',
            'name': '${data['name'] ?? d.id}',
            'building': '${data['building'] ?? ''}',
          };
        }).toList();

        if (rooms.isNotEmpty &&
            (_selectedRoomId == null ||
                !rooms.any((r) => r['id'] == _selectedRoomId))) {
          _selectedRoomId = rooms.first['id'];
        }

        final selectedRoom = rooms.firstWhere(
          (r) => r['id'] == _selectedRoomId,
          orElse: () => {'id': '', 'code': '', 'name': '', 'building': ''},
        );

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                      const Text(
                        'Reserve a room',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Select room',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  if (rooms.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'No rooms in Firestore yet. Add rooms first.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF0F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedRoomId,
                          isExpanded: true,
                          items: rooms
                              .map(
                                (r) => DropdownMenuItem<String>(
                                  value: r['id'],
                                  child: Text(
                                    '${r['name']} (${r['building']})',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _selectedRoomId = v),
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),
                  const Text(
                    'Date',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF0F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dateStr,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: Color(0xFF243EA8),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Time slot',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF0F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedTimeSlot,
                        isExpanded: true,
                        items: _timeSlots
                            .map(
                              (slot) => DropdownMenuItem(
                                value: slot,
                                child: Text(
                                  slot,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _selectedTimeSlot = v);
                          }
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),
                  const Text(
                    'Subject / Purpose',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _purposeController,
                    decoration: InputDecoration(
                      hintText: 'e.g., IT 301 · Mobile Development',
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFEEF0F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: rooms.isEmpty
                          ? null
                          : () {
                              final purpose = _purposeController.text.trim();
                              if (purpose.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please enter the subject or purpose.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              Navigator.pop(context, {
                                'room': selectedRoom['name'],
                                'code': selectedRoom['code'],
                                'schedule': '$dateStr · $_selectedTimeSlot',
                                'purpose': purpose,
                                'status': 'Pending',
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
                        'Submit request',
                        style: TextStyle(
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
      },
    );
  }
}

class ReservationDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> reservation;

  const ReservationDetailsScreen({super.key, required this.reservation});

  @override
  Widget build(BuildContext context) {
    final status = '${reservation['status'] ?? 'Pending'}';
    final isApproved = status == 'Approved';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 24.0),
              color: const Color(0xFF243EA8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${reservation['room'] ?? 'Room'}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${reservation['schedule'] ?? ''}',
                    style: const TextStyle(
                      color: Color(0xFFDBEAFE),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isApproved
                          ? const Color(0xFFD1FAE5)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isApproved
                            ? const Color(0xFF047857)
                            : const Color(0xFFB45309),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Purpose',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${reservation['purpose'] ?? ''}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 0, 24.0, 24.0),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, 'cancel'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB91C1C),
                    side: const BorderSide(color: Color(0xFFFCA5A5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Cancel reservation',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportRoomIssueScreen extends StatefulWidget {
  const ReportRoomIssueScreen({super.key});

  @override
  State<ReportRoomIssueScreen> createState() => _ReportRoomIssueScreenState();
}

class _ReportRoomIssueScreenState extends State<ReportRoomIssueScreen> {
  String? _selectedRoom;
  String _selectedIssue = 'Aircon / Ventilation';
  final _descController = TextEditingController();

  final List<String> _issueTypes = [
    'Aircon / Ventilation',
    'Projector / Display',
    'Lighting / Electrical',
    'Chairs / Furniture',
    'Other',
  ];

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('rooms').snapshots(),
      builder: (context, snapshot) {
        final roomNames = snapshot.hasData
            ? snapshot.data!.docs
                  .map(
                    (d) =>
                        '${(d.data() as Map<String, dynamic>)['name'] ?? d.id}',
                  )
                  .toList()
            : <String>[];

        if (roomNames.isNotEmpty &&
            (_selectedRoom == null || !roomNames.contains(_selectedRoom))) {
          _selectedRoom = roomNames.first;
        }

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                      const Text(
                        'Report room issue',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Room',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  if (roomNames.isEmpty)
                    const Text(
                      'No rooms available in Firestore.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF0F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedRoom,
                          isExpanded: true,
                          items: roomNames
                              .map(
                                (r) => DropdownMenuItem<String>(
                                  value: r,
                                  child: Text(r),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _selectedRoom = v),
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),
                  const Text(
                    'Issue type',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF0F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedIssue,
                        isExpanded: true,
                        items: _issueTypes
                            .map(
                              (t) => DropdownMenuItem<String>(
                                value: t,
                                child: Text(t),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedIssue = v!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Describe the issue in the room...',
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFEEF0F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _selectedRoom == null
                          ? null
                          : () async {
                              final user = FirebaseAuth.instance.currentUser;
                              await FirebaseFirestore.instance
                                  .collection('issue_reports')
                                  .add({
                                    'room': _selectedRoom,
                                    'issueType': _selectedIssue,
                                    'description': _descController.text.trim(),
                                    'reportedBy': user?.email ?? 'Instructor',
                                    'reporterId': user?.uid ?? '',
                                    'status': 'Open',
                                    'createdAt': FieldValue.serverTimestamp(),
                                  });
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Issue report submitted!'),
                                  backgroundColor: Color(0xFF047857),
                                ),
                              );
                              Navigator.pop(context);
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
                        'Submit report',
                        style: TextStyle(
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
      },
    );
  }
}
