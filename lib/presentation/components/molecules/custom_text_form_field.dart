//(REFACTOR):
// Creamos un widget 'molécula' reutilizable llamado CustomTextFormField.
// 1. Centralizamos el estilo y la lógica de un campo de texto en un solo lugar.
// 2. Hacemos el código de la pantalla del formulario más limpio y legible.
// 3. Mejoramos el rendimiento al crear widgets más pequeños y específicos.
// 4. Facilitamos la consistencia visual en toda la app.
import 'package:flutter/material.dart';

class CustomTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  const CustomTextFormField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.validator,
    this.keyboardType,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        filled: true,
        fillColor: Colors.grey[100],
        suffixIcon: suffixIcon,
      ),
      keyboardType: keyboardType,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }
}
