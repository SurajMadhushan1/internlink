import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/company.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all companies for admin review
  Stream<List<Company>> getAllCompanies() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'company')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Company.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Approve company
  Future<void> approveCompany(String companyId) async {
    try {
      await _firestore.collection('users').doc(companyId).update({
        'isApproved': true,
      });
    } catch (e) {
      print('Error approving company: $e');
      rethrow;
    }
  }

  // Reject company
  Future<void> rejectCompany(String companyId) async {
    try {
      await _firestore.collection('users').doc(companyId).update({
        'isApproved': false,
      });
    } catch (e) {
      print('Error rejecting company: $e');
      rethrow;
    }
  }
}
