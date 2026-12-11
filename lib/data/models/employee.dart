/// employees table-ன் ஒரு வரிசை = ஒரு Employee object.
class Employee {
  final int? id; // புதிய employee-க்கு null (DB தானாக id தரும்)
  final String empCode;
  final String name;
  final String phone;
  final String designation;
  final double basicSalary;
  final String joinDate; // 'YYYY-MM-DD'

  const Employee({
    this.id,
    required this.empCode,
    required this.name,
    this.phone = '',
    this.designation = '',
    this.basicSalary = 0,
    this.joinDate = '',
  });

  /// DB வரிசை (Map) -> Employee. Python-ல் sqlite3.Row போல.
  factory Employee.fromMap(Map<String, Object?> m) => Employee(
        id: m['id'] as int?,
        empCode: m['emp_code'] as String,
        name: m['name'] as String,
        phone: (m['phone'] as String?) ?? '',
        designation: (m['designation'] as String?) ?? '',
        basicSalary: ((m['basic_salary'] as num?) ?? 0).toDouble(),
        joinDate: (m['join_date'] as String?) ?? '',
      );

  /// Employee -> DB-க்கு எழுத Map. (id சேர்க்கவில்லை; update-ல் where மூலம் தருவோம்)
  Map<String, Object?> toMap() => {
        'emp_code': empCode,
        'name': name,
        'phone': phone,
        'designation': designation,
        'basic_salary': basicSalary,
        'join_date': joinDate,
      };
}
