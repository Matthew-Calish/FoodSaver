import 'package:flutter/material.dart';
import '../database/recipe.dart';

Widget foodSaverGradientContainer({
  Key? key,
  required Widget child,
  double borderRadius = 0,
}) {
  return Container(
    key: key,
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

BoxDecoration dynamicGradientBoxDecoration(dynamic matchTypeOrActive){
  List<Color> colors;
  
  if (matchTypeOrActive is bool) {
    if (matchTypeOrActive) {
      colors = foodSaverMainColors;
    } else {
      return _inactiveDecoration();
    }
  } else if (matchTypeOrActive is IngredientMatchType) {
    if (matchTypeOrActive == IngredientMatchType.direct) {
      colors = foodSaverMainColors;
    } else if (matchTypeOrActive == IngredientMatchType.alternative) {
      colors = foodSaverAlternativeColors;
    } else {
      return _inactiveDecoration();
    }
  } else {
    return _inactiveDecoration();
  }

  return BoxDecoration(
    gradient: LinearGradient(
      colors: colors,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(30.0),
  );
}

BoxDecoration _inactiveDecoration() {
  return BoxDecoration(
    gradient: LinearGradient(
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

const List<Color> foodSaverAlternativeColors = [
  Color(0xFFFFA726),
  Color(0xFFFB8C00),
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
