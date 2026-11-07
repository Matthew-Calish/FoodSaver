import 'package:flutter/material.dart';

/// Pyta, czy porzucić niezapisane produkty. Zwraca true, jeśli użytkownik potwierdził.
Future<bool> showDiscardDialog(BuildContext context) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Porzucić dodawanie?'),
      content: const Text('Niezapisane produkty zostaną utracone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Zostań'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Porzuć'),
        ),
      ],
    ),
  );
  return res ?? false;
}
