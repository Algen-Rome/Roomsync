import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddRoomScreen extends StatefulWidget {
  const AddRoomScreen({super.key});

  @override
  State<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends State<AddRoomScreen> {
  final _codeCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _buildingCtrl = TextEditingController();
  final _seatsCtrl = TextEditingController(text: '40');
  final _noteCtrl = TextEditingController(text: 'Available now');
  final _equipmentCtrl = TextEditingController(text: 'Aircon, Whiteboard');

  String _floor = '1st Floor';
  String _status = 'Available';
  bool _isSaving = false;

  final List<String> _floors = [
    '1st Floor',
    '2nd Floor',
    '3rd Floor',
    '4th Floor',
  ];

  final List<String> _statuses = ['Available', 'Occupied', 'Soon'];

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _buildingCtrl.dispose();
    _seatsCtrl.dispose();
    _noteCtrl.dispose();
    _equipmentCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveRoom() async {
    final code = _codeCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    final building = _buildingCtrl.text.trim();

    if (code.isEmpty || name.isEmpty || building.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter room code, room name, and building.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final equipmentList = _equipmentCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    await FirebaseFirestore.instance.collection('rooms').doc(code).set({
      'code': code,
      'name': name,
      'building': building,
      'floor': _floor,
      'seats': int.tryParse(_seatsCtrl.text.trim()) ?? 40,
      'status': _status,
      'note': _noteCtrl.text.trim().isEmpty
          ? 'Available now'
          : _noteCtrl.text.trim(),
      'equipment': equipmentList,
    });

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name saved to campus rooms!'),
        backgroundColor: const Color(0xFF047857),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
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
                    'Add campus room',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildField('Room code', _codeCtrl, 'e.g., CL-1 or 201'),
              const SizedBox(height: 14),
              _buildField('Room name', _nameCtrl, 'e.g., Computer Lab 1'),
              const SizedBox(height: 14),
              _buildField('Building', _buildingCtrl, 'e.g., IT Building'),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _buildDropdownField(
                      'Floor',
                      _floor,
                      _floors,
                      (v) => setState(() => _floor = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdownField(
                      'Status',
                      _status,
                      _statuses,
                      (v) => setState(() => _status = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildField(
                'Seat capacity',
                _seatsCtrl,
                '40',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 14),
              _buildField(
                'Availability note',
                _noteCtrl,
                'e.g., Free until 3:00 PM',
              ),
              const SizedBox(height: 14),
              _buildField(
                'Equipment (comma-separated)',
                _equipmentCtrl,
                'e.g., 35 PCs, Projector, Aircon',
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveRoom,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF243EA8),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _isSaving ? 'Saving...' : 'Save campus room',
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

  Widget _buildField(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            filled: true,
            fillColor: const Color(0xFFEEF0F6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF0F6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: items
                  .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
