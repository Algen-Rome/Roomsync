class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String role;
  final List<String> monitoredRooms;
  final List<ScheduleItem> mySchedule;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.monitoredRooms,
    required this.mySchedule,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    final scheduleList = map['my_schedule'] as List? ?? [];
    List<ScheduleItem> parsedSchedule = scheduleList
        .map((item) => ScheduleItem.fromMap(item as Map<String, dynamic>))
        .toList();

    return UserModel(
      uid: id,
      fullName: map['full_name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'Student',
      monitoredRooms: List<String>.from(map['monitored_rooms'] ?? []),
      mySchedule: parsedSchedule,
    );
  }
  bool get isInstructor => role == 'Instructor';
}

class ScheduleItem{
  final String dayOfWeek;
  final String courseCode;
  final String courseName;
  final String assignedRoomId;
  final String startTime;
  final String endTime;

  ScheduleItem({
   required this.dayOfWeek,
   required this.courseCode,
   required this.courseName,
   required this.assignedRoomId,
   required this.startTime,
   required this.endTime,
});

  factory ScheduleItem.fromMap(Map<String, dynamic> map){
    return ScheduleItem(
      dayOfWeek: map['day_of_week'] ?? '',
      courseCode: map['course_code'] ?? '',
      courseName: map['course_name'] ?? '',
      assignedRoomId: map['assigned_room_id'] ?? '',
      startTime: map['start_time'] ?? '',
      endTime: map['end_time'] ?? '',
    );
  }
}
