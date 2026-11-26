import 'package:cloud_firestore/cloud_firestore.dart';

/// Matches the SRS USERS entity:
/// UserID, FullName, Email, PhoneNumber, Role, Gender, DateOfBirth, CreatedAt
///
/// Note: passwords are handled entirely by Firebase Authentication and are
/// never stored in Firestore, per the SRS requirement (2.4 / Chapter 2.4).
class UserModel {
  final String userId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String role; // 'patient' or 'doctor'
  final String gender;
  final DateTime? dateOfBirth;
  final DateTime createdAt;

  UserModel({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.gender,
    this.dateOfBirth,
    required this.createdAt,
  });

  bool get isDoctor => role == 'doctor';
  bool get isPatient => role == 'patient';

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'role': role,
      'gender': gender,
      'dateOfBirth':
          dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['userId'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phoneNumber: map['phoneNumber'] as String? ?? '',
      role: map['role'] as String? ?? 'patient',
      gender: map['gender'] as String? ?? '',
      dateOfBirth: (map['dateOfBirth'] as Timestamp?)?.toDate(),
      createdAt:
          (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory UserModel.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserModel.fromMap({...data, 'userId': doc.id});
  }
}
