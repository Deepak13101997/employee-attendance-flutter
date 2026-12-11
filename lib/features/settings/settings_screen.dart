import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_exception.dart';
import '../../core/date_helper.dart';
import '../../core/ui_helpers.dart';
import '../../data/models/app_settings.dart';
import '../../services/backup_service.dart';
import '../auth/auth_provider.dart';
import 'settings_provider.dart';

enum _Kind { time, number, text }

class _Field {
  final String key, label;
  final _Kind kind;
  final IconData icon;
  const _Field(this.key, this.label, this.kind, this.icon);
}

/// பழைய SETTING_FIELDS பட்டியல் (weekly_off தவிர - அதற்குத் தனி chips)
const _fields = <_Field>[
  _Field('shift_start', 'Shift start', _Kind.time, Icons.login),
  _Field('shift_end', 'Shift end', _Kind.time, Icons.logout),
  _Field('grace_minutes', 'Late grace period (minutes)', _Kind.number, Icons.hourglass_bottom),
  _Field('half_day_hours', 'Worked hours below this = Half Day', _Kind.number, Icons.timelapse),
  _Field('standard_hours', 'Standard working hours per day', _Kind.number, Icons.schedule),
  _Field('late_fine', 'Late deduction per late entry', _Kind.number, Icons.money_off),
  _Field('ot_multiplier', 'Overtime rate multiplier', _Kind.number, Icons.more_time),
  _Field('currency', 'Currency label', _Kind.text, Icons.payments_outlined),
];

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _ctrl = {for (final f in _fields) f.key: TextEditingController()};
  int _weeklyOff = 6;

  final _curPw = TextEditingController();
  final _newPw = TextEditingController();
  final _confPw = TextEditingController();
  bool _importing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final sp = context.read<SettingsProvider>();
      await sp.load();
      if (mounted) _fill(sp.settings);
    });
  }

  @override
  void dispose() {
    for (final c in [..._ctrl.values, _curPw, _newPw, _confPw]) {
      c.dispose();
    }
    super.dispose();
  }

  /// DB மதிப்புகளை text field-களில் நிரப்பு
  void _fill(AppSettings s) {
    for (final f in _fields) {
      _ctrl[f.key]!.text = s.text(f.key);
    }
    setState(() => _weeklyOff = s.weeklyOff);
  }

  String? _validate(_Field f, String? v) {
    final t = (v ?? '').trim();
    switch (f.kind) {
      case _Kind.time:
        return DateHelper.tryNormTime(t) == null ? 'Use HH:MM (24-hour)' : null;
      case _Kind.number:
        return double.tryParse(t) == null ? 'Enter a number' : null;
      case _Kind.text:
        return t.isEmpty ? 'Required' : null;
    }
  }

  Future<void> _pickTime(TextEditingController c) async {
    final parts = c.text.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 9,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
    final t = await showTimePicker(context: context, initialTime: initial);
    if (t != null) {
      c.text = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    final values = <String, String>{
      for (final f in _fields)
        f.key: f.kind == _Kind.time ? DateHelper.tryNormTime(_ctrl[f.key]!.text)! : _ctrl[f.key]!.text.trim(),
      'weekly_off': _weeklyOff.toString(),
    };
    await context.read<SettingsProvider>().saveAll(values);
    if (mounted) showSnack(context, 'Settings saved');
  }

  Future<void> _changePassword() async {
    if (_newPw.text.length < 6) {
      showSnack(context, 'New password must be at least 6 characters');
    } else if (_newPw.text != _confPw.text) {
      showSnack(context, 'Passwords do not match');
    } else {
      final ok = await context.read<AuthProvider>().changePassword(_curPw.text, _newPw.text);
      if (!mounted) return;
      if (ok) {
        _curPw.clear();
        _newPw.clear();
        _confPw.clear();
        showSnack(context, 'Password changed');
      } else {
        showSnack(context, 'Current password is wrong');
      }
    }
  }

  /// பழைய Python app-ன் attendance.db-ஐத் தேர்ந்தெடுத்து import செய்
  Future<void> _importOldDb() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Import old data?'),
        content: const Text(
          'Select the attendance.db file from your old Python app.\n\n'
          'Current data in this app will be REPLACED. '
          'A backup copy of the current data is saved automatically first.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('CANCEL')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('CHOOSE FILE')),
        ],
      ),
    );
    if (proceed != true) return;

    // .db வகையை Android சரியாக அடையாளம் காணாததால் FileType.any
    final picked = await FilePicker.platform.pickFiles(type: FileType.any);
    final path = picked?.files.single.path;
    if (path == null) return;

    setState(() => _importing = true);
    try {
      final r = await BackupService().importDatabase(path);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (d) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 40),
          title: const Text('Import successful'),
          content: Text('Employees: ${r.employees}\nAttendance records: ${r.attendance}\n'
              'Advances: ${r.advances}\n\nPlease login again.\n(Your old Python admin password applies now.)'),
          actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('OK'))],
        ),
      );
      if (!mounted) return;
      context.read<AuthProvider>().logout(); // புதிய DB-ன் admin-ஆக மீண்டும் login
    } on AppException catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (e) {
      if (mounted) showSnack(context, 'Import failed: $e');
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Card.filled(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
            ]),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // ---------- வேலை விதிகள் ----------
          Form(
            key: _formKey,
            child: _section('Work rules', Icons.rule, [
              for (final f in _fields) ...[
                TextFormField(
                  controller: _ctrl[f.key],
                  readOnly: f.kind == _Kind.time,
                  onTap: f.kind == _Kind.time ? () => _pickTime(_ctrl[f.key]!) : null,
                  keyboardType: f.kind == _Kind.number
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : TextInputType.text,
                  decoration: fieldDecoration(f.label, icon: f.icon),
                  validator: (v) => _validate(f, v),
                ),
                const SizedBox(height: 14),
              ],
              Text('Weekly off', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (var i = 0; i < 7; i++)
                    ChoiceChip(
                      label: Text(dayNames[i]),
                      selected: _weeklyOff == i, // i = Python எண் (Mon=0)
                      onSelected: (_) => setState(() => _weeklyOff = i),
                    ),
                  ChoiceChip(
                    label: const Text('None'),
                    selected: _weeklyOff == -1,
                    onSelected: (_) => setState(() => _weeklyOff = -1),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save_outlined),
                label: const Text('SAVE SETTINGS'),
              ),
            ]),
          ),

          // ---------- password ----------
          _section('Change admin password', Icons.lock_reset, [
            TextField(
                controller: _curPw,
                obscureText: true,
                decoration: fieldDecoration('Current password', icon: Icons.lock_outline)),
            const SizedBox(height: 14),
            TextField(
                controller: _newPw,
                obscureText: true,
                decoration: fieldDecoration('New password (min 6)', icon: Icons.password)),
            const SizedBox(height: 14),
            TextField(
                controller: _confPw,
                obscureText: true,
                decoration: fieldDecoration('Confirm new password', icon: Icons.password)),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              onPressed: _changePassword,
              icon: const Icon(Icons.check),
              label: const Text('CHANGE PASSWORD'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
          ]),

          // ---------- பழைய data migration ----------
          _section('Data migration', Icons.move_to_inbox, [
            const Text('Bring your data from the old Python (KivyMD) app. '
                'Copy attendance.db to your phone first, then choose it here.'),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: _importing ? null : _importOldDb,
              icon: _importing
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Icon(Icons.upload_file),
              label: const Text('IMPORT OLD attendance.db'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
          ]),
        ],
      ),
    );
  }
}
