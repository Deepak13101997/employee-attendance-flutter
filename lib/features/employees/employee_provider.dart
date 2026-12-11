import 'package:flutter/foundation.dart';

import '../../data/models/employee.dart';
import '../../data/repositories/employee_repository.dart';

/// Employees screen-க்கான state.
class EmployeeProvider extends ChangeNotifier {
  final EmployeeRepository _repo;
  EmployeeProvider([EmployeeRepository? repo]) : _repo = repo ?? EmployeeRepository();

  List<Employee> employees = [];
  String search = '';
  bool loading = false;

  Future<void> load({String? search}) async {
    if (search != null) this.search = search;
    loading = true;
    notifyListeners();
    try {
      employees = await _repo.fetchAll(search: this.search);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<String> nextCode() => _repo.nextCode();

  Future<void> save(Employee e) async {
    await _repo.save(e); // AppException வந்தால் screen-ல் பிடிக்கப்படும்
    await load();
  }

  Future<void> delete(int id) async {
    await _repo.delete(id);
    await load();
  }
}
