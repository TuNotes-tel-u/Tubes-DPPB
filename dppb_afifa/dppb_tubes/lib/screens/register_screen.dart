import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../utils/notes_repository.dart';
import '../utils/notifier.dart';
import '../utils/validators.dart';
import '../widgets/auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  bool _agreedToTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _showTerms() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Terms & Conditions',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Dengan mendaftar di TuNotes, kamu setuju untuk menggunakan layanan '
          'ini hanya untuk keperluan pembelajaran, mengunggah catatan milikmu '
          'sendiri, serta tidak menyebarkan konten yang melanggar hak cipta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  void _handleRegister() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final username = _usernameController.text.trim();

    final validationError = AppValidators.nameError(name) ??
        AppValidators.emailError(email) ??
        AppValidators.passwordError(password);
    if (validationError != null) {
      showAppSnackBar(
        context,
        validationError,
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    final isEmailTaken = NotesRepository.registeredUsers.any(
      (u) => u.email.toLowerCase() == email.toLowerCase(),
    );
    if (isEmailTaken) {
      showAppSnackBar(
        context,
        'Email sudah terdaftar! Silakan login atau gunakan email lain.',
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    if (username.isNotEmpty &&
        NotesRepository.registeredUsers.any(
          (u) => u.username?.toLowerCase() == username.toLowerCase(),
        )) {
      showAppSnackBar(
        context,
        'Username sudah dipakai! Silakan pilih username lain.',
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    if (!_agreedToTerms) {
      showAppSnackBar(
        context,
        'Centang persetujuan terms & conditions terlebih dahulu.',
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    final newUser = UserModel(
      id: NotesRepository.registeredUsers.length + 1,
      name: name,
      email: email,
      password: password,
      username: username.isEmpty ? null : username,
    );
    NotesRepository.registeredUsers.add(newUser);

    showAppSnackBar(
      context,
      'Registrasi berhasil! Silakan login dengan akun Anda.',
      backgroundColor: Colors.green.shade700,
    );
    Navigator.pushReplacementNamed(context, '/login');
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
                      subtitle: 'Create your student account',
                    ),
                    const SizedBox(height: 40),
                    const AuthInputLabel('Full Name'),
                    const SizedBox(height: 9),
                    AuthTextField(
                      controller: _nameController,
                      hint: 'Enter your full name',
                      icon: Icons.person_outline_rounded,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 20),
                    const AuthInputLabel('Email'),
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
                      hint: 'Create a strong password',
                      icon: Icons.lock_outline_rounded,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 20),
                    const AuthInputLabel('Username(Optional)'),
                    const SizedBox(height: 9),
                    AuthTextField(
                      controller: _usernameController,
                      hint: 'Choose a username',
                      icon: Icons.alternate_email_rounded,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _agreedToTerms,
                            onChanged: (value) {
                              setState(() => _agreedToTerms = value ?? false);
                            },
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                            side: const BorderSide(
                              color: Color(0xFF9CA3AF),
                              width: 1.4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(3),
                            ),
                            activeColor: authBlue,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              text: 'I agree to the\n',
                              style: const TextStyle(
                                fontSize: 15.5,
                                color: authTextMuted,
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(
                                  text: 'terms & conditions',
                                  style: const TextStyle(
                                    color: authBlue,
                                    decoration: TextDecoration.underline,
                                    decorationColor: authBlue,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = _showTerms,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    AuthPrimaryButton(
                      label: 'Register Now',
                      icon: Icons.person_add_alt_1_rounded,
                      onPressed: _handleRegister,
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Already have an account?',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15.5, color: authTextMuted),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: AuthTextLink(
                        label: 'Login here',
                        underline: true,
                        onTap: () {
                          Navigator.pushReplacementNamed(context, '/login');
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
