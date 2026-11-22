import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileAvatar extends StatefulWidget {
  final String initials;
  final double radius;
  final bool allowEdit;

  const ProfileAvatar({
    super.key,
    required this.initials,
    this.radius = 36,
    this.allowEdit = true,
  });

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  bool _isUploading = false;

  Future<void> _pickAndSavePhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !widget.allowEdit) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 256,
      maxHeight: 256,
      imageQuality: 65,
    );
    if (picked == null) return;

    setState(() => _isUploading = true);

    final bytes = await picked.readAsBytes();
    final base64Photo = base64Encode(bytes);

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({'photoBase64': base64Photo}, SetOptions(merge: true));

    if (mounted) {
      setState(() => _isUploading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return _buildFallbackCircle();
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() as Map<String, dynamic>?;
        final base64Str = data?['photoBase64'] as String?;

        ImageProvider? imageProvider;
        if (base64Str != null && base64Str.isNotEmpty) {
          imageProvider = MemoryImage(base64Decode(base64Str));
        }

        return GestureDetector(
          onTap: widget.allowEdit && !_isUploading ? _pickAndSavePhoto : null,
          child: Stack(
            children: [
              CircleAvatar(
                radius: widget.radius,
                backgroundColor: const Color(0xFF243EA8),
                backgroundImage: imageProvider,
                child: _isUploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : imageProvider == null
                        ? Text(
                            widget.initials,
                            style: TextStyle(
                              fontSize: widget.radius * 0.55,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          )
                        : null,
              ),
              if (widget.allowEdit)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF243EA8),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 13,
                      color: Color(0xFF243EA8),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFallbackCircle() {
    return CircleAvatar(
      radius: widget.radius,
      backgroundColor: const Color(0xFF243EA8),
      child: Text(
        widget.initials,
        style: TextStyle(
          fontSize: widget.radius * 0.55,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
