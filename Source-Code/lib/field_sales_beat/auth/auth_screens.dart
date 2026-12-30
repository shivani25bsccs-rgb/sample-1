import 'package:flutter/material.dart';

import '../field_sales_beat_app.dart';
import 'auth_models.dart';

class FieldSalesAuthGate extends StatefulWidget {
  const FieldSalesAuthGate({super.key});

  @override
  State<FieldSalesAuthGate> createState() => _FieldSalesAuthGateState();
}

class _FieldSalesAuthGateState extends State<FieldSalesAuthGate> {
  final FieldSalesAuthRepository _auth = FieldSalesAuthRepository();
  FieldSalesAuthUser? _user;

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) {
      return FieldSalesAuthScreen(
        auth: _auth,
        onAuthenticated: (authenticatedUser) {
          setState(() => _user = authenticatedUser);
        },
      );
    }

    return FieldSalesBeatShell(
      key: ValueKey(user.id),
      user: user,
      onLogout: () => setState(() => _user = null),
    );
  }
}

class FieldSalesAuthScreen extends StatefulWidget {
  const FieldSalesAuthScreen({
    super.key,
    required this.auth,
    required this.onAuthenticated,
  });

  final FieldSalesAuthRepository auth;
  final ValueChanged<FieldSalesAuthUser> onAuthenticated;

  @override
  State<FieldSalesAuthScreen> createState() => _FieldSalesAuthScreenState();
}

enum _AuthMode { login, register, forgot }

class _FieldSalesAuthScreenState extends State<FieldSalesAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  _AuthMode _mode = _AuthMode.login;
  FieldSalesRole _role = FieldSalesRole.salesExecutive;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  bool _submitting = false;
  String? _message;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _emailValidator(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required.';
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!pattern.hasMatch(email)) return 'Enter a valid email address.';
    return null;
  }

  String? _passwordValidator(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password is required.';
    if (password.length < 8) return 'Use at least 8 characters.';
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Include at least one uppercase letter.';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Include at least one number.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _message = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;
    if (_mode == _AuthMode.forgot) {
      setState(() {
        _submitting = false;
        _message =
            'If an account exists, reset instructions were sent to ${_emailController.text.trim()}.';
      });
      return;
    }

    if (_mode == _AuthMode.register) {
      final error = widget.auth.register(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        role: _role,
      );
      setState(() {
        _submitting = false;
        _message = error.isEmpty ? 'Account created. Please sign in.' : error;
      });
      if (error.isEmpty) {
        _passwordController.clear();
        _confirmController.clear();
        _mode = _AuthMode.login;
      }
      return;
    }

    final user = widget.auth.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    setState(() => _submitting = false);
    if (user == null) {
      setState(() => _message = 'Invalid email or password.');
      return;
    }
    widget.onAuthenticated(user);
  }

  void _switchMode(_AuthMode mode) {
    setState(() {
      _mode = mode;
      _message = null;
      _passwordController.clear();
      _confirmController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = _mode == _AuthMode.register;
    final isForgot = _mode == _AuthMode.forgot;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B4F6C), Color(0xFF176B87)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  children: [
                    const Icon(Icons.route, color: Colors.white, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'FieldSales Beat',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'Secure field operations',
                      style: TextStyle(color: Color(0xFFDDEEF5)),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.16),
                            blurRadius: 28,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              isRegister
                                  ? 'Create account'
                                  : isForgot
                                      ? 'Reset password'
                                      : 'Welcome back',
                              style: const TextStyle(
                                color: Color(0xFF17324D),
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isRegister
                                  ? 'Register your FieldSales role.'
                                  : isForgot
                                      ? 'Enter your email to request reset instructions.'
                                      : 'Sign in to continue to your beat.',
                              style: const TextStyle(
                                color: Color(0xFF668096),
                              ),
                            ),
                            const SizedBox(height: 22),
                            if (isRegister) ...[
                              TextFormField(
                                controller: _nameController,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Full name',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (value) =>
                                    (value?.trim().isEmpty ?? true)
                                        ? 'Full name is required.'
                                        : null,
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.mail_outline),
                              ),
                              validator: _emailValidator,
                            ),
                            if (!isForgot) ...[
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: isRegister
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: () => setState(
                                      () => _obscurePassword =
                                          !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: _passwordValidator,
                              ),
                            ],
                            if (isRegister) ...[
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _confirmController,
                                obscureText: _obscureConfirmation,
                                decoration: InputDecoration(
                                  labelText: 'Confirm password',
                                  prefixIcon:
                                      const Icon(Icons.lock_reset_outlined),
                                  suffixIcon: IconButton(
                                    tooltip: _obscureConfirmation
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: () => setState(
                                      () => _obscureConfirmation =
                                          !_obscureConfirmation,
                                    ),
                                    icon: Icon(
                                      _obscureConfirmation
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (value) =>
                                    value != _passwordController.text
                                        ? 'Passwords do not match.'
                                        : null,
                              ),
                              const SizedBox(height: 14),
                              DropdownButtonFormField<FieldSalesRole>(
                                initialValue: _role,
                                decoration: const InputDecoration(
                                  labelText: 'Role',
                                  prefixIcon: Icon(Icons.badge_outlined),
                                ),
                                items: FieldSalesRole.values
                                    .map(
                                      (role) => DropdownMenuItem(
                                        value: role,
                                        child: Text(role.label),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _role = value);
                                  }
                                },
                              ),
                            ],
                            if (_message != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF5FA),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _message!,
                                  style: const TextStyle(
                                    color: Color(0xFF17324D),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: _submitting ? null : _submit,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                              ),
                              child: _submitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      isRegister
                                          ? 'Create account'
                                          : isForgot
                                              ? 'Send reset link'
                                              : 'Sign in',
                                    ),
                            ),
                            if (!isForgot)
                              TextButton(
                                onPressed: () =>
                                    _switchMode(_AuthMode.forgot),
                                child: const Text('Forgot password?'),
                              ),
                            TextButton(
                              onPressed: () => _switchMode(
                                isRegister ? _AuthMode.login : _AuthMode.register,
                              ),
                              child: Text(
                                isRegister
                                    ? 'Already have an account? Sign in'
                                    : 'New here? Create an account',
                              ),
                            ),
                            if (isForgot)
                              TextButton(
                                onPressed: () => _switchMode(_AuthMode.login),
                                child: const Text('Back to sign in'),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Demo: alex@fieldsales.demo / Sales@123\nManager: jordan@fieldsales.demo / Manager@123',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFDDEEF5),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
