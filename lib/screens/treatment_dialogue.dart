import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'patient_registration_screen.dart';
import '../providers/registration_provider.dart';

class TreatmentDialog extends StatefulWidget {
  final Treatment? treatment;
  final Function(Treatment) onSave;

  const TreatmentDialog({super.key, this.treatment, required this.onSave});

  @override
  State<TreatmentDialog> createState() => _TreatmentDialogState();
}

class _TreatmentDialogState extends State<TreatmentDialog> {
  String? _selectedTreatment;
  int _maleCount = 0;
  int _femaleCount = 0;

  @override
  void initState() {
    super.initState();
    if (widget.treatment != null) {
      _selectedTreatment = widget.treatment!.name;
      _maleCount = widget.treatment!.maleCount;
      _femaleCount = widget.treatment!.femaleCount;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 348,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 4,
              offset: Offset(2, 2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Choose Treatment Section
            const Text(
              'Choose Treatment',
              style: TextStyle(
                color: Color(0xFF404040),
                fontSize: 16,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),

            // Treatment Dropdown
            Consumer<RegistrationProvider>(
              builder: (context, provider, child) {
                final treatments = provider.treatments;

                return Container(
                  width: double.infinity,
                  height: 50,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedTreatment,
                      hint: provider.isLoadingTreatments
                          ? Row(
                              children: [
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF006837),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Loading treatments...',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              'Choose preferred treatment',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Color(0xFF006837),
                        size: 24,
                      ),
                      isExpanded: true,
                      items: treatments.map((treatment) {
                        return DropdownMenuItem<String>(
                          value: treatment.name,
                          child: Text(
                            treatment.name,
                            style: const TextStyle(
                              color: Color(0xFF404040),
                              fontSize: 14,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: provider.isLoadingTreatments
                          ? null
                          : (String? newValue) {
                              setState(() {
                                _selectedTreatment = newValue;
                              });
                            },
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            // Add Patients Section
            const Text(
              'Add Patients',
              style: TextStyle(
                color: Color(0xFF404040),
                fontSize: 16,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 15),

            // Male Counter
            _buildPatientCounter('Male', _maleCount, (count) {
              setState(() {
                _maleCount = count;
              });
            }),

            const SizedBox(height: 20),

            // Female Counter
            _buildPatientCounter('Female', _femaleCount, (count) {
              setState(() {
                _femaleCount = count;
              });
            }),

            const SizedBox(height: 40),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveTreatment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF006837),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.52),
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
          ],
        ),
      ),
    );
  }

  Widget _buildPatientCounter(
    String gender,
    int count,
    Function(int) onChanged,
  ) {
    return Row(
      children: [
        // Gender Label
        Container(
          width: 100,
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          decoration: BoxDecoration(
            // color: const Color(0x3FD9D9D9),
            border: Border.all(
              width: 0.85,
              color: Colors.black.withValues(alpha: 0.25),
            ),
            borderRadius: BorderRadius.circular(8.53),
          ),
          child: Center(
            child: Text(
              gender,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 14,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
        ),

        const SizedBox(width: 20),

        // Minus Button
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF006837),
            borderRadius: BorderRadius.circular(29),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33006837),
                blurRadius: 4,
                offset: Offset(2, 2),
                spreadRadius: 0,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.remove, color: Colors.white, size: 20),
            onPressed: count > 0 ? () => onChanged(count - 1) : null,
          ),
        ),

        const SizedBox(width: 8),

        // Count Display
        Container(
          width: 48,
          height: 44,
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: Colors.black.withValues(alpha: 0.30),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: const TextStyle(
                color: Color(0xFF006837),
                fontSize: 16,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),

        const SizedBox(width: 8),

        // Plus Button
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF006837),
            borderRadius: BorderRadius.circular(29),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33006837),
                blurRadius: 4,
                offset: Offset(2, 2),
                spreadRadius: 0,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.add, color: Colors.white, size: 20),
            onPressed: () => onChanged(count + 1),
          ),
        ),
      ],
    );
  }

  void _saveTreatment() {
    if (_selectedTreatment != null && (_maleCount > 0 || _femaleCount > 0)) {
      final treatment = Treatment(
        name: _selectedTreatment!,
        maleCount: _maleCount,
        femaleCount: _femaleCount,
      );
      widget.onSave(treatment);
      Navigator.of(context).pop();
    } else {
      // Show error message if no treatment selected or no patients added
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a treatment and add at least one patient',
          ),
          backgroundColor: Color(0xFFEA0000),
        ),
      );
    }
  }
}
