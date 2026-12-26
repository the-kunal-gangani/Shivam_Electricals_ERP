import 'package:flutter/material.dart';

Future<double?> showNumberDialog({
  required BuildContext context,
  required String title,
  required String label,
  double? initial,
  bool integer = false,
  double min = 0,
}) {
  return showDialog<double>(
    context: context,
    builder: (_) => _NumberDialog(
      title: title,
      label: label,
      initial: initial,
      integer: integer,
      min: min,
    ),
  );
}

class _NumberDialog extends StatefulWidget {
  const _NumberDialog({
    required this.title,
    required this.label,
    required this.integer,
    required this.min,
    this.initial,
  });

  final String title;
  final String label;
  final double? initial;
  final bool integer;
  final double min;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final TextEditingController _text;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final start = initial == null
        ? ''
        : (widget.integer || initial == initial.roundToDouble())
        ? initial.round().toString()
        : initial.toStringAsFixed(2);
    _text = TextEditingController(text: start);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final value = double.tryParse(_text.text.trim());
    if (value == null) {
      setState(() => _error = 'Enter a number');
      return;
    }
    if (value < widget.min) {
      setState(() => _error = 'Must be at least ${widget.min.round()}');
      return;
    }
    if (widget.integer && value != value.roundToDouble()) {
      setState(() => _error = 'Whole numbers only');
      return;
    }
    if (!widget.integer && (value * 100 - (value * 100).round()).abs() > 1e-6) {
      setState(() => _error = 'At most 2 decimals');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _text,
        autofocus: true,
        keyboardType: TextInputType.numberWithOptions(decimal: !widget.integer),
        decoration: InputDecoration(labelText: widget.label, errorText: _error),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: _submit,
          child: const Text('OK'),
        ),
      ],
    );
  }
}
