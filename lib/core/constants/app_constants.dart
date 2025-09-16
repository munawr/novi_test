class AppConstants {
  // API Base URL
  static const String baseUrl = 'https://flutter-amr.noviindus.in/api/';

  // API Endpoints
  static const String loginEndpoint = 'Login';
  static const String patientListEndpoint = 'PatientList';
  static const String patientUpdateEndpoint = 'PatientUpdate';
  static const String branchListEndpoint = 'BranchList';
  static const String treatmentListEndpoint = 'TreatmentList';

  // App Colors
  static const int primaryGreen = 0xFF006837;
  static const int secondaryGreen =
      0xFF8CC63F; // Additional green for Ayurvedic theme
  static const int lightGray = 0xFFF0F0F0;
  static const int darkGray = 0xFF404040;
  static const int lightBlue = 0xFF0028FC;

  // Static locations for dropdown
  static const List<String> locations = [
    'Kozhikode',
    'Kochi',
    'Thiruvananthapuram',
    'Thrissur',
    'Kannur',
    'Kollam',
    'Palakkad',
    'Malappuram',
  ];

  // Payment options
  static const List<String> paymentOptions = ['Cash', 'Card', 'UPI'];
}
