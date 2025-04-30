import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'fridge_inventory_screen.dart';
import 'register_screen.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _auth      = AuthService();
  bool _loading    = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FridgeLink')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 10),
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passCtrl,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 10),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: _loading ? null : _onLoginPressed,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Log In'),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: const Icon(Icons.login),
              label: const Text('Sign in with Google'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              onPressed: _loading ? null : _onGoogleSignInPressed,
            ),
            const SizedBox(height: 8),
            //to register screen
            TextButton(
              onPressed: _loading
                  ? null
                  : () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: const Text('Create Account'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onLoginPressed() async {
    final email = _emailCtrl.text.trim();
    final pass  = _passCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      setState(() {
        _error   = 'Please enter an email and password';
        _loading = false;
      });
      return;
    }

    setState(() { _loading = true; _error = null; });
    
    try {
      final user = await _auth.signIn(
        _emailCtrl.text, _passCtrl.text);
      if (user != null) {
        if (!mounted) return;
        Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const FridgeInventoryScreen()));
      }
    } on FirebaseAuthException catch (e) {
      // ignore: unused_local_variable
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'No account found for that email.';
          break;
        case 'wrong-password':
          message = 'Incorrect password.';
          break;
        default:
          message = e.message ?? 'Authentication error';
      }
      if (!mounted) return;
      setState(() { _error = e.message; });
    } catch (e, st) {
      if (!mounted) return;
      debugPrint('Auth error: $e\n$st');
      setState(() {
      _error = e.toString();
      });
      // setState(() {
      // _error = 'An unexpected error occurred';});
    } finally {
      setState(() { _loading = false; });
    }
  }
  
   Future<void> _onGoogleSignInPressed() async {
    setState(() { _loading = true; _error = null; });
    try {
      final user = await _auth.signInWithGoogle();
      if (user != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const FridgeInventoryScreen()),
        );
      } else {
        setState(() => _error = 'Google sign-in cancelled');
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Sign-in failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}