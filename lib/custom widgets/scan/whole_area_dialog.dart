import 'package:flutter/material.dart';

Future<bool> showWholeAreaDialog(BuildContext context) async {
  final bool? start = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      content: const Text(
        'The robot will drive everywhere it can reach. '
        'Make sure stairs and drops are blocked.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Start'),
        ),
      ],
    ),
  );
  return start ?? false;
}
