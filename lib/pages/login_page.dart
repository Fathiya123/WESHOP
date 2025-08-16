import 'package:flutter/material.dart';
import '../services/session_service.dart';
import '../repositories/user_repository.dart';
import 'auth_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final UserRepository _userRepo = UserRepository();
  final SessionService _session = SessionService();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _login() async {
    final email = _emailCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final users = _userRepo.getAll();
    final found = users
        .where(
          (u) =>
              (email.isNotEmpty && u.email == email) ||
              (phone.isNotEmpty && u.phone == phone),
        )
        .toList();
    if (found.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User not found')));
      return;
    }
    await _session.setCurrentUser(found.first.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _login, child: const Text('Login')),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const AuthPage())),
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );
  }
}
