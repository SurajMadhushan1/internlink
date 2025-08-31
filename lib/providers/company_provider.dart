import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';

import '../models/company_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class CompanyProvider extends ChangeNotifier {
  CompanyModel? _company;
  List<CompanyModel> _pendingCompanies = [];
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  CompanyModel? get company => _company;
  List<CompanyModel> get pendingCompanies => _pendingCompanies;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get isApproved => _company?.isApproved ?? false;

  CompanyProvider() {
    // Keep company state in sync with auth user automatically
    AuthService.authStateChanges.listen((fbUser) {
      if (fbUser != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_disposed) return;
          loadCompanyByOwner(fbUser.uid);
        });
      } else {
        clear();
      }
    });
  }

  Future<void> loadCompanyByOwner(String ownerUid) async {
    try {
      _setLoading(true);
      _clearError();

      _company = await FirestoreService.getCompanyByOwner(ownerUid);
      // Auto-create a minimal company profile if missing
      if (_company == null) {
        _company = await FirestoreService.createCompanyForOwner(
          ownerUid: ownerUid,
        );
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCompany(String companyId) async {
    try {
      _setLoading(true);
      _clearError();

      _company = await FirestoreService.getCompany(companyId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateCompany(CompanyModel updatedCompany) async {
    try {
      _setLoading(true);
      _clearError();

      await FirestoreService.updateCompany(updatedCompany);
      _company = updatedCompany;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateCompanyLogo(XFile imageFile) async {
    if (_company == null) return;

    try {
      _setLoading(true);
      _clearError();

      // Upload logo to storage
      final logoUrl =
          await StorageService.uploadCompanyLogo(_company!.id, imageFile);

      // Update company with new logo URL
      final updatedCompany = _company!.copyWith(logoUrl: logoUrl);
      await FirestoreService.updateCompany(updatedCompany);

      _company = updatedCompany;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadPendingCompanies() async {
    try {
      _setLoading(true);
      _clearError();

      _pendingCompanies = await FirestoreService.getPendingCompanies();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> approveCompany(String companyId, bool approved) async {
    try {
      _setLoading(true);
      _clearError();

      await FirestoreService.approveCompany(companyId, approved);

      // Remove from pending list and update current company if it's the one being approved
      _pendingCompanies.removeWhere((company) => company.id == companyId);

      if (_company?.id == companyId) {
        _company = _company!.copyWith(isApproved: approved);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateCompanyDescription(String description) async {
    if (_company == null) return;

    try {
      _setLoading(true);
      _clearError();

      final updatedCompany = _company!.copyWith(description: description);
      await FirestoreService.updateCompany(updatedCompany);

      _company = updatedCompany;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateNaitaRecognition(bool naitaRecognized) async {
    if (_company == null) return;

    try {
      _setLoading(true);
      _clearError();

      final updatedCompany =
          _company!.copyWith(naitaRecognized: naitaRecognized);
      await FirestoreService.updateCompany(updatedCompany);

      _company = updatedCompany;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    _safeNotify();
  }

  void _clearError() {
    _error = null;
    _safeNotify();
  }

  void clearError() {
    _clearError();
  }

  void clear() {
    _company = null;
    _pendingCompanies.clear();
    _error = null;
    _isLoading = false;
    _safeNotify();
  }

  void _safeNotify() {
    // Delegate to the overridden notifyListeners which defers safely
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    final phase = SchedulerBinding.instance.schedulerPhase;
    // Avoid notifying during build/layout/paint. Defer to the next frame.
    if (phase == SchedulerPhase.idle || phase == SchedulerPhase.postFrameCallbacks) {
      super.notifyListeners();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) super.notifyListeners();
      });
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
