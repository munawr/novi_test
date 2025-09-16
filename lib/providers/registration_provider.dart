import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/api_treatment_model.dart';
import '../models/api_branch_model.dart';
import '../services/api_service.dart';

class RegistrationProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  // State variables
  List<TreatmentItem> _treatments = [];
  List<BranchItem> _branches = [];
  bool _isLoadingTreatments = false;
  bool _isLoadingBranches = false;
  String? _error;

  // Getters
  List<TreatmentItem> get treatments => _treatments;
  List<BranchItem> get branches => _branches;
  bool get isLoadingTreatments => _isLoadingTreatments;
  bool get isLoadingBranches => _isLoadingBranches;
  String? get error => _error;

  // Get unique locations from branches
  List<String> get locations {
    final uniqueLocations = <String>{};
    for (var branch in _branches) {
      uniqueLocations.add(branch.location);
    }
    return uniqueLocations.toList();
  }

  // Get branches for a specific location
  List<BranchItem> getBranchesForLocation(String location) {
    return _branches.where((branch) => branch.location == location).toList();
  }

  // Fetch treatments from API
  Future<void> fetchTreatments() async {
    _isLoadingTreatments = true;
    _error = null;
    notifyListeners();

    try {
      final treatmentModel = await _apiService.getTreatments();
      _treatments = treatmentModel;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _treatments = [];
    } finally {
      _isLoadingTreatments = false;
      notifyListeners();
    }
  }

  // Fetch branches from API
  Future<void> fetchBranches() async {
    _isLoadingBranches = true;
    _error = null;
    notifyListeners();

    try {
      final branchModel = await _apiService.getBranches();
      _branches = branchModel;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _branches = [];
    } finally {
      _isLoadingBranches = false;
      notifyListeners();
    }
  }

  // Fetch both treatments and branches
  Future<void> fetchInitialData() async {
    await Future.wait([fetchTreatments(), fetchBranches()]);
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<Map<String, dynamic>> registerPatient({
    required String name,
    required String executive,
    required String payment,
    required String phone,
    required String address,
    required String totalAmount,
    required String discountAmount,
    required String advanceAmount,
    required String balanceAmount,
    required String dateTime,
    final String id = "",
    required String male,
    required String female,
    required String branch,
    required String treatments,
  }) async {
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.registerPatientFormEncoded(
        name: name,
        executive: executive,
        payment: payment,
        phone: phone,
        address: address,
        totalAmount: totalAmount,
        discountAmount: discountAmount,
        advanceAmount: advanceAmount,
        balanceAmount: balanceAmount,
        dateTime: dateTime,
        id: id,
        male: male,
        female: female,
        branch: branch,
        treatments: treatments,
      );

      _error = null;
      notifyListeners();
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
