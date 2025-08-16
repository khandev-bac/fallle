import 'package:flutter/material.dart';
import 'package:timevalut/theme/CustomColors.dart';

class GenderDropdown extends StatefulWidget {
  final Function(String?)? onChanged;
  final String? initialValue;
  final String? labeltext;

  const GenderDropdown({
    super.key,
    this.onChanged,
    this.initialValue,
    this.labeltext,
  });

  @override
  State<GenderDropdown> createState() => _GenderDropdownState();
}

class _GenderDropdownState extends State<GenderDropdown> {
  String? selectedGender;

  @override
  void initState() {
    super.initState();
    selectedGender = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: selectedGender,
        decoration: InputDecoration(
          labelText: widget.labeltext ?? 'Gender',
          labelStyle: TextStyle(
            color: Customcolors.lightBlack,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
          prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
        ),
        dropdownColor: Colors.white,
        style: TextStyle(color: Customcolors.black, fontSize: 16),
        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
        items: const [
          DropdownMenuItem(
            value: 'Male',
            child: Row(
              children: [
                Icon(Icons.male, color: Colors.blue, size: 20),
                SizedBox(width: 12),
                Text('Male'),
              ],
            ),
          ),
          DropdownMenuItem(
            value: 'Female',
            child: Row(
              children: [
                Icon(Icons.female, color: Colors.pink, size: 20),
                SizedBox(width: 12),
                Text('Female'),
              ],
            ),
          ),
          DropdownMenuItem(
            value: 'Other',
            child: Row(
              children: [
                Icon(Icons.more_horiz, color: Colors.purple, size: 20),
                SizedBox(width: 12),
                Text('Other'),
              ],
            ),
          ),
        ],
        onChanged: (String? value) {
          setState(() {
            selectedGender = value;
          });
          if (widget.onChanged != null) {
            widget.onChanged!(value);
          }
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select your gender';
          }
          return null;
        },
      ),
    );
  }
}

// Example usage in a form or screen:
class GenderSelectionScreen extends StatefulWidget {
  const GenderSelectionScreen({super.key});

  @override
  State<GenderSelectionScreen> createState() => _GenderSelectionScreenState();
}

class _GenderSelectionScreenState extends State<GenderSelectionScreen> {
  String? selectedGender;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Select Gender'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            GenderDropdown(
              initialValue: selectedGender,
              onChanged: (value) {
                setState(() {
                  selectedGender = value;
                });
                print('Selected gender: $value');
              },
            ),
            const SizedBox(height: 24),
            if (selectedGender != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Text(
                  'Selected: $selectedGender',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
