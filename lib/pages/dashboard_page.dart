import 'package:flutter/material.dart';
import '../services/auth_manager.dart';
import '../services/odoo_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _odoo = OdooService();
  String _output = 'Presiona "Probar Odoo"';

  Future<void> _testOdoo() async {
    try {
      final result = await _odoo.callJsonRpc('/web/dataset/call_kw', {
        'model': 'res.partner',
        'method': 'search_read',
        'args': [
          [], // domain
          ['id', 'name', 'email'],
        ],
        'kwargs': {'limit': 5},
      });
      setState(() => _output = result.toString());
    } catch (e) {
      setState(() => _output = 'Error: $e');
    }
  }

  Future<void> _logout() async {
    await AuthManager.instance.clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const Placeholder()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: _testOdoo,
            icon: const Icon(Icons.cloud),
            tooltip: 'Probar Odoo',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(child: Text(_output)),
      ),
    );
  }
}
