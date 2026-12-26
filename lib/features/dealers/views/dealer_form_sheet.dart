import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shivam_electricals/features/dealers/controllers/dealer_picker_controller.dart';
import 'package:shivam_electricals/features/dealers/data/models/dealer.dart';

class DealerFormSheet extends StatefulWidget {
  const DealerFormSheet({super.key, required this.controller});

  final DealerPickerController controller;

  @override
  State<DealerFormSheet> createState() => _DealerFormSheetState();
}

class _DealerFormSheetState extends State<DealerFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _type;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final dealer = await widget.controller.createDealer(
      name: _name.text.trim(),
      dealerType: _type!,
      phone: _phone.text.trim(),
    );
    if (dealer != null) Get.back<Dealer>(result: dealer);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New dealer', style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => (value == null || value.trim().length < 2)
                    ? 'Enter a name'
                    : null,
              ),
              const SizedBox(height: 12),
              Obx(() {
                final types =
                    controller.typeInfo.value?.types ?? const <DealerType>[];
                return DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: [
                    for (final type in types)
                      DropdownMenuItem<String>(
                        value: type.value,
                        child: Text(type.label),
                      ),
                  ],
                  onChanged: (value) => setState(() => _type = value),
                  validator: (value) => value == null ? 'Choose a type' : null,
                );
              }),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone (optional)',
                ),
              ),
              const SizedBox(height: 20),
              Obx(
                () => FilledButton(
                  onPressed: controller.busy.value ? null : _submit,
                  child: controller.busy.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save dealer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
