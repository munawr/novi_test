import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../providers/patient_provider.dart';
import '../models/patient_list_model.dart';
import '../services/auth_service.dart';
import 'patient_registration_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedSort = 'Date';
  List<Patient> _filteredPatients = <Patient>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPatients();
    });
  }

  Future<void> _loadPatients() async {
    final provider = Provider.of<PatientProvider>(context, listen: false);

    // Check if user is authenticated
    final isAuthenticated = await AuthService.isAuthenticated();
    if (!isAuthenticated) {
      // Handle unauthenticated user - redirect to login or show error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login to view patients'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Fetch patients using stored token
    await provider.fetchPatients();
  }

  void _filterPatients(String query) {
    final provider = Provider.of<PatientProvider>(context, listen: false);
    final List<Patient> allPatients = provider.patients;

    if (query.isEmpty) {
      setState(() {
        _filteredPatients = allPatients;
      });
    } else {
      setState(() {
        _filteredPatients = allPatients.where((Patient patient) {
          return patient.name.toLowerCase().contains(query.toLowerCase()) ||
              _getTreatmentNames(
                patient,
              ).toLowerCase().contains(query.toLowerCase());
        }).toList();
      });
    }
  }

  String _getTreatmentNames(Patient patient) {
    return patient.patientdetailsSet
        .map((detail) => detail.treatmentName ?? '')
        .where((name) => name.isNotEmpty)
        .join(', ');
  }

  void _sortPatients(String sortBy) {
    setState(() {
      _selectedSort = sortBy;
      switch (sortBy.toLowerCase()) {
        case 'name':
          _filteredPatients.sort(
            (Patient a, Patient b) => a.name.compareTo(b.name),
          );
          break;
        case 'date':
          _filteredPatients.sort((Patient a, Patient b) {
            if (a.dateNdTime == null && b.dateNdTime == null) return 0;
            if (a.dateNdTime == null) return 1;
            if (b.dateNdTime == null) return -1;
            return a.dateNdTime!.compareTo(b.dateNdTime!);
          });
          break;
        default:
          _filteredPatients.sort(
            (Patient a, Patient b) => a.name.compareTo(b.name),
          );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<PatientProvider>(
        builder: (context, provider, child) {
          // Update filtered patients when provider data changes
          if (_filteredPatients.isEmpty && provider.patients.isNotEmpty) {
            _filteredPatients = List<Patient>.from(provider.patients);
          }

          return Column(
            children: [
              // Header with back arrow and notification
              _buildHeader(),

              // Search and filtering section
              _buildSearchAndFilter(),

              // Bookings list
              Expanded(child: _buildPatientsList(provider)),

              // Register Now button
              _buildRegisterButton(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.black.withValues(alpha: 0.20),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back arrow
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: SvgPicture.asset('assets/back.svg', width: 20),
          ),

          // Notification icon with red dot
          Stack(
            children: [
              SvgPicture.asset('assets/bell.svg', width: 28, height: 28),
              Positioned(
                right: 3,
                top: 3,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEA0000),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search bar and button
          Row(
            children: [
              // Search field
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.30),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 10),
                      SvgPicture.asset(
                        'assets/search.svg',
                        width: 20,
                        height: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: _filterPatients,
                          decoration: const InputDecoration(
                            hintText: 'Search for treatments',
                            hintStyle: TextStyle(
                              color: Color(0x33000000),
                              fontSize: 12,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 15),

              // Search button
              GestureDetector(
                onTap: () => _filterPatients(_searchController.text),
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF006837),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'Search',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 35),

          // Sort dropdown
          Row(
            children: [
              const Text(
                'Sort by :',
                style: TextStyle(
                  color: Color(0xFF404040),
                  fontSize: 16,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),

              // const SizedBox(width: 90),
              Spacer(),

              PopupMenuButton<String>(
                onSelected: _sortPatients,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.30),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(33),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedSort,
                        style: const TextStyle(
                          color: Color(0xFF404040),
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(width: 75),
                      SvgPicture.asset('assets/arrow-down.svg', width: 15),
                    ],
                  ),
                ),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'Date', child: Text('Date')),
                  const PopupMenuItem(value: 'Name', child: Text('Name')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPatientsList(PatientProvider provider) {
    if (provider.isLoading && _filteredPatients.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && _filteredPatients.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadPatients,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    provider.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadPatients,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_filteredPatients.isEmpty && !provider.isLoading) {
      return RefreshIndicator(
        onRefresh: _loadPatients,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: const Center(
              child: Text(
                'No patients found',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPatients,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filteredPatients.length,
        itemBuilder: (context, index) {
          final patient = _filteredPatients[index];
          return _buildPatientCard(patient, index);
        },
      ),
    );
  }

  Widget _buildPatientCard(Patient patient, int index) {
    final treatmentNames = _getTreatmentNames(patient);
    final dateString = patient.dateNdTime != null
        ? '${patient.dateNdTime!.day.toString().padLeft(2, '0')}/${patient.dateNdTime!.month.toString().padLeft(2, '0')}/${patient.dateNdTime!.year}'
        : 'N/A';

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Patient number and name
          Row(
            children: [
              Text(
                '${index + 1}.',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 25),
              Expanded(
                child: Text(
                  patient.name,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Treatment names
          Padding(
            padding: const EdgeInsets.only(left: 45),
            child: Text(
              treatmentNames.isNotEmpty ? treatmentNames : 'No treatments',
              style: const TextStyle(
                color: Color(0xFF006837),
                fontSize: 16,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w300,
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Date and staff info
          Padding(
            padding: const EdgeInsets.only(left: 45),
            child: Row(
              children: [
                // Date
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/calender-red.svg',
                      width: 16,
                      height: 16,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      dateString,
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.50),
                        fontSize: 15,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 40),

                // Staff/User
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/people.svg',
                      width: 16,
                      height: 16,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      patient.user,
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.50),
                        fontSize: 15,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Divider
          Container(height: 1, color: Colors.black.withValues(alpha: 0.20)),

          const SizedBox(height: 15),

          // View details link
          Padding(
            padding: const EdgeInsets.only(left: 45),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'View Booking details',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w300,
                  ),
                ),
                SvgPicture.asset(
                  'assets/arrow-right.svg',
                  width: 30,
                  height: 30,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            // Handle register action
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RegisterScreen()),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF006837),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.52),
            ),
          ),
          child: const Text(
            'Register Now',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              letterSpacing: 0.17,
            ),
          ),
        ),
      ),
    );
  }
}
