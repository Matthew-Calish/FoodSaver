import 'package:flutter/material.dart';

Widget foodSaverGradientContainer({
  required Widget child,
  double borderRadius = 0,
}) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: const LinearGradient(
        colors: [
          Color(0xFF66BB6A), // Jasny zielony
          Color(0xFF2E7D32), // Ciemny zielony
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: child,
  );
}

PreferredSizeWidget? secondaryScreenAppBar(BuildContext context, String title) {
  return AppBar(
    title: GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
    ),
    leading: IconButton(
      icon: const Icon(Icons.arrow_back, color: Colors.white),
      onPressed: () => Navigator.pop(context),
    ),
    centerTitle: true,
    backgroundColor: Colors.transparent,
    flexibleSpace: foodSaverGradientContainer(
      borderRadius: 0,
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      ),
    ),
  );
}

PopupMenuItem<String> buildSortMenuItem(String value, String text, IconData icon) {
  return PopupMenuItem<String>(
    value: value,
    child: Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[700]),
        const SizedBox(width: 12),
        Text(text, style: const TextStyle(fontSize: 14)),
      ],
    ),
  );
}
