import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'main.dart';

// ---------- AUTH SERVICE (Firebase) ----------
class AuthService {
  static final _auth = FirebaseAuth.instance;

  // Name + email come from Firebase. Student ID and department are
  // stored on this device only (Firebase Auth has no fields for them).
  static Future<Student> _toStudent(User u) async {
    final prefs = await SharedPreferences.getInstance();
    return Student(
      name: (u.displayName == null || u.displayName!.isEmpty)
          ? 'Student'
          : u.displayName!,
      email: u.email ?? '',
      id: prefs.getString('sid_${u.uid}') ?? '-',
      university: 'East Africa University',
      campus: 'Garowe Campus',
      department: prefs.getString('dept_${u.uid}') ?? 'Computer Science',
    );
  }

  static String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'invalid-email':
        return 'Enter a valid email address';
      case 'weak-password':
        return 'Password is too weak (min 6 characters)';
      case 'user-not-found':
        return 'No account with this email';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password';
      case 'too-many-requests':
        return 'Too many attempts. Try again later';
      case 'network-request-failed':
        return 'No internet connection';
      default:
        return e.message ?? 'Something went wrong';
    }
  }

  static Future<String?> register({
    required String name,
    required String email,
    required String studentId,
    required String department,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user!.updateDisplayName(name.trim());
      await cred.user!.reload();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'sid_${cred.user!.uid}',
        studentId.trim().toUpperCase(),
      );
      await prefs.setString('dept_${cred.user!.uid}', department);

      student = await _toStudent(_auth.currentUser!);
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    }
  }

  static Future<String?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      student = await _toStudent(cred.user!);
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    }
  }

  static Future<bool> restoreSession() async {
    // On web, wait for Firebase to restore the saved session
    final user = await _auth.authStateChanges().first;
    if (user == null) return false;
    student = await _toStudent(user);
    return true;
  }

  static Future<String?> sendReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    }
  }

  static Future<void> logout() => _auth.signOut();
}

// ---------- AUTH GATE ----------
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<bool> _future = AuthService.restoreSession();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snap.data == true ? const DashboardPage() : const LoginPage();
      },
    );
  }
}

// ---------- SHARED UI ----------
OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(12),
  borderSide: BorderSide(color: c, width: w),
);

InputDecoration authDec(String label, IconData icon, {Widget? suffix}) =>
    InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      border: _border(AppColors.line),
      enabledBorder: _border(AppColors.line),
      focusedBorder: _border(AppColors.ink, 2),
    );

class AuthButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;
  const AuthButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  final String message;
  const ErrorBanner(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFB3261E), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFFB3261E)),
            ),
          ),
        ],
      ),
    );
  }
}

String? _validEmail(String? v) {
  final value = (v ?? '').trim();
  if (value.isEmpty) return 'Enter your email address';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  return ok ? null : 'Enter a valid email address';
}

// ---------- LOGIN PAGE ----------
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await AuthService.login(_email.text, _password.text);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _loading = false;
        _error = err;
      });
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Shell(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 40),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.school_outlined,
                    size: 38,
                    color: AppColors.amber,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Sign in',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Welcome back to East Africa University.',
                  style: TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 28),
                if (_error != null) ErrorBanner(_error!),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validEmail,
                  decoration: authDec('Email address', Icons.mail_outline),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _hidden,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter your password' : null,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: authDec(
                    'Password',
                    Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        _hidden ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/reset'),
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 6),
                AuthButton(
                  label: 'Sign in',
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                    child: const Text('Create account'),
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

// ---------- REGISTER PAGE ----------
const departments = [
  'Computer Science',
  'Business Administration',
  'Engineering',
  'Education',
];

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _sid = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String _department = departments.first;
  bool _hidden = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _sid.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await AuthService.register(
      name: _name.text,
      email: _email.text,
      studentId: _sid.text,
      department: _department,
      password: _password.text,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _loading = false;
        _error = err;
      });
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: Shell(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Join the student portal',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Fill in your details to register.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              if (_error != null) ErrorBanner(_error!),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                validator: _required,
                decoration: authDec('Full name', Icons.person_outline),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: _validEmail,
                decoration: authDec('Email address', Icons.mail_outline),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _sid,
                textCapitalization: TextCapitalization.characters,
                validator: _required,
                decoration: authDec(
                  'Student ID (e.g. EAU-2026-001)',
                  Icons.badge_outlined,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _department,
                decoration: authDec('Department', Icons.computer_outlined),
                items: [
                  for (final d in departments)
                    DropdownMenuItem(value: d, child: Text(d)),
                ],
                onChanged: (v) => setState(() => _department = v!),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _password,
                obscureText: _hidden,
                validator: (v) => (v == null || v.length < 6)
                    ? 'At least 6 characters'
                    : null,
                decoration: authDec(
                  'Password',
                  Icons.lock_outline,
                  suffix: IconButton(
                    icon: Icon(
                      _hidden ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _confirm,
                obscureText: _hidden,
                validator: (v) =>
                    v != _password.text ? 'Passwords do not match' : null,
                onFieldSubmitted: (_) => _submit(),
                decoration: authDec('Confirm password', Icons.lock_outline),
              ),
              const SizedBox(height: 24),
              AuthButton(
                label: 'Create account',
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('I already have an account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
