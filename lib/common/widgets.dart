import 'package:flutter/material.dart';

Widget foodSaverGradientContainer({
  required Widget child,
  double borderRadius = 0,
}) {
  return Container(
    decoration: foodSaverBoxDecoration(borderRadius),
    child: child,
  );
}

BoxDecoration foodSaverBoxDecoration(double borderRadius){
  return BoxDecoration(
    borderRadius: BorderRadius.circular(borderRadius),
    gradient: const LinearGradient(
      colors: foodSaverMainColors,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
}

BoxDecoration dynamicGradientBoxDecoration(bool isActive){
  return BoxDecoration(

    gradient: isActive ? const LinearGradient(
      colors: foodSaverMainColors,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ): LinearGradient(
      colors: [
        Colors.transparent.withOpacity(0.02),
        Colors.transparent.withOpacity(0.06),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(30.0),
  );
}

const List<Color> foodSaverMainColors = [
  Color(0xFF66BB6A),
  Color(0xFF2E7D32),
];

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
