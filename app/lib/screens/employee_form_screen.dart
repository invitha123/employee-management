import 'package:flutter/material.dart';

import '../models/employee.dart';
import '../services/employee_service.dart';
import '../utils.dart';

/// Add (employee == null) or edit an employee. Pops `true` after a save.
class EmployeeFormScreen extends StatefulWidget {
  const EmployeeFormScreen({super.key, required this.repository, this.employee});
  final EmployeeRepository repository;
  final Employee? employee;

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.employee?.name);
  late final _email = TextEditingController(text: widget.employee?.email);
  late final _department =
      TextEditingController(text: widget.employee?.department);
  late final _designation =
      TextEditingController(text: widget.employee?.designation);
  late DateTime? _joined = DateTime.tryParse(widget.employee?.joiningDate ?? '');
  late bool _active = widget.employee?.isActive ?? true;

  Map<String, String> _serverErrors = {};
  bool _saving = false;
  String? _dateError;

  bool get _isEdit => widget.employee != null;

  @override
  void dispose() {
    for (final c in [_name, _email, _department, _designation]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v, String field) {
    if (_serverErrors[field] != null) return _serverErrors[field];
    if (v == null || v.trim().isEmpty) return 'Required';
    return null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _joined ?? now,
      firstDate: DateTime(1980),
      lastDate: now, // backend also rejects future dates
      helpText: 'Joining date',
    );
    if (picked != null) {
      setState(() {
        _joined = picked;
        _dateError = null;
      });
    }
  }

  Future<void> _save() async {
    _serverErrors = {};
    setState(() => _dateError = _joined == null ? 'Required' : null);
    if (!_formKey.currentState!.validate() || _joined == null) return;

    final input = EmployeeInput(
      name: _name.text.trim(),
      email: _email.text.trim(),
      department: _department.text.trim(),
      designation: _designation.text.trim(),
      joiningDate: isoDate(_joined!),
      isActive: _active,
    );

    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await widget.repository.update(widget.employee!.id, input);
      } else {
        await widget.repository.create(input);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverErrors = e.fieldErrors;
        _dateError = e.fieldErrors['joining_date'];
      });
      _formKey.currentState!.validate(); // show server messages under fields
      if (e.fieldErrors.isEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit employee' : 'Add employee')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _field(_name, 'Full name', Icons.person_outline,
                    validator: (v) => _required(v, 'name')),
                _field(_email, 'Email', Icons.mail_outline,
                    keyboard: TextInputType.emailAddress, validator: (v) {
                  final base = _required(v, 'email');
                  if (base != null) return base;
                  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())
                      ? null
                      : 'Enter a valid email';
                }),
                _field(_department, 'Department', Icons.apartment_outlined,
                    validator: (v) => _required(v, 'department')),
                _field(_designation, 'Designation', Icons.badge_outlined,
                    validator: (v) => _required(v, 'designation')),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Joining date',
                        prefixIcon: const Icon(Icons.event_outlined),
                        errorText: _dateError,
                        border: const OutlineInputBorder(),
                      ),
                      child: Text(_joined == null
                          ? 'Select date'
                          : prettyDate(isoDate(_joined!))),
                    ),
                  ),
                ),
                Card(
                  margin: EdgeInsets.zero,
                  elevation: 0,
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  child: SwitchListTile(
                    title: const Text('Active employee'),
                    subtitle: const Text(
                        'Only active employees can be highlighted green'),
                    value: _active,
                    onChanged: (v) => setState(() => _active = v),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.check),
                  label: Text(_isEdit ? 'Save changes' : 'Add employee'),
                  style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {String? Function(String?)? validator, TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }
}
