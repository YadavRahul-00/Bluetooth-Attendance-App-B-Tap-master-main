import 'package:cloud_firestore/cloud_firestore.dart';

class AllowlistService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Checks if the given email is in the allowedTeachers collection.
  Future<bool> isTeacherEmailAllowed(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection('allowedTeachers')
          .where('email', isEqualTo: email)
          .get();
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking teacher allowlist: $e');
      return false;
    }
  }

  /// Checks if the given email is in the allowedStudents collection.
  Future<bool> isStudentEmailAllowed(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection('allowedStudents')
          .where('email', isEqualTo: email)
          .get();
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking student allowlist: $e');
      return false;
    }
  }

  /// General method to check allowlist based on role.
  Future<bool> isEmailAllowed(String email, String role) async {
    if (role.toLowerCase() == 'teacher') {
      return await isTeacherEmailAllowed(email);
    } else if (role.toLowerCase() == 'student') {
      return await isStudentEmailAllowed(email);
    }
    return false;
  }
}
