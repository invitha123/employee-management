import 'package:employee_app/main.dart';
import 'package:employee_app/models/employee.dart';
import 'package:employee_app/services/employee_service.dart';
import 'package:employee_app/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeRepo implements EmployeeRepository {
  FakeRepo(this.items);
  List<Employee> items;
  int failLoads = 0;
  int deletes = 0;
  EmployeeInput? lastCreated;

  @override
  Future<List<Employee>> fetchEmployees() async {
    if (failLoads > 0) {
      failLoads--;
      throw ApiException('boom');
    }
    return List.of(items);
  }

  @override
  Future<Employee> create(EmployeeInput input) async {
    lastCreated = input;
    final e = emp(100, input.name, highlight: false);
    items = [...items, e];
    return e;
  }

  @override
  Future<Employee> update(int id, EmployeeInput input) async => items.first;

  @override
  Future<void> delete(int id) async {
    deletes++;
    items = items.where((e) => e.id != id).toList();
  }
}

Employee emp(int id, String name,
        {required bool highlight, bool active = true, String dept = 'Eng'}) =>
    Employee(
      id: id,
      name: name,
      email: '${name.toLowerCase()}@example.com',
      department: dept,
      designation: 'Dev',
      joiningDate: '2015-01-01',
      isActive: active,
      yearsOfService: 8,
      tenure: '8 yrs',
      highlight: highlight,
    );

Color? cardColor(WidgetTester t, int id) =>
    t.widget<Card>(find.byKey(Key('employee-$id'))).color;

Future<void> pumpApp(WidgetTester t, FakeRepo repo) async {
  t.view.physicalSize = const Size(900, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(EmployeeApp(repository: repo));
  await t.pumpAndSettle();
}

void main() {
  test('Employee.fromJson parses API payload', () {
    final e = Employee.fromJson({
      'id': 1,
      'name': 'Asha',
      'email': 'a@x.com',
      'department': 'Eng',
      'designation': 'Dev',
      'joining_date': '2018-03-12',
      'is_active': true,
      'years_of_service': 8,
      'tenure': '8 yrs 9 mo',
      'highlight': true,
    });
    expect(e.name, 'Asha');
    expect(e.highlight, isTrue);
    expect(e.tenure, '8 yrs 9 mo');
  });

  test('utils', () {
    expect(prettyDate('2018-03-12'), '12 Mar 2018');
    expect(isoDate(DateTime(2024, 1, 5)), '2024-01-05');
    expect(initials('asha rao'), 'AR');
  });

  testWidgets('highlighted employees are green, others are not',
      (tester) async {
    await pumpApp(
        tester,
        FakeRepo([
          emp(1, 'Green', highlight: true),
          emp(2, 'Plain', highlight: false),
          emp(3, 'Inactive', highlight: false, active: false),
        ]));

    expect(cardColor(tester, 1), isNotNull); // green background
    expect(cardColor(tester, 2), isNull);
    expect(cardColor(tester, 3), isNull);
    expect(find.text('5+ years'), findsWidgets); // badge (+ filter chip)
  });

  testWidgets('stats show total / active / long-serving', (tester) async {
    await pumpApp(
        tester,
        FakeRepo([
          emp(1, 'A', highlight: true),
          emp(2, 'B', highlight: false),
          emp(3, 'C', highlight: false, active: false),
        ]));
    expect(find.text('3'), findsOneWidget); // total
    expect(find.text('2'), findsOneWidget); // active
    expect(find.text('1'), findsOneWidget); // long serving
  });

  testWidgets('search and filter chips narrow the list', (tester) async {
    await pumpApp(
        tester,
        FakeRepo([
          emp(1, 'Asha', highlight: true, dept: 'Finance'),
          emp(2, 'Bob', highlight: false),
          emp(3, 'Cara', highlight: false, active: false),
        ]));

    await tester.enterText(find.byType(TextField), 'finance');
    await tester.pump();
    expect(find.byKey(const Key('employee-1')), findsOneWidget);
    expect(find.byKey(const Key('employee-2')), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Inactive'));
    await tester.pump();
    expect(find.byKey(const Key('employee-3')), findsOneWidget);
    expect(find.byKey(const Key('employee-1')), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, '5+ years'));
    await tester.pump();
    expect(find.byKey(const Key('employee-1')), findsOneWidget);
    expect(find.byKey(const Key('employee-3')), findsNothing);
  });

  testWidgets('shows error with retry, then data', (tester) async {
    final repo = FakeRepo([emp(1, 'Recovered', highlight: false)])
      ..failLoads = 1;
    await pumpApp(tester, repo);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Recovered'), findsOneWidget);
  });

  testWidgets('shows empty state', (tester) async {
    await pumpApp(tester, FakeRepo([]));
    expect(find.text('No employees found.'), findsOneWidget);
  });

  testWidgets('delete asks for confirmation then removes', (tester) async {
    final repo = FakeRepo([emp(1, 'Gone', highlight: false)]);
    await pumpApp(tester, repo);

    await tester.tap(find.byTooltip('Actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete employee?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(repo.deletes, 1);
    expect(find.byKey(const Key('employee-1')), findsNothing);
  });

  testWidgets('add form validates, then creates', (tester) async {
    final repo = FakeRepo([]);
    await pumpApp(tester, repo);

    await tester.tap(find.text('Add employee'));
    await tester.pumpAndSettle();

    // Submit empty form -> validation errors, nothing created.
    await tester.tap(find.widgetWithText(FilledButton, 'Add employee'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsWidgets);
    expect(repo.lastCreated, isNull);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'New Person');
    await tester.enterText(fields.at(1), 'new@example.com');
    await tester.enterText(fields.at(2), 'Eng');
    await tester.enterText(fields.at(3), 'Dev');
    await tester.tap(find.text('Select date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Add employee'));
    await tester.pumpAndSettle();

    expect(repo.lastCreated?.name, 'New Person');
    expect(repo.lastCreated?.isActive, isTrue);
    expect(find.text('Employee added'), findsOneWidget);
  });
}
