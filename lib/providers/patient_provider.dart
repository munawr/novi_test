import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../models/patient_list_model.dart';
import '../core/constants/app_constants.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class PatientProvider with ChangeNotifier {
  List<Patient> _patients = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Patient> get patients => _patients;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get patients from API using stored token with comprehensive logging
  Future<void> fetchPatients([String? token]) async {
    // Generate unique fetch ID for tracking
    final fetchId = DateTime.now().millisecondsSinceEpoch.toString();

    // === PATIENT FETCH OPERATION LOGGING START ===
    developer.log(
      '📥 === PATIENT FETCH OPERATION STARTED ===',
      name: 'PatientProvider',
    );
    developer.log('📋 Fetch ID: $fetchId', name: 'PatientProvider');
    developer.log(
      '📅 Timestamp: ${DateTime.now().toIso8601String()}',
      name: 'PatientProvider',
    );

    // STEP 1: UI STATE UPDATE
    developer.log(
      '🔄 STEP 1: UI State Update Started',
      name: 'PatientProvider',
    );
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    developer.log(
      '✅ STEP 1 COMPLETED: Loading state set',
      name: 'PatientProvider',
    );

    try {
      // STEP 2: TOKEN VALIDATION
      developer.log(
        '🔑 STEP 2: Token Validation Started',
        name: 'PatientProvider',
      );
      final authToken = token ?? await AuthService.getCurrentToken();

      if (authToken == null || authToken.isEmpty) {
        developer.log(
          '❌ Token validation failed: No token available',
          name: 'PatientProvider',
        );
        _errorMessage = 'Authentication required. Please login again.';
        _isLoading = false;
        notifyListeners();

        // Log failure details
        final failureTime = DateTime.now();
        final failureDuration = failureTime.difference(
          DateTime.fromMillisecondsSinceEpoch(int.parse(fetchId)),
        );
        developer.log(
          '❌ === PATIENT FETCH OPERATION FAILED ===',
          name: 'PatientProvider',
        );
        developer.log('📋 Fetch ID: $fetchId', name: 'PatientProvider');
        developer.log(
          '⏱️ Time to Failure: ${failureDuration.inMilliseconds}ms',
          name: 'PatientProvider',
        );
        developer.log(
          '📊 Failure Reason: Authentication Required',
          name: 'PatientProvider',
        );

        return;
      }

      developer.log(
        '✅ STEP 2 COMPLETED: Token validated successfully',
        name: 'PatientProvider',
      );
      developer.log(
        '🔑 Token length: ${authToken.length} characters',
        name: 'PatientProvider',
      );

      // STEP 3: API CALL PREPARATION
      developer.log(
        '📋 STEP 3: API Call Preparation Started',
        name: 'PatientProvider',
      );
      final uri = Uri.parse(
        '${AppConstants.baseUrl}${AppConstants.patientListEndpoint}',
      );
      developer.log('🌐 API Endpoint: $uri', name: 'PatientProvider');
      developer.log(
        '✅ STEP 3 COMPLETED: API call prepared',
        name: 'PatientProvider',
      );

      // STEP 4: API CALL EXECUTION
      developer.log(
        '🚀 STEP 4: API Call Execution Started',
        name: 'PatientProvider',
      );
      final apiCallStartTime = DateTime.now();
      developer.log(
        '⏰ API Call Start Time: ${apiCallStartTime.toIso8601String()}',
        name: 'PatientProvider',
      );

      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $authToken'},
      );

      final apiCallEndTime = DateTime.now();
      final apiCallDuration = apiCallEndTime.difference(apiCallStartTime);
      developer.log(
        '⏰ API Call End Time: ${apiCallEndTime.toIso8601String()}',
        name: 'PatientProvider',
      );
      developer.log(
        '⏱️ API Call Duration: ${apiCallDuration.inMilliseconds}ms',
        name: 'PatientProvider',
      );
      developer.log(
        '✅ STEP 4 COMPLETED: API call executed',
        name: 'PatientProvider',
      );

      // STEP 5: RESPONSE ANALYSIS
      developer.log(
        '📨 STEP 5: Response Analysis Started',
        name: 'PatientProvider',
      );
      developer.log(
        '📊 Response Status Code: ${response.statusCode}',
        name: 'PatientProvider',
      );
      developer.log(
        '📊 Response Body Length: ${response.body.length} characters',
        name: 'PatientProvider',
      );

      if (response.statusCode == 200) {
        developer.log(
          '✅ API call successful, parsing data...',
          name: 'PatientProvider',
        );

        // STEP 6: DATA PARSING
        developer.log(
          '🔄 STEP 6: Data Parsing Started',
          name: 'PatientProvider',
        );
        final parseStartTime = DateTime.now();

        final jsonData = json.decode(response.body);
        developer.log(
          '📊 JSON data parsed successfully',
          name: 'PatientProvider',
        );

        final patientListModel = PatientListModel.fromJson(jsonData);
        _patients = patientListModel.patient;

        final parseEndTime = DateTime.now();
        final parseDuration = parseEndTime.difference(parseStartTime);
        developer.log(
          '⏱️ Data Parsing Duration: ${parseDuration.inMilliseconds}ms',
          name: 'PatientProvider',
        );
        developer.log(
          '📊 Patients loaded: ${_patients.length} records',
          name: 'PatientProvider',
        );
        developer.log(
          '✅ STEP 6 COMPLETED: Data parsed and stored',
          name: 'PatientProvider',
        );

        _isLoading = false;
        notifyListeners();

        // FINAL SUCCESS LOG
        final totalEndTime = DateTime.now();
        final totalDuration = totalEndTime.difference(
          DateTime.fromMillisecondsSinceEpoch(int.parse(fetchId)),
        );
        developer.log(
          '🎯 === PATIENT FETCH OPERATION COMPLETED SUCCESSFULLY ===',
          name: 'PatientProvider',
        );
        developer.log('📋 Fetch ID: $fetchId', name: 'PatientProvider');
        developer.log(
          '📊 Patients Count: ${_patients.length}',
          name: 'PatientProvider',
        );
        developer.log(
          '⏱️ Total Fetch Duration: ${totalDuration.inMilliseconds}ms',
          name: 'PatientProvider',
        );
        developer.log('📊 Final Status: SUCCESS', name: 'PatientProvider');
      } else if (response.statusCode == 401) {
        developer.log(
          '❌ Authentication error: Status 401',
          name: 'PatientProvider',
        );
        _errorMessage = 'Session expired. Please login again.';
        _isLoading = false;
        notifyListeners();

        // Log failure details
        final failureTime = DateTime.now();
        final failureDuration = failureTime.difference(
          DateTime.fromMillisecondsSinceEpoch(int.parse(fetchId)),
        );
        developer.log(
          '❌ === PATIENT FETCH OPERATION FAILED ===',
          name: 'PatientProvider',
        );
        developer.log('📋 Fetch ID: $fetchId', name: 'PatientProvider');
        developer.log(
          '⏱️ Time to Failure: ${failureDuration.inMilliseconds}ms',
          name: 'PatientProvider',
        );
        developer.log(
          '📊 Failure Reason: Authentication Error (401)',
          name: 'PatientProvider',
        );
      } else {
        developer.log(
          '❌ API error: Status ${response.statusCode}',
          name: 'PatientProvider',
        );
        developer.log(
          '❌ Response reason: ${response.reasonPhrase}',
          name: 'PatientProvider',
        );

        if (response.body.length > 200) {
          developer.log(
            '📊 Response Body (truncated): ${response.body.substring(0, 200)}...',
            name: 'PatientProvider',
          );
        } else {
          developer.log(
            '📊 Response Body: ${response.body}',
            name: 'PatientProvider',
          );
        }

        _errorMessage =
            'Failed to load patients. Status: ${response.statusCode}';
        _isLoading = false;
        notifyListeners();

        // Log failure details
        final failureTime = DateTime.now();
        final failureDuration = failureTime.difference(
          DateTime.fromMillisecondsSinceEpoch(int.parse(fetchId)),
        );
        developer.log(
          '❌ === PATIENT FETCH OPERATION FAILED ===',
          name: 'PatientProvider',
        );
        developer.log('📋 Fetch ID: $fetchId', name: 'PatientProvider');
        developer.log(
          '⏱️ Time to Failure: ${failureDuration.inMilliseconds}ms',
          name: 'PatientProvider',
        );
        developer.log(
          '📊 Failure Reason: API Error (${response.statusCode})',
          name: 'PatientProvider',
        );
      }
    } catch (e, stackTrace) {
      // COMPREHENSIVE ERROR LOGGING
      final errorTime = DateTime.now();
      developer.log(
        '❌ === PATIENT FETCH OPERATION EXCEPTION ===',
        name: 'PatientProvider',
      );
      developer.log('📋 Fetch ID: $fetchId', name: 'PatientProvider');
      developer.log(
        '⏰ Error Time: ${errorTime.toIso8601String()}',
        name: 'PatientProvider',
      );
      developer.log('❌ Error Type: ${e.runtimeType}', name: 'PatientProvider');
      developer.log('❌ Error Message: $e', name: 'PatientProvider');
      developer.log('📚 Stack Trace: $stackTrace', name: 'PatientProvider');

      // Categorize error
      String errorCategory = 'Unknown';
      if (e.toString().contains('Network') ||
          e.toString().contains('Connection')) {
        errorCategory = 'Network Error';
      } else if (e.toString().contains('Format') ||
          e.toString().contains('JSON')) {
        errorCategory = 'Data Format Error';
      } else if (e.toString().contains('Timeout')) {
        errorCategory = 'Timeout Error';
      }

      developer.log(
        '🏷️ Error Category: $errorCategory',
        name: 'PatientProvider',
      );

      // Calculate failure duration
      final failureDuration = errorTime.difference(
        DateTime.fromMillisecondsSinceEpoch(int.parse(fetchId)),
      );
      developer.log(
        '⏱️ Time to Failure: ${failureDuration.inMilliseconds}ms',
        name: 'PatientProvider',
      );

      _errorMessage = 'Failed to load patients. Please check your connection.';
      _isLoading = false;
      notifyListeners();

      developer.log(
        '📊 Final Status: EXCEPTION - $errorCategory',
        name: 'PatientProvider',
      );
    }
  }

  // Add or update patient using stored token with comprehensive logging
  Future<bool> savePatient(Patient patient, [String? token]) async {
    // Multiple logging approaches to ensure visibility
    print('💾 === PATIENT SAVE OPERATION STARTED ===');
    debugPrint('💾 === PATIENT SAVE OPERATION STARTED ===');
    developer.log(
      '💾 === PATIENT SAVE OPERATION STARTED ===',
      name: 'PatientProvider',
    );

    print('👤 Patient ID: ${patient.id}');
    print('👤 Patient Name: ${patient.name}');
    print('📞 Patient Phone: ${patient.phone}');
    print('🏥 Patient Branch: ${patient.branch?.name}');

    // Generate unique operation ID for tracking
    final operationId = DateTime.now().millisecondsSinceEpoch.toString();
    print('📋 Operation ID: $operationId');

    // Force flush to console
    stdout.writeln(
      '🔥 FORCE LOG: savePatient method called at ${DateTime.now()}',
    );
    stderr.writeln('🔥 STDERR LOG: savePatient method called');

    // === PATIENT SAVE OPERATION LOGGING START ===
    developer.log(
      '💾 === PATIENT SAVE OPERATION STARTED ===',
      name: 'PatientProvider',
    );
    developer.log('📋 Operation ID: $operationId', name: 'PatientProvider');
    developer.log(
      '📅 Timestamp: ${DateTime.now().toIso8601String()}',
      name: 'PatientProvider',
    );
    developer.log('👤 Patient ID: ${patient.id}', name: 'PatientProvider');
    developer.log('👤 Patient Name: ${patient.name}', name: 'PatientProvider');
    developer.log(
      '📞 Patient Phone: ${patient.phone}',
      name: 'PatientProvider',
    );
    developer.log(
      '🏥 Patient Branch: ${patient.branch}',
      name: 'PatientProvider',
    );

    // STEP 1: UI STATE UPDATE
    developer.log(
      '🔄 STEP 1: UI State Update Started',
      name: 'PatientProvider',
    );
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    developer.log(
      '✅ STEP 1 COMPLETED: Loading state set, error cleared',
      name: 'PatientProvider',
    );

    try {
      // STEP 2: TOKEN VALIDATION
      developer.log(
        '🔑 STEP 2: Token Validation Started',
        name: 'PatientProvider',
      );
      final authToken = token ?? await AuthService.getCurrentToken();

      if (authToken == null || authToken.isEmpty) {
        developer.log(
          '❌ Token validation failed: No token available',
          name: 'PatientProvider',
        );
        _errorMessage = 'Authentication required. Please login again.';
        _isLoading = false;
        notifyListeners();

        // Log failure details
        final failureTime = DateTime.now();
        final failureDuration = failureTime.difference(
          DateTime.fromMillisecondsSinceEpoch(int.parse(operationId)),
        );
        developer.log(
          '❌ === PATIENT SAVE OPERATION FAILED ===',
          name: 'PatientProvider',
        );
        developer.log('📋 Operation ID: $operationId', name: 'PatientProvider');
        developer.log(
          '⏱️ Time to Failure: ${failureDuration.inMilliseconds}ms',
          name: 'PatientProvider',
        );
        developer.log(
          '📊 Failure Reason: Authentication Required',
          name: 'PatientProvider',
        );

        return false;
      }

      developer.log(
        '✅ STEP 2 COMPLETED: Token validated successfully',
        name: 'PatientProvider',
      );
      developer.log(
        '🔑 Token length: ${authToken.length} characters',
        name: 'PatientProvider',
      );

      // STEP 3: DETERMINE OPERATION TYPE
      developer.log(
        '🔍 STEP 3: Operation Type Determination Started',
        name: 'PatientProvider',
      );
      final isNewPatient = patient.id == null || patient.id == 0;
      final operationType = isNewPatient ? 'CREATE' : 'UPDATE';
      developer.log(
        '📋 Operation Type: $operationType',
        name: 'PatientProvider',
      );
      developer.log(
        '✅ STEP 3 COMPLETED: Operation type determined',
        name: 'PatientProvider',
      );

      // STEP 4: API CALL PREPARATION
      developer.log(
        '📋 STEP 4: API Call Preparation Started',
        name: 'PatientProvider',
      );

      // Convert Patient to PatientModel for API service
      // Note: You may need to create a conversion method or use the existing patient data
      developer.log(
        '🔄 Converting patient data for API call',
        name: 'PatientProvider',
      );

      // STEP 5: API SERVICE CALL
      developer.log(
        '🚀 STEP 5: API Service Call Started',
        name: 'PatientProvider',
      );
      final apiCallStartTime = DateTime.now();
      developer.log(
        '⏰ API Call Start Time: ${apiCallStartTime.toIso8601String()}',
        name: 'PatientProvider',
      );

      // Create API service instance
      final apiService = ApiService();

      // For now, we'll implement a direct API call since we need to match the Patient model
      // This is a temporary implementation until proper model conversion is available
      final uri = Uri.parse(
        '${AppConstants.baseUrl}${AppConstants.patientUpdateEndpoint}',
      );

      final request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer $authToken';

      // Add patient data fields
      // Extract male and female counts from patientdetailsSet
      int totalMale = 0;
      int totalFemale = 0;
      List<String> treatmentNames = [];

      for (var detail in patient.patientdetailsSet) {
        totalMale += int.tryParse(detail.male) ?? 0;
        totalFemale += int.tryParse(detail.female) ?? 0;
        if (detail.treatmentName != null) {
          treatmentNames.add(detail.treatmentName!);
        }
      }

      print('📊 Preparing API request fields...');

      // Validate and clean field values
      final cleanedFields = <String, String>{
        'id': patient.id.toString().trim(),
        'name': patient.name.trim(),
        'phone': patient.phone.trim(),
        'address': patient.address.trim(),
        'branch': (patient.branch?.id.toString() ?? '').trim(),
        'treatments': treatmentNames.join(',').trim(),
        'total_amount': patient.totalAmount.toString().trim(),
        'discount_amount': patient.discountAmount.toString().trim(),
        'advance_amount': patient.advanceAmount.toString().trim(),
        'balance_amount': patient.balanceAmount.toString().trim(),
        'date_nd_time': (patient.dateNdTime?.toIso8601String() ?? '').trim(),
        'male': totalMale.toString().trim(),
        'female': totalFemale.toString().trim(),
        'payment': patient.payment.trim(),
        'executive': 'Mobile App', // Fixed typo: excecutive -> executive
      };

      // Validate required fields
      print('🔍 Validating required fields...');
      final requiredFields = ['id', 'name', 'phone', 'address', 'branch'];
      for (String field in requiredFields) {
        if (cleanedFields[field]?.isEmpty ?? true) {
          print('❌ Validation failed: $field is empty');
          throw Exception('Required field $field is empty');
        }
      }

      // Ensure numeric fields are not empty
      if (cleanedFields['male']?.isEmpty ?? true) {
        cleanedFields['male'] = '0';
      }
      if (cleanedFields['female']?.isEmpty ?? true) {
        cleanedFields['female'] = '0';
      }

      print('✅ All fields validated successfully');
      request.fields.addAll(cleanedFields);

      print('📊 Request fields count: ${request.fields.length}');
      print('🌐 API Endpoint: $uri');
      print('📋 Request fields:');
      request.fields.forEach((key, value) {
        print('   $key: $value');
      });

      developer.log(
        '📊 Request fields prepared: ${request.fields.length} fields',
        name: 'PatientProvider',
      );
      developer.log('🌐 API Endpoint: $uri', name: 'PatientProvider');

      // Log form data (excluding sensitive information)
      request.fields.forEach((key, value) {
        if (key.toLowerCase().contains('password') ||
            key.toLowerCase().contains('token')) {
          developer.log('   📋 $key: [REDACTED]', name: 'PatientProvider');
        } else {
          developer.log('   📋 $key: $value', name: 'PatientProvider');
        }
      });

      print('🚀 Sending HTTP request...');
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📨 Response received!');
      print('📊 Status Code: ${response.statusCode}');
      print('📊 Response Body: ${response.body}');

      final apiCallEndTime = DateTime.now();
      final apiCallDuration = apiCallEndTime.difference(apiCallStartTime);
      developer.log(
        '⏰ API Call End Time: ${apiCallEndTime.toIso8601String()}',
        name: 'PatientProvider',
      );
      developer.log(
        '⏱️ API Call Duration: ${apiCallDuration.inMilliseconds}ms',
        name: 'PatientProvider',
      );

      // STEP 6: RESPONSE ANALYSIS
      developer.log(
        '📨 STEP 6: Response Analysis Started',
        name: 'PatientProvider',
      );
      developer.log(
        '📊 Response Status Code: ${response.statusCode}',
        name: 'PatientProvider',
      );
      developer.log(
        '📊 Response Body Length: ${response.body.length} characters',
        name: 'PatientProvider',
      );

      if (response.body.length > 500) {
        developer.log(
          '📊 Response Body (truncated): ${response.body.substring(0, 500)}...',
          name: 'PatientProvider',
        );
      } else {
        developer.log(
          '📊 Response Body: ${response.body}',
          name: 'PatientProvider',
        );
      }

      bool success = false;

      if (response.statusCode == 200) {
        print('✅ API call successful!');
        success = true;

        // Try to parse response for additional info
        try {
          final responseData = json.decode(response.body);
          developer.log(
            '📊 Parsed Response Data: $responseData',
            name: 'PatientProvider',
          );
        } catch (e) {
          developer.log(
            '⚠️ Could not parse response as JSON: $e',
            name: 'PatientProvider',
          );
        }
      } else if (response.statusCode == 401) {
        print('❌ Authentication error: Status 401');
        _errorMessage = 'Session expired. Please login again.';
        success = false;
      } else {
        print('❌ API error: Status ${response.statusCode}');
        print('❌ Response reason: ${response.reasonPhrase}');
        _errorMessage =
            'Failed to save patient. Status: ${response.statusCode}';
        success = false;
      }

      developer.log(
        '✅ STEP 6 COMPLETED: Response analyzed',
        name: 'PatientProvider',
      );

      // STEP 7: DATA REFRESH
      if (success) {
        developer.log(
          '🔄 STEP 7: Data Refresh Started',
          name: 'PatientProvider',
        );
        final refreshStartTime = DateTime.now();

        await fetchPatients(authToken);

        final refreshEndTime = DateTime.now();
        final refreshDuration = refreshEndTime.difference(refreshStartTime);
        developer.log(
          '⏱️ Data Refresh Duration: ${refreshDuration.inMilliseconds}ms',
          name: 'PatientProvider',
        );
        developer.log(
          '✅ STEP 7 COMPLETED: Patient list refreshed',
          name: 'PatientProvider',
        );
      }

      // STEP 8: UI STATE CLEANUP
      developer.log(
        '🎯 STEP 8: UI State Cleanup Started',
        name: 'PatientProvider',
      );
      _isLoading = false;
      notifyListeners();
      developer.log(
        '✅ STEP 8 COMPLETED: Loading state cleared',
        name: 'PatientProvider',
      );

      // FINAL SUCCESS/FAILURE LOG
      final totalEndTime = DateTime.now();
      final totalDuration = totalEndTime.difference(
        DateTime.fromMillisecondsSinceEpoch(int.parse(operationId)),
      );

      if (success) {
        developer.log(
          '🎯 === PATIENT SAVE OPERATION COMPLETED SUCCESSFULLY ===',
          name: 'PatientProvider',
        );
        developer.log('📋 Operation ID: $operationId', name: 'PatientProvider');
        developer.log(
          '📋 Operation Type: $operationType',
          name: 'PatientProvider',
        );
        developer.log(
          '⏱️ Total Operation Duration: ${totalDuration.inMilliseconds}ms',
          name: 'PatientProvider',
        );
        developer.log('📊 Final Status: SUCCESS', name: 'PatientProvider');
      } else {
        developer.log(
          '🎯 === PATIENT SAVE OPERATION FAILED ===',
          name: 'PatientProvider',
        );
        developer.log('📋 Operation ID: $operationId', name: 'PatientProvider');
        developer.log(
          '📋 Operation Type: $operationType',
          name: 'PatientProvider',
        );
        developer.log(
          '⏱️ Time to Failure: ${totalDuration.inMilliseconds}ms',
          name: 'PatientProvider',
        );
        developer.log('📊 Final Status: FAILED', name: 'PatientProvider');
        developer.log(
          '❌ Error Message: ${_errorMessage ?? 'Unknown error'}',
          name: 'PatientProvider',
        );
      }

      print('🎯 === PATIENT SAVE OPERATION COMPLETED ===');
      print('📊 Final Result: ${success ? 'SUCCESS' : 'FAILED'}');
      return success;
    } catch (e, stackTrace) {
      // COMPREHENSIVE ERROR LOGGING
      final errorTime = DateTime.now();
      developer.log(
        '❌ === PATIENT SAVE OPERATION EXCEPTION ===',
        name: 'PatientProvider',
      );
      developer.log('📋 Operation ID: $operationId', name: 'PatientProvider');
      developer.log(
        '⏰ Error Time: ${errorTime.toIso8601String()}',
        name: 'PatientProvider',
      );
      developer.log('❌ Error Type: ${e.runtimeType}', name: 'PatientProvider');
      developer.log('❌ Error Message: $e', name: 'PatientProvider');
      developer.log('📚 Stack Trace: $stackTrace', name: 'PatientProvider');

      // Categorize error
      String errorCategory = 'Unknown';
      if (e.toString().contains('Network') ||
          e.toString().contains('Connection')) {
        errorCategory = 'Network Error';
      } else if (e.toString().contains('Authentication') ||
          e.toString().contains('401')) {
        errorCategory = 'Authentication Error';
      } else if (e.toString().contains('Timeout')) {
        errorCategory = 'Timeout Error';
      } else if (e.toString().contains('Format') ||
          e.toString().contains('JSON')) {
        errorCategory = 'Data Format Error';
      }

      developer.log(
        '🏷️ Error Category: $errorCategory',
        name: 'PatientProvider',
      );

      // Calculate failure duration
      final failureDuration = errorTime.difference(
        DateTime.fromMillisecondsSinceEpoch(int.parse(operationId)),
      );
      developer.log(
        '⏱️ Time to Failure: ${failureDuration.inMilliseconds}ms',
        name: 'PatientProvider',
      );

      _errorMessage = 'Failed to save patient. Please try again.';
      _isLoading = false;
      notifyListeners();

      developer.log(
        '📊 Final Status: EXCEPTION - $errorCategory',
        name: 'PatientProvider',
      );

      return false;
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Add patient to list (for demo purposes)
  void addPatientToList(Patient patient) {
    _patients.add(patient);
    notifyListeners();
  }
}
