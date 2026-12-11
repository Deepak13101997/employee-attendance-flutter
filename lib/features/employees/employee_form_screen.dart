import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_exception.dart';
import '../../core/date_helper.dart';
import '../../core/ui_helpers.dart';
import '../../data/models/employee.dart';
import 'employee_provider.dart';

/// Employee சேர்க்க / திருத்த முழுத்திரை form (பழைய app-ல் dialog-ஆக இருந்தது).
class EmployeeFormScreen extends StatefulWidget {
  final Employee? employee; // null = புதியது
  const EmployeeFormScreen({super.key, this.employee});

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>(); // validation-ஐ இயக்க
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _designation = TextEditingController();
  final _basic = TextEditingController();
  final _joinDate = TextEditingController();
  bool _saving = false;

  bool get _isEdit => widget.employee != null;

  @override
  void initState() {
    super.initState();
    final e = widget.employee;
    if (e != null) {
      _code.text = e.empCode;
      _name.text = e.name;
      _phone.text = e.phone;
      _designation.text = e.designation;
      _basic.text = e.basicSalary.toString();
      _joinDate.text = e.joinDate;
    } else {
      _joinDate.text = DateHelper.day(DateTime.now());
      // புதிய ID-ஐ DB-யிலிருந்து எடுத்து (EMP005 போல) நிரப்பு
      context.read<EmployeeProvider>().nextCode().then((c) {
        if (mounted) _code.text = c;
      });
    }
  }

  @override
  void dispose() {
    for (final c in [_code, _name, _phone, _designation, _basic, _joinDate]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_joinDate.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) _joinDate.text = DateHelper.day(picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return; // தவறு இருந்தால் field-க்குக் கீழே சிவப்பு செய்தி
    final provider = context.read<EmployeeProvider>();
    setState(() => _saving = true);
    try {
      await provider.save(Employee(
        id: widget.employee?.id,
        empCode: _code.text.trim(),
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        designation: _designation.text.trim(),
        basicSalary: double.parse(_basic.text.trim().isEmpty ? '0' : _basic.text.trim()),
        joinDate: _joinDate.text.trim(),
      ));
      if (!mounted) return;
      Navigator.of(context).pop(true); // true = சேமிக்கப்பட்டது (முந்தைய screen-க்கு தகவல்)
    } on AppException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Employee' : 'Add Employee')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              decoration: fieldDecoration('Employee ID', icon: Icons.tag),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Employee ID is required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: fieldDecoration('Name', icon: Icons.person_outline),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: fieldDecoration('Phone', icon: Icons.phone_outlined),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _designation,
              textCapitalization: TextCapitalization.words,
              decoration: fieldDecoration('Designation', icon: Icons.work_outline),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _basic,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: fieldDecoration('Basic Salary (monthly)', icon: Icons.currency_rupee),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return null; // காலி = 0
                final n = double.tryParse(t);
                if (n == null || n < 0) return 'Enter a valid amount';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _joinDate,
              readOnly: true, // கையால் தட்டச்சு இல்லை; picker மட்டும்
              onTap: _pickDate,
              decoration: fieldDecoration('Join Date', icon: Icons.event_outlined),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Icon(Icons.save_outlined),
              label: const Text('SAVE'),
            ),
          ],
        ),
      ),
    );
  }
}
