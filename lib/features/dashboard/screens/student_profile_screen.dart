import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notifications_screen.dart';
import 'saved_rooms_screen.dart';
import 'profile_sub_screens.dart';
import 'profile_avatar.dart';

class StudentProfileScreen extends StatefulWidget {
  final List<Map<String, dynamic>> allRooms;

  const StudentProfileScreen({super.key, required this.allRooms});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  String _fullName = '';
  String _yearSection = 'BSIT 3-A';
  bool _roomFreeAlerts = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!mounted) return;
    final data = doc.data();
    setState(() {
      _fullName = (data?['fullName'] as String?)?.trim().isNotEmpty == true
          ? data!['fullName']
          : (user.email?.split('@').first ?? 'Student');
      _yearSection =
          (data?['yearSection'] as String?)?.trim().isNotEmpty == true
          ? data!['yearSection']
          : 'BSIT 3-A';
      _roomFreeAlerts = data?['roomFreeAlerts'] ?? true;
      _isLoading = false;
    });
  }

  Future<void> _saveUserUpdates(Map<String, dynamic> updates) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set(updates, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF243EA8)),
      );
    }

    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    final initials = _fullName
        .split(' ')
        .where((e) => e.isNotEmpty)
        .map((e) => e[0])
        .take(2)
        .join()
        .toUpperCase();

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24.0, 28.0, 24.0, 24.0),
            color: const Color(0xFFECEEFE),
            child: Column(
              children: [
                ProfileAvatar(
                  initials: initials.isEmpty ? 'ST' : initials,
                  radius: 36,
                ),
                const SizedBox(height: 12),
                Text(
                  _fullName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDE3FA),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'STUDENT · $_yearSection',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF243EA8),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 8.0,
            ),
            child: Column(
              children: [
                _ProfileRow(
                  icon: Icons.edit_outlined,
                  title: 'Edit profile',
                  onTap: () async {
                    final result = await Navigator.push<Map<String, String>>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(
                          initialName: _fullName,
                          initialYearSection: _yearSection,
                        ),
                      ),
                    );
                    if (result != null) {
                      final newName = result['name']!.trim();
                      final newSec = result['yearSection']!.trim();
                      setState(() {
                        if (newName.isNotEmpty) _fullName = newName;
                        if (newSec.isNotEmpty) _yearSection = newSec;
                      });
                      await _saveUserUpdates({
                        'fullName': _fullName,
                        'yearSection': _yearSection,
                      });
                    }
                  },
                ),
                const Divider(color: Color(0xFFF3F4F6)),
                _ProfileRow(
                  icon: Icons.bookmark_border_rounded,
                  title: 'Saved rooms',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SavedRoomsScreen(allRooms: widget.allRooms),
                      ),
                    );
                  },
                ),
                const Divider(color: Color(0xFFF3F4F6)),
                _ProfileRow(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            NotificationsScreen(allRooms: widget.allRooms),
                      ),
                    );
                  },
                ),
                const Divider(color: Color(0xFFF3F4F6)),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFECEEFE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.campaign_outlined,
                      size: 18,
                      color: Color(0xFF243EA8),
                    ),
                  ),
                  title: const Text(
                    'Room-free alerts',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                  subtitle: const Text(
                    'Notify me when a room opens',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                  activeTrackColor: const Color(0xFF243EA8),
                  value: _roomFreeAlerts,
                  onChanged: (v) {
                    setState(() => _roomFreeAlerts = v);
                    _saveUserUpdates({'roomFreeAlerts': v});
                  },
                ),
                const Divider(color: Color(0xFFF3F4F6)),
                _ProfileRow(
                  icon: Icons.lock_outline_rounded,
                  title: 'Change password',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordScreen(),
                      ),
                    );
                  },
                ),
                const Divider(color: Color(0xFFF3F4F6)),
                _ProfileRow(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SettingsNotificationsScreen(),
                      ),
                    );
                  },
                ),
                const Divider(color: Color(0xFFF3F4F6)),
                _ProfileRow(
                  icon: Icons.logout_rounded,
                  title: 'Log out',
                  isDestructive: true,
                  onTap: () => showLogoutConfirmationDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isDestructive
              ? const Color(0xFFFEE2E2)
              : const Color(0xFFECEEFE),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isDestructive
              ? const Color(0xFFB91C1C)
              : const Color(0xFF243EA8),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: isDestructive
              ? const Color(0xFFB91C1C)
              : const Color(0xFF111827),
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: Color(0xFF9CA3AF),
      ),
    );
  }
}
