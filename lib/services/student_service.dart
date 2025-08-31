import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/internship.dart';

class StudentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get internships from approved companies only
  Stream<List<Internship>> getAvailableInternships() {
    return _firestore.collection('internships').snapshots().asyncMap(
      (internshipSnapshot) async {
        List<Internship> internships = [];
        
        for (var doc in internshipSnapshot.docs) {
          // Get company details for each internship
          final companyDoc = await _firestore
              .collection('companies')
              .doc(doc.data()['companyId'])
              .get();
          
          // Only include internships from approved companies
          if (companyDoc.exists && companyDoc.data()?['isApproved'] == true) {
            internships.add(Internship.fromMap(doc.data(), doc.id));
          }
        }
        
        return internships;
      },
    );
  }
}
