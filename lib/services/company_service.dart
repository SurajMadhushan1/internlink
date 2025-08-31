import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/company.dart';
import '../models/internship.dart';

class CompanyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current company
  Future<Company?> getCurrentCompany() async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) return null;

      // First check if the user is a company in users collection
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists || userDoc.data()?['role'] != 'company') return null;

      // Then get the company profile from companies collection
      final companyDoc = await _firestore.collection('companies').doc(user.uid).get();
      if (!companyDoc.exists) return null;

      return Company.fromMap(companyDoc.data()!, companyDoc.id);
    } catch (e) {
      print('Error getting current company: $e');
      return null;
    }
  }

  // Update company profile
  Future<void> updateCompanyProfile({
    required String companyName,
    required String companyEmail,
    String? companyPhone,
    String? companyLogo,
    required String companyDescription,
    required String companyLocation,
    String? companyWebsite,
    String? linkedinProfile,
    required List<String> industries,
    required int employeeCount,
    required DateTime foundedDate,
  }) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final updates = {
        'companyName': companyName,
        'companyEmail': companyEmail,
        'companyPhone': companyPhone,
        'companyLogo': companyLogo,
        'companyDescription': companyDescription,
        'companyLocation': companyLocation,
        'companyWebsite': companyWebsite,
        'linkedinProfile': linkedinProfile,
        'industries': industries,
        'employeeCount': employeeCount,
        'foundedDate': foundedDate,
      };

      // Update company profile in companies collection
      await _firestore
          .collection('companies')
          .doc(user.uid)
          .update(updates);
    } catch (e) {
      print('Error updating company profile: $e');
      rethrow;
    }
  }

  // Create initial company profile
  Future<void> createCompanyProfile({
    required String companyName,
    required String companyEmail,
    String? companyPhone,
    String? companyLogo,
    required String companyDescription,
    required String companyLocation,
    String? companyWebsite,
    String? linkedinProfile,
    required List<String> industries,
    required int employeeCount,
    required DateTime foundedDate,
  }) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final company = Company(
        id: user.uid,
        companyName: companyName,
        companyEmail: companyEmail,
        companyPhone: companyPhone,
        companyLogo: companyLogo,
        companyDescription: companyDescription,
        companyLocation: companyLocation,
        companyWebsite: companyWebsite,
        linkedinProfile: linkedinProfile,
        industries: industries,
        employeeCount: employeeCount,
        foundedDate: foundedDate,
      );

      // Create company profile in companies collection
      await _firestore
          .collection('companies')
          .doc(user.uid)
          .set(company.toMap());

      // Update user role in users collection
      await _firestore.collection('users').doc(user.uid).update({
        'role': 'company'
      });
    } catch (e) {
      print('Error creating company profile: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Create internship posting
  Future<String?> createInternship(Internship internship) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) throw Exception('User not found');
      
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists || userDoc.data()?['role'] != 'company') {
        throw Exception('Only companies can post internships.');
      }

      final company = await getCurrentCompany();
      if (company == null) throw Exception('Company profile not found');
      if (!company.isApproved) {
        throw Exception('Your company must be approved before posting internships.');
      }

      final docRef = await _firestore.collection('internships').add(internship.toMap());
      return docRef.id;
    } catch (e) {
      print('Error creating internship: $e');
      rethrow;
    }
  }

  // Get all internships for current company
  Stream<List<Internship>> getCompanyInternships() {
    final User? user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('internships')
        .where('companyId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Internship.fromMap(doc.data(), doc.id))
            .toList());
  }
}
