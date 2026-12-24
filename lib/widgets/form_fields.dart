import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/date_format_id.dart';

InputDecoration appInputDecoration({
  required String label,
  required IconData icon,
  String? hint,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    labelText: label,
    hintText: hint,
    counterText: '',
    prefixIcon: Icon(icon, color: kPrimary, size: 22),
    filled: true,
    fillColor: kSurface,
    border: border(kBorder),
    enabledBorder: border(kBorder),
    focusedBorder: border(kPrimary, 2),
  );
}

FormFieldValidator<String> requiredField(String message) =>
    (value) => value == null || value.trim().isEmpty ? message : null;

class AppFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int maxLines;

  const AppFormField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.validator,
    this.keyboardType,
    this.maxLength,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLength: maxLength,
      maxLines: maxLines,
      decoration: appInputDecoration(label: label, hint: hint, icon: icon),
    );
  }
}

class AppDateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  const AppDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pickDate(context),
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        isEmpty: value == null,
        decoration: appInputDecoration(
          label: label,
          icon: Icons.calendar_today_rounded,
        ),
        child: value == null ? null : Text(formatDateId(value!)),
      ),
    );
  }
}

/// Tombol batal dan simpan. Saat menyimpan, tombol simpan jadi loading.
class FormButtons extends StatelessWidget {
  final bool isSaving;
  final String saveLabel;
  final VoidCallback onSave;

  const FormButtons({
    super.key,
    required this.isSaving,
    required this.saveLabel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isSaving ? null : () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: isSaving ? null : onSave,
            child: isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(saveLabel, textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }
}
