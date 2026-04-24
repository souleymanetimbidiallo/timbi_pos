import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class PinDialog extends StatefulWidget {
  const PinDialog({super.key});

  @override
  State<PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<PinDialog> {
  final pinController = TextEditingController();
  String? error;

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
  }

  void _validate() {
    if (pinController.text.trim() == '1234') {
      Navigator.pop(context, true);
      return;
    }

    setState(() {
      error = 'Code PIN incorrect';
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Accès manager'),
      content: TextField(
        controller: pinController,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: 4,
        decoration: InputDecoration(
          labelText: 'Code PIN',
          errorText: error,
        ),
        onSubmitted: (_) => _validate(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _validate,
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primary,
          ),
          child: const Text('Valider'),
        ),
      ],
    );
  }
}