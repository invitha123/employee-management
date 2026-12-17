import 'package:flutter/material.dart';

import 'screens/employee_list_screen.dart';
import 'services/employee_service.dart';

void main() => runApp(const EmployeeApp());

class EmployeeApp extends StatelessWidget {
  const EmployeeApp({super.key, this.repository});

  /// Injectable for tests; defaults to the real HTTP service.
  final EmployeeRepository? repository;

  ThemeData _theme(Brightness b) => ThemeData(
        colorScheme:
            ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: b),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: false),
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Employee Management',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system, // follows the OS light/dark setting
      home: EmployeeListScreen(repository: repository ?? EmployeeService()),
    );
  }
}
