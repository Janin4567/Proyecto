import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';
import 'services/auth_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  // rehidrata sesión persistente
  await AuthManager.instance.hydrate();

  const storage = FlutterSecureStorage();
  final uid = await storage.read(key: 'odoo_uid');
  runApp(MyApp(isLoggedIn: uid != null));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Plataforma Odoo',
      home: isLoggedIn ? const DashboardPage() : const LoginPage(),
    );
  }
}
