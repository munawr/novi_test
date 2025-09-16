import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:developer' as developer;
import 'package:novi_test/screens/treatment_dialogue.dart';
import 'package:novi_test/services/pdf_service.dart';
import '../providers/registration_provider.dart';
import '../models/api_branch_model.dart';

class AppColors {
  static const Color primaryGreen = Color(0xFF006837);
  static const Color lightGreen = Color(0x4C389A48);
  static const Color darkText = Color(0xFF404040);
  static const Color lightGrey = Color(0xFFF2F2F2);
  static const Color subtleGrey = Color.fromRGBO(0, 0, 0, 0.1);
  static const Color placeholderText = Color.fromRGBO(0, 0, 0, 0.4);
  static const Color errorRed = Color(0xFFEA0000);
}

class Treatment {
  final String name;
  int maleCount;
  int femaleCount;

  Treatment({required this.name, this.maleCount = 0, this.femaleCount = 0});
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final List<Treatment> _treatments = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _totalAmountController = TextEditingController();
  final TextEditingController _discountAmountController =
      TextEditingController();
  final TextEditingController _advanceAmountController =
      TextEditingController();
  final TextEditingController _balanceAmountController =
      TextEditingController();
  final TextEditingController _treatmentDateController =
      TextEditingController();
  final List<TreatmentItem> items = [
    TreatmentItem(name: 'Couple Combo package', male: 2, female: 2),
  ];

  String? _selectedLocation;
  String? _selectedBranch;
  String _paymentMethod = 'Cash';
  String? _selectedHour;
  String? _selectedMinute;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RegistrationProvider>().fetchInitialData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report, color: Colors.red),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Debug logs sent - check console!'),
                  backgroundColor: Colors.red,
                ),
              );
            },
          ),
          Consumer<RegistrationProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: provider.isLoadingTreatments || provider.isLoadingBranches
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primaryGreen,
                        ),
                      )
                    : const Icon(Icons.refresh, color: Colors.black),
                onPressed: () => provider.fetchInitialData(),
              );
            },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_none,
                  color: Colors.black,
                  size: 28,
                ),
                onPressed: () {},
              ),
              Positioned(
                top: 15,
                right: 15,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.errorRed,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Register',
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 24,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 18),
            Consumer<RegistrationProvider>(
              builder: (context, provider, child) {
                if (provider.error != null) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: AppColors.errorRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.errorRed),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: AppColors.errorRed),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            provider.error!,
                            style: const TextStyle(color: AppColors.errorRed),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.errorRed,
                          ),
                          onPressed: () => provider.clearError(),
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            _buildTextField(
              label: 'Name',
              hintText: 'Enter your full name',
              controller: _nameController,
            ),
            _buildTextField(
              label: 'Whatsapp Number',
              hintText: 'Enter your Whatsapp number',
              controller: _whatsappController,
            ),
            _buildTextField(
              label: 'Address',
              hintText: 'Enter your full address',
              controller: _addressController,
            ),
            Consumer<RegistrationProvider>(
              builder: (context, provider, child) {
                return _buildDropdownField(
                  label: 'Location',
                  hintText: 'Choose your location',
                  value: _selectedLocation,
                  items: provider.locations,
                  onChanged: (value) {
                    setState(() {
                      _selectedLocation = value;
                      _selectedBranch = null;
                    });
                  },
                  isLoading: provider.isLoadingBranches,
                );
              },
            ),
            Consumer<RegistrationProvider>(
              builder: (context, provider, child) {
                final branchesForLocation = _selectedLocation != null
                    ? provider.getBranchesForLocation(_selectedLocation!)
                    : <BranchItem>[];
                return _buildDropdownField(
                  label: 'Branch',
                  hintText: 'Select the branch',
                  value: _selectedBranch,
                  items: branchesForLocation
                      .map((branch) => branch.name)
                      .toList(),
                  onChanged: (value) => setState(() => _selectedBranch = value),
                  isLoading: provider.isLoadingBranches,
                );
              },
            ),
            const SizedBox(height: 20),
            _buildSectionTitle('Treatments'),
            ...items.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: TreatmentItemCard(
                  index: entry.key,
                  treatmentItem: entry.value,
                  onRemove: () => _removeTreatmentItem(entry.key),
                  onEdit: () => _editTreatmentItem(entry.key),
                ),
              );
            }),
            ..._treatments.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: TreatmentItemCard(
                  index: entry.key + items.length,
                  treatment: entry.value,
                  onRemove: () => _removeTreatment(entry.key),
                  onEdit: () => _editTreatment(entry.key),
                ),
              );
            }),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text(
                'Add Treatments',
                style: TextStyle(
                  color: Colors.black,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
              onPressed: _showAddTreatmentDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lightGreen,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.5),
                ),
                elevation: 2,
                shadowColor: AppColors.primaryGreen.withValues(alpha: 0.2),
              ),
            ),
            const SizedBox(height: 30),
            _buildTextField(
              label: 'Total Amount',
              hintText: '',
              controller: _totalAmountController,
            ),
            _buildTextField(
              label: 'Discount Amount',
              hintText: '',
              controller: _discountAmountController,
            ),
            _buildSectionTitle('Payment Option'),
            _buildPaymentOptions(),
            const SizedBox(height: 20),
            _buildTextField(
              label: 'Advance Amount',
              hintText: '',
              controller: _advanceAmountController,
            ),
            _buildTextField(
              label: 'Balance Amount',
              hintText: '',
              controller: _balanceAmountController,
            ),
            _buildDateField(label: 'Treatment Date'),
            _buildSectionTitle('Treatment Time'),
            Row(
              children: [
                Expanded(
                  child: _buildTimeDropdown(
                    'Hour',
                    _selectedHour,
                    List.generate(24, (i) => i.toString().padLeft(2, '0')),
                    (val) => setState(() => _selectedHour = val),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTimeDropdown(
                    'Minutes',
                    _selectedMinute,
                    List.generate(60, (i) => i.toString().padLeft(2, '0')),
                    (val) => setState(() => _selectedMinute = val),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: ElevatedButton(
          onPressed: _saveRegistration,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.5),
            ),
          ),
          child: const Text(
            'Save',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  void _showAddTreatmentDialog() {
    showDialog(
      context: context,
      builder: (context) => ChangeNotifierProvider.value(
        value: context.read<RegistrationProvider>(),
        child: TreatmentDialog(
          onSave: (treatment) => setState(() => _treatments.add(treatment)),
        ),
      ),
    );
  }

  void _editTreatment(int index) {
    showDialog(
      context: context,
      builder: (context) => ChangeNotifierProvider.value(
        value: context.read<RegistrationProvider>(),
        child: TreatmentDialog(
          treatment: _treatments[index],
          onSave: (treatment) => setState(() => _treatments[index] = treatment),
        ),
      ),
    );
  }

  void _removeTreatment(int index) =>
      setState(() => _treatments.removeAt(index));

  void _removeTreatmentItem(int index) => setState(() => items.removeAt(index));

  void _editTreatmentItem(int index) {
    final controller = TextEditingController(text: items[index].name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Treatment'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Treatment Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => items[index].name = controller.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(
        () => _treatmentDateController.text =
            "${picked.day}/${picked.month}/${picked.year}",
      );
    }
  }

  Future<void> _saveRegistration() async {
    final submissionId = DateTime.now().millisecondsSinceEpoch.toString();

    final fields = {
      'Name': _nameController.text,
      'Whatsapp Number': _whatsappController.text,
      'Address': _addressController.text,
      'Location': _selectedLocation,
      'Branch': _selectedBranch,
      'Treatment Date': _treatmentDateController.text,
      'Treatment Time': _selectedHour == null || _selectedMinute == null
          ? null
          : '$_selectedHour:$_selectedMinute',
      'Treatments': (_treatments.isNotEmpty || items.isNotEmpty)
          ? 'treatments'
          : null,
    };

    bool validationPassed = true;
    for (var entry in fields.entries) {
      if (entry.value == null || entry.value!.isEmpty) {
        _showErrorMessage('Please provide ${entry.key}');
        validationPassed = false;
        return;
      }
    }

    if (validationPassed) {}

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryGreen),
        ),
      );

      final allTreatments = <Map<String, dynamic>>[];
      final maleIds = <String>[];
      final femaleIds = <String>[];
      final treatmentIds = <String>[];

      for (var i = 0; i < items.length; i++) {
        var item = items[i];
        final treatmentData = {
          'name': item.name,
          'price': 230,
          'male': item.male,
          'female': item.female,
          'total': (item.male + item.female) * 230,
        };
        allTreatments.add(treatmentData);

        treatmentIds.add('1');
        if (item.male > 0) maleIds.add('${item.male}');
        if (item.female > 0) femaleIds.add('${item.female}');
      }

      for (var i = 0; i < _treatments.length; i++) {
        var treatment = _treatments[i];
        final treatmentData = {
          'name': treatment.name,
          'price': 230,
          'male': treatment.maleCount,
          'female': treatment.femaleCount,
          'total': (treatment.maleCount + treatment.femaleCount) * 230,
        };
        allTreatments.add(treatmentData);

        treatmentIds.add('2');
        if (treatment.maleCount > 0) maleIds.add('${treatment.maleCount}');
        if (treatment.femaleCount > 0)
          femaleIds.add('${treatment.femaleCount}');
      }

      final calculatedTotal = allTreatments.fold<double>(
        0,
        (sum, treatment) => sum + (treatment['total'] as int).toDouble(),
      );

      final totalAmount =
          double.tryParse(_totalAmountController.text) ?? calculatedTotal;
      final discountAmount =
          double.tryParse(_discountAmountController.text) ?? 0;
      final advanceAmount = double.tryParse(_advanceAmountController.text) ?? 0;
      final balanceAmount =
          double.tryParse(_balanceAmountController.text) ??
          (totalAmount - discountAmount - advanceAmount);

      final provider = context.read<RegistrationProvider>();
      final selectedBranchItem = provider.branches.firstWhere(
        (branch) => branch.name == _selectedBranch,
        orElse: () => BranchItem(
          id: 1,
          name: _selectedBranch!,
          patientsCount: 0,
          location: _selectedLocation!,
          phone: '',
          mail: '',
          address: '',
          gst: '',
          isActive: true,
        ),
      );

      final hour24 = int.parse(_selectedHour!);
      final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
      final amPm = hour24 >= 12 ? 'PM' : 'AM';

      final dateTime =
          '${_treatmentDateController.text}-${hour12.toString().padLeft(2, '0')}:$_selectedMinute $amPm';

      final registrationResult = await provider.registerPatient(
        name: _nameController.text.trim(),
        executive: 'Exec001',
        payment: _paymentMethod,
        phone: _whatsappController.text.trim(),
        address: _addressController.text.trim(),
        totalAmount: totalAmount.toString(),
        discountAmount: discountAmount.toString(),
        advanceAmount: advanceAmount.toString(),
        balanceAmount: balanceAmount.toString(),
        dateTime: dateTime,
        id: '',
        male: maleIds.join(','),
        female: femaleIds.join(','),
        branch: selectedBranchItem.id.toString(),
        treatments: treatmentIds.join(','),
      );

      if (registrationResult['success'] == true) {
      } else {
        throw Exception(
          'API Registration failed: ${registrationResult['message']}',
        );
      }

      await PDFService.generateBookingReceipt(
        patientName: _nameController.text,
        address: _addressController.text,
        whatsappNumber: _whatsappController.text,
        location: _selectedLocation!,
        branch: _selectedBranch!,
        treatmentDate: _treatmentDateController.text,
        treatmentTime: '$_selectedHour:$_selectedMinute',
        treatments: allTreatments,
        totalAmount: totalAmount,
        discountAmount: discountAmount,
        advanceAmount: advanceAmount,
        balanceAmount: balanceAmount,
        paymentMethod: _paymentMethod,
      );

      if (mounted) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Patient registered successfully! ${registrationResult['message'] ?? ''}',
            ),
            backgroundColor: AppColors.primaryGreen,
            duration: const Duration(seconds: 4),
          ),
        );

        Navigator.of(context).pop();
      }
    } catch (e, stackTrace) {
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        _showErrorMessage('Registration failed: ${e.toString()}');
      }
    }
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.errorRed),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8.0),
    child: Text(
      title,
      style: const TextStyle(
        color: AppColors.darkText,
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),
    ),
  );

  Widget _buildTextField({
    required String label,
    required String hintText,
    TextEditingController? controller,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty) _buildSectionTitle(label),
          TextFormField(
            controller: controller,
            decoration: _inputDecoration(hintText: hintText),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String hintText,
    String? value,
    required List<String> items,
    required Function(String?)? onChanged,
    bool isLoading = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty) _buildSectionTitle(label),
          DropdownButtonFormField<String>(
            hint: isLoading
                ? Row(
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Loading...', style: _hintTextStyle()),
                    ],
                  )
                : Text(hintText, style: _hintTextStyle()),
            decoration: _inputDecoration(),
            value: value,
            items: items
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: isLoading ? null : onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeDropdown(
    String hint,
    String? value,
    List<String> items,
    Function(String?)? onChanged,
  ) {
    return DropdownButtonFormField<String>(
      hint: Text(hint, style: _hintTextStyle()),
      decoration: _inputDecoration(),
      value: value,
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildDateField({required String label}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(label),
          TextFormField(
            controller: _treatmentDateController,
            readOnly: true,
            decoration: _inputDecoration().copyWith(
              suffixIcon: const Icon(
                Icons.calendar_today,
                color: AppColors.primaryGreen,
              ),
            ),
            onTap: _selectDate,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOptions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        'Cash',
        'Card',
        'UPI',
      ].map((method) => Expanded(child: _buildRadioOption(method))).toList(),
    );
  }

  Widget _buildRadioOption(String title) {
    return Row(
      children: [
        Radio<String>(
          value: title,
          groupValue: _paymentMethod,
          onChanged: (val) => setState(() => _paymentMethod = val!),
          activeColor: AppColors.primaryGreen,
        ),
        Text(title, style: const TextStyle(fontSize: 16)),
      ],
    );
  }

  InputDecoration _inputDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: _hintTextStyle(),
      filled: true,
      fillColor: AppColors.lightGrey,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      border: _outlineInputBorder(),
      enabledBorder: _outlineInputBorder(),
    );
  }

  TextStyle _hintTextStyle() => const TextStyle(
    color: AppColors.placeholderText,
    fontSize: 14,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w300,
  );

  OutlineInputBorder _outlineInputBorder() => OutlineInputBorder(
    borderRadius: BorderRadius.circular(8.5),
    borderSide: const BorderSide(color: AppColors.subtleGrey, width: 0.85),
  );
}

class TreatmentItemCard extends StatelessWidget {
  final int index;
  final Treatment? treatment;
  final TreatmentItem? treatmentItem;
  final VoidCallback onRemove;
  final VoidCallback onEdit;

  const TreatmentItemCard({
    super.key,
    required this.index,
    this.treatment,
    this.treatmentItem,
    required this.onRemove,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final name = treatment?.name ?? treatmentItem?.name ?? '';
    final maleCount = treatment?.maleCount ?? treatmentItem?.male ?? 0;
    final femaleCount = treatment?.femaleCount ?? treatmentItem?.female ?? 0;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(8.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '${index + 1}. ',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE4E6),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.close,
                    color: AppColors.errorRed,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const SizedBox(width: 20),
              _buildGenderCount('Male', maleCount.toString()),
              const SizedBox(width: 20),
              if (femaleCount > 0)
                _buildGenderCount('Female', femaleCount.toString()),
              const Spacer(),
              GestureDetector(
                onTap: onEdit,
                child: const Icon(
                  Icons.edit,
                  color: AppColors.primaryGreen,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGenderCount(String gender, String count) {
    return Row(
      children: [
        Text(
          gender,
          style: const TextStyle(
            color: AppColors.primaryGreen,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black.withValues(alpha: 0.2)),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            count,
            style: const TextStyle(
              color: Colors.green,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class TreatmentItem {
  String name;
  int male;
  int female;
  TreatmentItem({required this.name, this.male = 0, this.female = 0});
}
