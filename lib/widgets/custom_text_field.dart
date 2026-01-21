import 'package:flutter/material.dart';

Widget buildTextField({required String label, required IconData icon, bool obscureText = false, TextEditingController? controller}) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.grey.shade300),
    ),
    child: TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        border: InputBorder.none,
        labelText: label,
        icon: Icon(icon, color: Color(0xFF5E8B7E)),
      ),
    ),
  );
}
