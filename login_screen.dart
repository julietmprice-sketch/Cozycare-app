import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _isSignUp = false;
  AccountType _type = AccountType.parent;
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      if (_isSignUp) {
        await AuthService().signUp(email: _email.text.trim(), password: _password.text, name: _name.text.trim(), type: _type);
      } else {
        await AuthService().login(email: _email.text.trim(), password: _password.text);
      }
      // Navigation happens automatically via the authStateChanges
      // StreamBuilder in main.dart once sign-in succeeds.
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Text('CozyCare', style: AppTextStyles.display(size: 30)),
                Text('Trusted care, cozy moments.', style: AppTextStyles.body(size: 14, color: AppColors.sageDeep)),
                const SizedBox(height: 32),
                if (_isSignUp) ...[
                  TextField(controller: _name, decoration: const InputDecoration(hintText: 'Full name')),
                  const SizedBox(height: 12),
                  SegmentedButton<AccountType>(
                    segments: const [
                      ButtonSegment(value: AccountType.parent, label: Text('Parent')),
                      ButtonSegment(value: AccountType.sitter, label: Text('Sitter')),
                    ],
                    selected: {_type},
                    onSelectionChanged: (s) => setState(() => _type = s.first),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(controller: _email, decoration: const InputDecoration(hintText: 'Email'), keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 12),
                TextField(controller: _password, decoration: const InputDecoration(hintText: 'Password'), obscureText: true),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: AppTextStyles.caption(color: AppColors.errorRed)),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                        : Text(_isSignUp ? 'Create account' : 'Log in'),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _isSignUp = !_isSignUp),
                    child: Text(
                      _isSignUp ? 'Already have an account? Log in' : "New to CozyCare? Sign up",
                      style: AppTextStyles.body(size: 13, weight: FontWeight.w700, color: AppColors.sageDeep),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
