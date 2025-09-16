import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../models/patient_model.dart';
import '../models/api_treatment_model.dart';
import '../models/api_branch_model.dart';
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = AppConstants.baseUrl;

  String _removeDecimal(String value) {
    try {
      final doubleValue = double.parse(value);
      return doubleValue.toInt().toString();
    } catch (e) {
      return value;
    }
  }

  Future<List<PatientModel>> getPatients([String? token]) async {
    try {
      final authToken = token ?? await AuthService.getCurrentToken();

      if (authToken == null || authToken.isEmpty) {
        throw Exception('Authentication required. Please login again.');
      }

      final uri = Uri.parse('$baseUrl${AppConstants.patientListEndpoint}');

      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $authToken', 'Accept': '*/*'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final List<dynamic> patientList = jsonData['patient'] ?? [];
        return patientList.map((json) => PatientModel.fromJson(json)).toList();
      } else if (response.statusCode == 401) {
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to fetch patients: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<bool> updatePatient(PatientModel patient, [String? token]) async {
    try {
      final authToken = token ?? await AuthService.getCurrentToken();

      if (authToken == null || authToken.isEmpty) {
        throw Exception('Authentication required. Please login again.');
      }

      final uri = Uri.parse('$baseUrl${AppConstants.patientUpdateEndpoint}');
      final request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer $authToken';
      request.headers['Accept'] = '*/*';

      final formData = patient.toFormData();
      formData.forEach((key, value) {
        request.fields[key] = value;
      });

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 401) {
        throw Exception('Session expired. Please login again.');
      }

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<TreatmentItem>> getTreatments([String? token]) async {
    try {
      final authToken = token ?? await AuthService.getCurrentToken();

      if (authToken == null || authToken.isEmpty) {
        throw Exception('Authentication required. Please login again.');
      }

      final uri = Uri.parse('$baseUrl${AppConstants.treatmentListEndpoint}');

      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $authToken', 'Accept': '*/*'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final treatmentResponse = TreatmentResponse.fromJson(jsonData);
        return treatmentResponse.treatments;
      } else if (response.statusCode == 401) {
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to fetch treatments: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<BranchItem>> getBranches([String? token]) async {
    try {
      final authToken = token ?? await AuthService.getCurrentToken();

      if (authToken == null || authToken.isEmpty) {
        throw Exception('Authentication required. Please login again.');
      }

      final uri = Uri.parse('$baseUrl${AppConstants.branchListEndpoint}');

      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $authToken', 'Accept': '*/*'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final branchResponse = BranchResponse.fromJson(jsonData);
        return branchResponse.branches;
      } else if (response.statusCode == 401) {
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to fetch branches: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> registerPatientFormEncoded({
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
    required String id,
    required String male,
    required String female,
    required String branch,
    required String treatments,
    String? token,
  }) async {
    try {
      final authToken = token ?? await AuthService.getCurrentToken();

      if (authToken == null || authToken.isEmpty) {
        throw Exception('Authentication required. Please login again.');
      }

      var headers = {'Authorization': 'Bearer $authToken'};
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://flutter-amr.noviindus.in/api/PatientUpdate'),
      );

      request.fields.addAll({
        'id': id.isEmpty ? '' : id,
        'name': ' $name',
        'excecutive': ' $executive',
        'payment': ' $payment',
        'phone': ' $phone',
        'address': ' $address',
        'total_amount': ' ${_removeDecimal(totalAmount)}',
        'discount_amount': ' ${_removeDecimal(discountAmount)}',
        'advance_amount': ' ${_removeDecimal(advanceAmount)}',
        'balance_amount': ' ${_removeDecimal(balanceAmount)}',
        'date_nd_time': dateTime,
        'male': male.isEmpty ? ' ' : ' $male',
        'female': female.isEmpty ? ' ' : ' $female',
        'branch': ' $branch',
        'treatments': ' $treatments',
      });

      request.headers.addAll(headers);

      http.StreamedResponse streamedResponse = await request.send();

      if (streamedResponse.statusCode == 200) {
        String responseBody = await streamedResponse.stream.bytesToString();
        final responseData = json.decode(responseBody);
        return {
          'success': true,
          'data': responseData,
          'message': 'Patient registered successfully',
        };
      } else {
        throw Exception(
          'Registration failed: ${streamedResponse.statusCode} - ${streamedResponse.reasonPhrase}',
        );
      }
    } catch (e) {
      throw Exception('Network error during registration: $e');
    }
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
    required String id,
    required String male,
    required String female,
    required String branch,
    required String treatments,
    String? token,
  }) async {
    return await registerPatientFormEncoded(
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
      token: token,
    );
  }
}
