class Employee {
  final int id;
  final String name;
  final String email;
  final String department;
  final String designation;
  final String joiningDate; // yyyy-MM-dd
  final bool isActive;
  final int yearsOfService;
  final String tenure;

  /// Computed by the backend: active AND more than 5 years of service.
  final bool highlight;

  const Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.designation,
    required this.joiningDate,
    required this.isActive,
    required this.yearsOfService,
    required this.tenure,
    required this.highlight,
  });

  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
        department: json['department'] as String,
        designation: json['designation'] as String,
        joiningDate: json['joining_date'] as String,
        isActive: json['is_active'] as bool,
        yearsOfService: json['years_of_service'] as int,
        tenure: json['tenure'] as String,
        highlight: json['highlight'] as bool,
      );
}

/// Data sent to the API when creating or updating an employee.
class EmployeeInput {
  final String name;
  final String email;
  final String department;
  final String designation;
  final String joiningDate; // yyyy-MM-dd
  final bool isActive;

  const EmployeeInput({
    required this.name,
    required this.email,
    required this.department,
    required this.designation,
    required this.joiningDate,
    required this.isActive,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'department': department,
        'designation': designation,
        'joining_date': joiningDate,
        'is_active': isActive,
      };
}
