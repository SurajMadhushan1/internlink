import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

import '../core/constants/app_constants.dart';

import '../models/application_model.dart';
import '../models/company_model.dart';
import '../models/internship_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // User operations
  static Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.exists ? UserModel.fromFirestore(doc) : null;
    } catch (e) {
      throw 'Failed to get user: ${e.toString()}';
    }
  }

  // Create a minimal user document if it doesn't exist
  static Future<UserModel> createUserFromFirebaseUser(
    fb_auth.User firebaseUser, {
    String role = AppConstants.roleUser,
  }) async {
    try {
      final ref = _db.collection('users').doc(firebaseUser.uid);
      final doc = await ref.get();
      if (!doc.exists) {
        final newUser = UserModel(
          uid: firebaseUser.uid,
          role: role,
          name: firebaseUser.displayName ?? '',
          email: firebaseUser.email ?? '',
          photoUrl: firebaseUser.photoURL,
          createdAt: DateTime.now(),
        );
        await ref.set(newUser.toFirestore());
        // If this is a company user, ensure a company document exists
        if (role == AppConstants.roleCompany) {
          final existing = await _db
              .collection('companies')
              .where('ownerUid', isEqualTo: firebaseUser.uid)
              .limit(1)
              .get();
          if (existing.docs.isEmpty) {
            await _db.collection('companies').add({
              'ownerUid': firebaseUser.uid,
              'name': firebaseUser.displayName ?? '',
              'description': '',
              'linkedinUrl': '',
              'isApproved': false,
              'naitaRecognized': false,
              'createdAt': Timestamp.now(),
            });
          }
        }
        return newUser;
      } else {
        final existingUser = UserModel.fromFirestore(doc);
        // If the caller indicates a company role and no company doc exists, ensure it
        if (role == AppConstants.roleCompany) {
          final existing = await _db
              .collection('companies')
              .where('ownerUid', isEqualTo: firebaseUser.uid)
              .limit(1)
              .get();
          if (existing.docs.isEmpty) {
            await _db.collection('companies').add({
              'ownerUid': firebaseUser.uid,
              'name': firebaseUser.displayName ?? existingUser.name,
              'description': '',
              'linkedinUrl': '',
              'isApproved': false,
              'naitaRecognized': false,
              'createdAt': Timestamp.now(),
            });
          }
        }
        return existingUser;
      }
    } catch (e) {
      throw 'Failed to create user: ${e.toString()}';
    }
  }

  static Future<void> updateUser(UserModel user) async {
    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .set(user.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      throw 'Failed to update user: ${e.toString()}';
    }
  }

  // Company operations
  static Future<CompanyModel?> getCompanyByOwner(String ownerUid) async {
    try {
      final query = await _db
          .collection('companies')
          .where('ownerUid', isEqualTo: ownerUid)
          .get();

      return query.docs.isNotEmpty
          ? CompanyModel.fromFirestore(query.docs.first)
          : null;
    } catch (e) {
      throw 'Failed to get company: ${e.toString()}';
    }
  }

  static Future<CompanyModel?> getCompany(String companyId) async {
    try {
      final doc = await _db.collection('companies').doc(companyId).get();
      return doc.exists ? CompanyModel.fromFirestore(doc) : null;
    } catch (e) {
      throw 'Failed to get company: ${e.toString()}';
    }
  }

  static Future<void> updateCompany(CompanyModel company) async {
    try {
      await _db
          .collection('companies')
          .doc(company.id)
          .set(company.toFirestore(), SetOptions(merge: true));
    } catch (e) {
      throw 'Failed to update company: ${e.toString()}';
    }
  }

  static Future<List<CompanyModel>> getPendingCompanies() async {
    try {
      // Some older documents may not have `isApproved` set.
      // Fetch all companies and filter client-side for `isApproved != true`.
      final query = await _db
          .collection('companies')
          .orderBy('createdAt', descending: true)
          .get();

      return query.docs
          .where((doc) {
            final data = doc.data();
            final dynamic value = data['isApproved'];
            // Include if missing or explicitly false
            return value != true;
          })
          .map((doc) => CompanyModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get pending companies: ${e.toString()}';
    }
  }

  // Create a minimal company doc for an owner if missing and return it
  static Future<CompanyModel> createCompanyForOwner({
    required String ownerUid,
    String name = '',
    String description = '',
    String linkedinUrl = '',
  }) async {
    try {
      final data = {
        'ownerUid': ownerUid,
        'name': name,
        'description': description,
        'linkedinUrl': linkedinUrl,
        'isApproved': false,
        'naitaRecognized': false,
        'createdAt': Timestamp.now(),
      };
      final docRef = await _db.collection('companies').add(data);
      final snap = await docRef.get();
      return CompanyModel.fromFirestore(snap);
    } catch (e) {
      throw 'Failed to create company: ${e.toString()}';
    }
  }

  static Future<void> approveCompany(String companyId, bool approved) async {
    try {
      await _db.collection('companies').doc(companyId).update({
        'isApproved': approved,
      });
    } catch (e) {
      throw 'Failed to approve company: ${e.toString()}';
    }
  }

  // Internship operations
  static Future<List<InternshipModel>> getInternships({
    String? category,
    String? searchQuery,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _db
          .collection('internships')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true);

      if (category != null && category != 'All') {
        query = query.where('category', isEqualTo: category);
      }

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final snapshot = await query.get();
      var internships = snapshot.docs
          .map((doc) => InternshipModel.fromFirestore(doc))
          .toList();

      // Client-side search filtering if search query is provided
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final searchLower = searchQuery.toLowerCase();
        internships = internships.where((internship) {
          return internship.title.toLowerCase().contains(searchLower) ||
              (internship.companyName?.toLowerCase().contains(searchLower) ??
                  false) ||
              internship.skills
                  .any((skill) => skill.toLowerCase().contains(searchLower)) ||
              internship.location.toLowerCase().contains(searchLower);
        }).toList();
      }

      // Filter out internships from unapproved companies (student visibility constraint)
      if (internships.isNotEmpty) {
        final companyIds = internships.map((i) => i.companyId).toSet().toList();
        final approvedMap = <String, bool>{};

        // Firestore whereIn supports up to 10; chunk requests
        for (var i = 0; i < companyIds.length; i += 10) {
          final chunk = companyIds.sublist(i, i + 10 > companyIds.length ? companyIds.length : i + 10);
          final companiesSnap = await _db
              .collection('companies')
              .where(FieldPath.documentId, whereIn: chunk)
              .get();
          for (final doc in companiesSnap.docs) {
            final data = doc.data();
            approvedMap[doc.id] = data['isApproved'] == true;
          }
        }

        internships = internships
            .where((i) => approvedMap[i.companyId] == true)
            .toList();
      }

      return internships;
    } catch (e) {
      throw 'Failed to get internships: ${e.toString()}';
    }
  }

  static Future<InternshipModel?> getInternship(String internshipId) async {
    try {
      final doc = await _db.collection('internships').doc(internshipId).get();
      return doc.exists ? InternshipModel.fromFirestore(doc) : null;
    } catch (e) {
      throw 'Failed to get internship: ${e.toString()}';
    }
  }

  static Future<List<InternshipModel>> getCompanyInternships(
      String companyId) async {
    try {
      final query = await _db
          .collection('internships')
          .where('companyId', isEqualTo: companyId)
          .orderBy('createdAt', descending: true)
          .get();

      return query.docs
          .map((doc) => InternshipModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get company internships: ${e.toString()}';
    }
  }

  static Future<String> createInternship(InternshipModel internship) async {
    try {
      final docRef =
          await _db.collection('internships').add(internship.toFirestore());
      return docRef.id;
    } catch (e) {
      throw 'Failed to create internship: ${e.toString()}';
    }
  }

  static Future<void> updateInternship(InternshipModel internship) async {
    try {
      await _db
          .collection('internships')
          .doc(internship.id)
          .update(internship.toFirestore());
    } catch (e) {
      throw 'Failed to update internship: ${e.toString()}';
    }
  }

  static Future<void> deleteInternship(String internshipId) async {
    try {
      await _db.collection('internships').doc(internshipId).update({
        'isActive': false,
      });
    } catch (e) {
      throw 'Failed to delete internship: ${e.toString()}';
    }
  }

  // Application operations
  static Future<String> createApplication(ApplicationModel application) async {
    try {
      final docRef =
          await _db.collection('applications').add(application.toFirestore());
      return docRef.id;
    } catch (e) {
      throw 'Failed to create application: ${e.toString()}';
    }
  }

  static Future<List<ApplicationModel>> getUserApplications(
      String userId) async {
    try {
      final query = await _db
          .collection('applications')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return query.docs
          .map((doc) => ApplicationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get user applications: ${e.toString()}';
    }
  }

  static Future<List<ApplicationModel>> getJobApplications(String jobId) async {
    try {
      final query = await _db
          .collection('applications')
          .where('jobId', isEqualTo: jobId)
          .orderBy('createdAt', descending: true)
          .get();

      return query.docs
          .map((doc) => ApplicationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get job applications: ${e.toString()}';
    }
  }

  static Future<List<ApplicationModel>> getCompanyApplications(
      String companyId) async {
    try {
      final query = await _db
          .collection('applications')
          .where('companyId', isEqualTo: companyId)
          .orderBy('createdAt', descending: true)
          .get();

      return query.docs
          .map((doc) => ApplicationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw 'Failed to get company applications: ${e.toString()}';
    }
  }

  static Future<void> updateApplicationStatus(
      String applicationId, String status) async {
    try {
      await _db.collection('applications').doc(applicationId).update({
        'status': status,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw 'Failed to update application status: ${e.toString()}';
    }
  }

  static Future<bool> hasUserApplied(String userId, String jobId) async {
    try {
      final query = await _db
          .collection('applications')
          .where('userId', isEqualTo: userId)
          .where('jobId', isEqualTo: jobId)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      throw 'Failed to check application status: ${e.toString()}';
    }
  }

  // Batch operations for better performance
  static Future<void> batchUpdateInternshipsWithCompanyInfo() async {
    try {
      final companiesSnapshot = await _db.collection('companies').get();
      final companies = {
        for (var doc in companiesSnapshot.docs)
          doc.id: CompanyModel.fromFirestore(doc)
      };

      final internshipsSnapshot = await _db.collection('internships').get();
      final batch = _db.batch();

      for (var doc in internshipsSnapshot.docs) {
        final internship = InternshipModel.fromFirestore(doc);
        final company = companies[internship.companyId];

        if (company != null) {
          batch.update(doc.reference, {
            'companyName': company.name,
            'companyLogoUrl': company.logoUrl,
            'companyNaitaRecognized': company.naitaRecognized,
          });
        }
      }

      await batch.commit();
    } catch (e) {
      throw 'Failed to batch update internships: ${e.toString()}';
    }
  }
}
