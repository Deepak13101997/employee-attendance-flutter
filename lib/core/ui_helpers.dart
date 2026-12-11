import 'package:flutter/material.dart';

/// கீழே ஒரு சிறிய செய்தி காட்டும் (Kivy-ன் toast போல)
void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}

/// எல்லா text field-க்கும் ஒரே தோற்றம் (வட்டமான border + icon)
InputDecoration fieldDecoration(String label, {IconData? icon, String? hint, Widget? suffix}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon),
    suffixIcon: suffix,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
  );
}
