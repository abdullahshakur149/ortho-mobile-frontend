import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:orthorec/ui/colors/colors.dart';

// Data Registration Field For DOB and DOJ
class DobPickerField extends StatefulWidget {
  final String label;
  final String? initialValue;
  final ValueChanged<String> onChanged;

  const DobPickerField({
    Key? key,
    required this.label,
    required this.onChanged,
    this.initialValue,
  }) : super(key: key);

  @override
  _DobPickerFieldState createState() => _DobPickerFieldState();
}

class _DobPickerFieldState extends State<DobPickerField> {
  String? selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialValue ?? "";
  }

  void _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      String formatted = DateFormat('yyyy-MM-dd').format(picked);
      setState(() {
        selectedDate = formatted;
      });
      widget.onChanged(formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _selectDate,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          color: AppColors.grey200,
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedDate?.isEmpty ?? true ? widget.label : selectedDate!,
              style: const TextStyle(fontSize: 16),
            ),
            const Icon(Icons.calendar_month_outlined),
          ],
        ),
      ),
    );
  }
}

// Data Registration Gender Drop Down
Widget buildDropdown(
  String label,
  List<String> items,
  Function(String?) onChanged, {
  String? Function(String?)? validator,
}) {
  return Container(
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(60),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      boxShadow: [
        BoxShadow(
          color: AppColors.grey.withValues(alpha: 0.1),
          spreadRadius: 1,
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.primary, fontSize: 16),
        prefixIcon: Icon(
          label.toLowerCase().contains('gender')
              ? Icons.person_outline
              : Icons.arrow_drop_down,
          color: AppColors.primary,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(60),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(60),
          borderSide: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(60),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 15,
        ),
        filled: true,
        fillColor: AppColors.background,
      ),
      items: items.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Row(
            children: [
              if (label.toLowerCase().contains('gender'))
                Icon(
                  value == 'Male'
                      ? Icons.male
                      : value == 'Female'
                      ? Icons.female
                      : Icons.transgender,
                  color: AppColors.primary,
                  size: 20,
                ),
              const SizedBox(width: 10),
              Text(
                value,
                style: const TextStyle(color: AppColors.primary, fontSize: 16),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
      dropdownColor: AppColors.background,
      icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
      isExpanded: true,
      style: const TextStyle(color: AppColors.primary, fontSize: 16),
      hint: Text(
        'Select $label',
        style: TextStyle(
          color: AppColors.primary.withValues(alpha: 0.7),
          fontSize: 16,
        ),
      ),
    ),
  );
}

// Data Registration TextField
Widget buildTextField(
  String label,
  Function(String) onChanged, {
  String? Function(String?)? validator,
  TextEditingController? controller,
  IconData? prefixIcon,
  int? maxLines,
  bool isPassword = false,
  String? initialValue,
}) {
  return Container(
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(60),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      boxShadow: [
        BoxShadow(
          color: AppColors.grey.withValues(alpha: 0.1),
          spreadRadius: 1,
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: TextFormField(
      controller: controller,
      obscureText: isPassword,
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.primary, fontSize: 16),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: AppColors.primary)
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(60),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(60),
          borderSide: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(60),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 15,
        ),
        filled: true,
        fillColor: AppColors.background,
      ),
      onChanged: onChanged,
      validator: validator,
    ),
  );
}
