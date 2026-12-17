import 'package:flutter/material.dart';

import '../models/employee.dart';
import '../services/employee_service.dart';
import '../widgets/employee_card.dart';
import '../widgets/stats_row.dart';
import 'employee_form_screen.dart';

enum EmployeeFilter {
  all('All'),
  active('Active'),
  inactive('Inactive'),
  longServing('5+ years');

  const EmployeeFilter(this.label);
  final String label;

  bool matches(Employee e) => switch (this) {
        EmployeeFilter.all => true,
        EmployeeFilter.active => e.isActive,
        EmployeeFilter.inactive => !e.isActive,
        EmployeeFilter.longServing => e.highlight,
      };
}

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key, required this.repository});
  final EmployeeRepository repository;

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  List<Employee> _employees = [];
  bool _loading = true;
  String? _error;
  String _query = '';
  EmployeeFilter _filter = EmployeeFilter.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.repository.fetchEmployees();
      if (!mounted) return;
      setState(() {
        _employees = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openForm([Employee? employee]) async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => EmployeeFormScreen(
          repository: widget.repository, employee: employee),
    ));
    if (saved == true && mounted) {
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(employee == null ? 'Employee added' : 'Changes saved')));
    }
  }

  Future<void> _confirmDelete(Employee e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete employee?'),
        content: Text('${e.name} will be permanently removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await widget.repository.delete(e.id);
      if (!mounted) return;
      setState(() => _employees = _employees.where((x) => x.id != e.id).toList());
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${e.name} deleted')));
    } on ApiException catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err.message)));
    }
  }

  List<Employee> get _visible {
    final q = _query.trim().toLowerCase();
    return _employees.where((e) {
      if (!_filter.matches(e)) return false;
      if (q.isEmpty) return true;
      return [e.name, e.email, e.department, e.designation]
          .any((s) => s.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employees',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add employee'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return _ErrorView(message: _error!, onRetry: _load);

    final visible = _visible;
    return RefreshIndicator(
      onRefresh: _load,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              StatsRow(
                total: _employees.length,
                active: _employees.where((e) => e.isActive).length,
                longServing: _employees.where((e) => e.highlight).length,
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search name, email, department…',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final f in EmployeeFilter.values)
                    ChoiceChip(
                      label: Text(f.label),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_employees.isEmpty)
                const _Empty(text: 'No employees found.')
              else if (visible.isEmpty)
                const _Empty(text: 'No employees match your search.')
              else
                for (final e in visible)
                  EmployeeCard(
                    employee: e,
                    onTap: () => _openForm(e),
                    onAction: (a) => switch (a) {
                      EmployeeAction.edit => _openForm(e),
                      EmployeeAction.delete => _confirmDelete(e),
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(children: [
          Icon(Icons.search_off,
              size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 8),
          Text(text),
        ]),
      );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 12),
              Text('Could not load employees.\n$message',
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ),
        ),
      );
}
