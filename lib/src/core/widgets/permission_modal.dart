import 'package:flutter/material.dart';

Future<T?> showPermissionModal<T>(
  BuildContext context, {
  required String title,
  required String rationale,
  required VoidCallback onAllowPressed,
}) {
  return showDialog<T>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(rationale),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Not Now')),
        ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onAllowPressed();
            },
            child: const Text('Allow')),
      ],
    ),
  );
}
