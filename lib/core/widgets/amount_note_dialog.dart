import 'package:flutter/material.dart';

typedef AmountNote = ({double amount, String note});

Future<AmountNote?> showAmountNoteDialog({
  required BuildContext context,
  required String title,
  required String amountLabel,
  bool allowNegative = false,
  bool noteRequired = false,
}) {
  return showDialog<AmountNote>(
    context: context,
    builder: (_) => _AmountNoteDialog(
      title: title,
      amountLabel: amountLabel,
      allowNegative: allowNegative,
      noteRequired: noteRequired,
    ),
  );
}

class _AmountNoteDialog extends StatefulWidget {
  const _AmountNoteDialog({
    required this.title,
    required this.amountLabel,
    required this.allowNegative,
    required this.noteRequired,
  });

  final String title;
  final String amountLabel;
  final bool allowNegative;
  final bool noteRequired;

  @override
  State<_AmountNoteDialog> createState() => _AmountNoteDialogState();
}

class _AmountNoteDialogState extends State<_AmountNoteDialog> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _amountError;
  String? _noteError;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final value = double.tryParse(_amount.text.trim());
    String? amountError;
    String? noteError;

    if (value == null) {
      amountError = 'Enter an amount';
    } else if (!widget.allowNegative && value < 0) {
      amountError = 'Cannot be negative';
    } else if (widget.allowNegative && value == 0) {
      amountError = 'Cannot be zero';
    } else if ((value * 100 - (value * 100).round()).abs() > 1e-6) {
      amountError = 'At most 2 decimals';
    }

    final note = _note.text.trim();
    if (widget.noteRequired && note.length < 3) {
      noteError = 'Write a short reason';
    }

    if (amountError != null || noteError != null) {
      setState(() {
        _amountError = amountError;
        _noteError = noteError;
      });
      return;
    }
    Navigator.of(context).pop((amount: value!, note: note));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: InputDecoration(
              labelText: widget.amountLabel,
              errorText: _amountError,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: widget.noteRequired ? 'Reason' : 'Note (optional)',
              errorText: _noteError,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
