import 'package:flutter/material.dart';

import '../api.dart';
import '../item.dart';
import '../rules.dart';
import '../storage.dart';

/// Add screen (item == null) or Edit screen (item != null).
class FormScreen extends StatefulWidget {
  final PantryItem? item;

  const FormScreen({super.key, this.item});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _barcodeController = TextEditingController();

  DateTime? _expiry;
  String? _dateError;
  bool _submitted = false; // show errors live after the first Save
  bool _loading = false; // barcode lookup in progress
  String? _lookupMessage;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _nameController.text = item.name;
      _priceController.text = item.price.toStringAsFixed(2);
      _barcodeController.text = item.barcode;
      _expiry = item.expiry;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    // When adding, the date cannot be in the past.
    final firstDate = _isEdit ? DateTime(2000) : today;
    var initial = _expiry ?? today;
    if (initial.isBefore(firstDate)) initial = firstDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _expiry = picked;
        _dateError = null;
      });
    }
  }

  Future<void> _lookUp() async {
    final code = _barcodeController.text.trim();
    if (code.isEmpty) {
      setState(() => _lookupMessage = 'Enter a barcode first');
      return;
    }

    setState(() {
      _loading = true;
      _lookupMessage = null;
    });

    String message;
    try {
      final name = await fetchProductName(code);
      if (name == null) {
        message = 'Product not found';
      } else {
        _nameController.text = name;
        message = 'Found: $name';
      }
    } catch (e) {
      message = 'No connection, try again';
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      _lookupMessage = message;
    });
  }

  Future<void> _save() async {
    final today = dateOnly(DateTime.now());

    String? dateError;
    if (_expiry == null) {
      dateError = 'Please choose an expiry date';
    } else if (!_isEdit && _expiry!.isBefore(today)) {
      dateError = 'Expiry date cannot be in the past';
    }

    final fieldsOk = _formKey.currentState!.validate();
    setState(() {
      _submitted = true;
      _dateError = dateError;
    });
    // Nothing is saved until the whole form is valid.
    if (!fieldsOk || dateError != null) return;

    final item = PantryItem(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      expiry: dateOnly(_expiry!),
      price: double.parse(_priceController.text.trim()),
      barcode: _barcodeController.text.trim(),
    );

    if (_isEdit) {
      await Storage.updateItem(item);
    } else {
      await Storage.addItem(item);
    }

    if (!mounted) return;
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final isError = _lookupMessage == 'Product not found' ||
        _lookupMessage == 'No connection, try again' ||
        _lookupMessage == 'Enter a barcode first';

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit item' : 'Add item')),
      body: Form(
        key: _formKey,
        autovalidateMode:
            _submitted ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ----- Barcode (optional) + Look up -----
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _barcodeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Barcode (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    // Disabled while waiting for the answer.
                    onPressed: _loading ? null : _lookUp,
                    child: const Text('Look up'),
                  ),
                ),
              ],
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_lookupMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _lookupMessage!,
                  style: TextStyle(color: isError ? Colors.red : Colors.green),
                ),
              ),
            const SizedBox(height: 16),

            // ----- Name -----
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                helperText: 'Required, at most 40 characters',
                border: OutlineInputBorder(),
              ),
              validator: validateName,
            ),
            const SizedBox(height: 16),

            // ----- Expiry date (date picker) -----
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Expiry date',
                  errorText: _dateError,
                  border: const OutlineInputBorder(),
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(
                  _expiry == null ? 'Tap to choose a date' : formatDate(_expiry!),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ----- Price (my extra field) -----
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price',
                suffixText: currency,
                border: OutlineInputBorder(),
              ),
              validator: validatePrice,
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
