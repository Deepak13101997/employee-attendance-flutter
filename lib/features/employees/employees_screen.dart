import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui_helpers.dart';
import '../../data/models/employee.dart';
import '../settings/settings_provider.dart';
import 'employee_form_screen.dart';
import 'employee_provider.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<EmployeeProvider>().load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Add / Edit form-ஐத் திற. employee = null என்றால் புதியது.
  Future<void> _openForm([Employee? employee]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EmployeeFormScreen(employee: employee)),
    );
    if (saved == true && mounted) showSnack(context, 'Employee saved');
  }

  /// ஒரு employee-ஐத் தட்டினால் கீழிருந்து மேலெழும் menu
  void _showOptions(Employee e) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(e.name, style: Theme.of(context).textTheme.titleMedium),
              subtitle: Text('${e.empCode} | ${e.designation.isEmpty ? '-' : e.designation}'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(sheetContext); // sheet-ஐ மூடு
                _openForm(e);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(sheetContext);
                _confirmDelete(e);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Employee e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete employee?'),
        content: Text('${e.name} and all their attendance records will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('CANCEL')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await context.read<EmployeeProvider>().delete(e.id!);
    if (mounted) showSnack(context, 'Employee deleted');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EmployeeProvider>();
    final currency = context.watch<SettingsProvider>().settings.currency;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Employees')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (v) => provider.load(search: v), // தட்டச்சு செய்யும்போதே தேடல்
              decoration: fieldDecoration('Search by ID, name or phone', icon: Icons.search),
            ),
          ),
          Expanded(
            child: provider.employees.isEmpty
                ? Center(
                    child: Text(provider.loading ? 'Loading...' : 'No employees found',
                        style: Theme.of(context).textTheme.bodyLarge),
                  )
                : ListView.builder(
                    // builder = திரையில் தெரியும் வரிசைகளை மட்டும் உருவாக்கும் (வேகம்)
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: provider.employees.length,
                    itemBuilder: (context, i) {
                      final e = provider.employees[i];
                      return Card.filled(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          onTap: () => _showOptions(e),
                          leading: CircleAvatar(
                            backgroundColor: scheme.primaryContainer,
                            child: Text(e.name.isEmpty ? '?' : e.name[0].toUpperCase()),
                          ),
                          title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${e.empCode} • ${e.designation.isEmpty ? '-' : e.designation}\n'
                            'Phone: ${e.phone.isEmpty ? '-' : e.phone}',
                          ),
                          isThreeLine: true,
                          trailing: Text('$currency ${e.basicSalary.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
