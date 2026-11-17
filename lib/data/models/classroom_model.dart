import 'package:cloud_firestore/cloud_firestore.dart';

class ClassroomModel {
  final String roomId;
  final String roomName;
  final String building;
  final int floor;
  final int capacity;
  final bool hasProjector;
  final bool isAvailable;
  final String? currentBookingId;
  final DateTime? currentBookingEnd;

  ClassroomModel({
   required this.roomId,
   required this.roomName,
   required this.building,
   required this.floor,
   required this.capacity,
   required this.hasProjector,
   required this.isAvailable,
   required this.currentBookingId,
   required this.currentBookingEnd,
});

  factory ClassroomModel.fromMap(Map<String, dynamic> map, String id){
    return ClassroomModel(
      roomId: id,
      roomName: map['room_name'] ?? 'Unkown Room',
      building: map['building'] ?? 'Unknown Building',
      floor: map['floor'] ?? 0,
      capacity: map['capacity'] ?? 0,
      hasProjector: map['has_projector'] ?? false,
      isAvailable: map['is_available'] ?? true,
      currentBookingId: map['current_booking_id'],
      currentBookingEnd: map['current_booking_end'] != null ? (map['current_booking_end'] as Timestamp).toDate() : null,
    );
  }
  int get minutesRemaining{
    if(currentBookingEnd == null) return 0;
    final discrepancy = currentBookingEnd!.difference(DateTime.now());
    return discrepancy.inMinutes > 0 ? discrepancy.inMinutes : 0;
  }
}