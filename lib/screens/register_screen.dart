import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  final _authService  = AuthService();

  bool   _loading = false;
  bool   _registered = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: SizedBox(
          width: double.infinity,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'FridgeLink',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_registered)
              const Text(
                'Successfully registered! Please log in.',
                style: TextStyle(color: Colors.green),
              ),
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              enabled: !_registered,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passCtrl,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              enabled: !_registered,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _confirmCtrl,
              decoration: const InputDecoration(labelText: 'Confirm Password'),
              obscureText: true,
              enabled: !_registered,
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: (_loading || _registered) ? null : _onRegisterPressed,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Register'),
            ),
            TextButton(
              onPressed: _loading
                  ? null
                  : () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                      ),
              child: const Text('Already have an account? Log in'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onRegisterPressed() async {
    final email     = _emailCtrl.text.trim();
    final password  = _passCtrl.text.trim();
    final confirmPw = _confirmCtrl.text.trim();

    if (password != confirmPw) {
      setState(() => _error = 'Passwords do not match');
      return;
    }

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _error   = 'Please enter both email and password';
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error   = null;
    });

    try {
      final user = await _authService.signUp(email, password);
      if (user != null) {
        if (!mounted) return;
        setState(() {
          _registered = true;
        });
      }
    } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        // ignore: unused_local_variable
        String message;
        switch (e.code) {
          case 'email-already-in-use':
            message = 'That email is already registered.';
            break;
          case 'weak-password':
            message = 'Please choose a stronger password.';
            break;
          default:
            message = e.message ?? 'Registration error';
        }
      setState(() => _error = e.message);
    } catch (e, st) {
      if (!mounted) return;
      debugPrint('Registration error: $e\n$st');
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }
}