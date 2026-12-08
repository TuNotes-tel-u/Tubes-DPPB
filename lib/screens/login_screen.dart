import 'package:flutter/material.dart';
import '../utils/notes_repository.dart';
import '../utils/notifier.dart';
import '../utils/validators.dart';
import '../widgets/auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final emailOrUsername = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (emailOrUsername.isEmpty) {
      showAppSnackBar(
        context,
        'Email atau username wajib diisi!',
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    // Hanya validasi format email jika input memang berisi alamat email.
    if (emailOrUsername.contains('@')) {
      final emailError = AppValidators.emailError(emailOrUsername);
      if (emailError != null) {
        showAppSnackBar(
          context,
          emailError,
          backgroundColor: Colors.red.shade700,
        );
        return;
      }
    }

    if (password.isEmpty) {
      showAppSnackBar(
        context,
        'Password wajib diisi!',
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    // Login bisa memakai email atau username (opsional) milik akun.
    final matchedIndex = NotesRepository.registeredUsers.indexWhere(
      (u) =>
          (u.email.toLowerCase() == emailOrUsername.toLowerCase() ||
              (u.username?.toLowerCase() == emailOrUsername.toLowerCase())) &&
          u.password == password,
    );

    if (matchedIndex == -1) {
      showAppSnackBar(
        context,
        'Email/username atau password tidak sesuai!',
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    NotesRepository.currentUser = NotesRepository.registeredUsers[matchedIndex];

    // Menggunakan pushReplacementNamed agar tombol back tidak kembali ke layar Login
    Navigator.pushReplacementNamed(context, '/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: authBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthBrandHeader(
                      subtitle: 'Welcome back to your learning space',
                    ),
                    const SizedBox(height: 46),
                    const Text(
                      'Sign in',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: authTextDark,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Enter your credentials to access your account',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15.5, color: authTextMuted),
                    ),
                    const SizedBox(height: 32),
                    const AuthInputLabel('Email or Username'),
                    const SizedBox(height: 9),
                    AuthTextField(
                      controller: _emailController,
                      hint: 'student@university.edu',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 20),
                    const AuthInputLabel('Password'),
                    const SizedBox(height: 9),
                    AuthTextField(
                      controller: _passwordController,
                      hint: 'Enter your password',
                      icon: Icons.lock_outline_rounded,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleLogin(),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AuthTextLink(
                        label: 'Forgot password?',
                        fontSize: 15,
                        onTap: () => showAppSnackBar(
                          context,
                          'Fitur reset password belum tersedia.',
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    AuthPrimaryButton(
                      label: 'Sign in',
                      onPressed: _handleLogin,
                    ),
                    const SizedBox(height: 54),
                    const Text(
                      "Don't have an account?",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15.5, color: authTextMuted),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: AuthTextLink(
                        label: 'Register now',
                        onTap: () {
                          Navigator.pushReplacementNamed(context, '/register');
                        },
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
