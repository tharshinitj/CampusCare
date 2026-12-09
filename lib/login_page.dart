
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Dashboard builders are supplied by main.dart.
// This avoids moving or duplicating your existing dashboards.

typedef StudentDashboardBuilder =
    Widget Function(String role, VoidCallback onLogout);
typedef AdminDashboardBuilder = Widget Function(VoidCallback onLogout);

class LoginPage extends StatefulWidget {
  final StudentDashboardBuilder studentDashboardBuilder;
  final AdminDashboardBuilder adminDashboardBuilder;

  const LoginPage({
    super.key,
    required this.studentDashboardBuilder,
    required this.adminDashboardBuilder,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String selectedRole = 'Student';

  bool hidePassword = true;
  bool isCreatingAccount = false;
  bool isSubmitting = false;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  static const Color blue = Color(0xFF315BDE);
  static const Color purple = Color(0xFF7856E8);
  static const Color darkBlue = Color(0xFF172554);

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ---------------- LOGIN ----------------

  Future<void> handleLogin() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      final navigator = Navigator.of(context);

      void logout() async {
        await FirebaseAuth.instance.signOut();

        navigator.pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => LoginPage(
              studentDashboardBuilder:
                  widget.studentDashboardBuilder,
              adminDashboardBuilder:
                  widget.adminDashboardBuilder,
            ),
          ),
          (route) => false,
        );
      }

      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (_) {
            if (selectedRole == 'Admin') {
              return widget.adminDashboardBuilder(logout);
            }

            return widget.studentDashboardBuilder(selectedRole, logout);
          },
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) showAuthError(error);
    } catch (error) {
      if (mounted) {
        showMessage('Unable to log in: $error');
      }
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  // ---------------- CREATE ACCOUNT ----------------

  Future<void> handleCreateAccount() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      await credential.user?.updateDisplayName(
        nameController.text.trim(),
      );

      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      setState(() {
        isCreatingAccount = false;
        passwordController.clear();
      });

      showMessage('Account created successfully! Please log in.');
    } on FirebaseAuthException catch (error) {
      if (mounted) showAuthError(error);
    } catch (error) {
      if (mounted) {
        showMessage('Unable to create account: $error');
      }
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  // ---------------- FORGOT PASSWORD ----------------

  Future<void> forgotPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty ||
        !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      showMessage('Please enter a valid email address first.');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      showMessage('Password reset email sent. Check your inbox.');
    } on FirebaseAuthException catch (error) {
      if (mounted) showAuthError(error);
    }
  }

  // ---------------- ERROR HANDLING ----------------

  void showAuthError(FirebaseAuthException error) {
    final message = switch (error.code) {
      'email-already-in-use' =>
        'An account already exists for this email.',
      'invalid-email' =>
        'Enter a valid email address.',
      'weak-password' =>
        'Choose a stronger password (at least 6 characters).',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'Email or password is incorrect.',
      'network-request-failed' =>
        'Please check your internet connection.',
      _ => error.message ?? 'Unable to continue. Please try again.',
    };

    showMessage(message);
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---------------- INPUT DECORATION ----------------

  InputDecoration inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,

      prefixIcon: Icon(
        icon,
        color: const Color(0xFF526DA8),
      ),

      filled: true,
      fillColor: const Color(0xFFF5F7FF),

      contentPadding: const EdgeInsets.symmetric(
        vertical: 18,
        horizontal: 15,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE3E9F7),
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: blue,
          width: 1.5,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
    );
  }

  // ---------------- ROLE SELECTION ----------------

  Widget roleButton(String role, IconData icon) {
    final isSelected = selectedRole == role;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => selectedRole = role);
        },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),

          padding: const EdgeInsets.symmetric(vertical: 15),

          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [blue, purple],
                  )
                : null,

            color: isSelected
                ? null
                : const Color(0xFFF5F7FC),

            borderRadius: BorderRadius.circular(14),

            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : const Color(0xFFE1E6F0),
            ),
          ),

          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? Colors.white
                    : Colors.blueGrey,
              ),

              const SizedBox(width: 8),

              Text(
                role,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : darkBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- GRADIENT BUTTON ----------------

  Widget gradientButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,

      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [blue, purple],
          ),

          borderRadius: BorderRadius.circular(15),

          boxShadow: [
            BoxShadow(
              color: blue.withValues(alpha: 0.30),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),

        child: ElevatedButton(
          onPressed: isSubmitting
              ? null
              : isCreatingAccount
                  ? handleCreateAccount
                  : handleLogin,

          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),

          child: isSubmitting
              ? const SizedBox(
                  height: 23,
                  width: 23,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  isCreatingAccount ? 'Create Account  →' : 'Login  →',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  // ---------------- BACKGROUND CIRCLE ----------------

  Widget circleDecoration(double size) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.08),
      ),
    );
  }

  // ---------------- MAIN UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF172B8A),
              blue,
              purple,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -70,
                right: -60,
                child: circleDecoration(210),
              ),

              Positioned(
                bottom: -80,
                left: -65,
                child: circleDecoration(230),
              ),

              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),

                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 430,
                    ),

                    child: Container(
                      padding: const EdgeInsets.all(27),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.20),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),

                      child: Form(
                        key: formKey,

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.stretch,

                          children: [
                            // LOGO

                            Center(
                              child: Column(
                                children: [
                                  Container(
                                    height: 76,
                                    width: 76,

                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [blue, purple],
                                      ),
                                      borderRadius:
                                          BorderRadius.circular(23),
                                    ),

                                    child: const Icon(
                                      Icons.school_rounded,
                                      color: Colors.white,
                                      size: 43,
                                    ),
                                  ),

                                  const SizedBox(height: 13),

                                  const Text(
                                    'CampusCare',
                                    style: TextStyle(
                                      fontSize: 29,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2445A5),
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  const Text(
                                    'Your Campus. Your Voice. Our Responsibility.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.blueGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 32),

                            // WELCOME

                            Text(
                              isCreatingAccount
                                  ? 'Create Account ✨'
                                  : 'Welcome Back! 👋',

                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                color: darkBlue,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              isCreatingAccount
                                  ? 'Register to access your campus account.'
                                  : 'Sign in to continue to your account.',

                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.blueGrey,
                              ),
                            ),

                            const SizedBox(height: 25),

                            // ROLE

                            const Text(
                              'Select Your Role',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 12),

                            Row(
                              children: [
                                roleButton(
                                  'Student',
                                  Icons.person_rounded,
                                ),

                                const SizedBox(width: 12),

                                roleButton(
                                  'Admin',
                                  Icons.admin_panel_settings_rounded,
                                ),
                              ],
                            ),

                            const SizedBox(height: 23),

                            // NAME - REGISTRATION ONLY

                            if (isCreatingAccount) ...[
                              const Text(
                                'Full Name',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 9),

                              TextFormField(
                                controller: nameController,
                                textCapitalization:
                                    TextCapitalization.words,

                                decoration: inputDecoration(
                                  'Enter your full name',
                                  Icons.person_outline,
                                ),

                                validator: (value) {
                                  if (isCreatingAccount &&
                                      (value == null ||
                                          value.trim().isEmpty)) {
                                    return 'Please enter your name';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 20),
                            ],

                            // EMAIL

                            const Text(
                              'Email Address',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 9),

                            TextFormField(
                              controller: emailController,

                              keyboardType:
                                  TextInputType.emailAddress,

                              decoration: inputDecoration(
                                'Enter your email',
                                Icons.email_outlined,
                              ),

                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty) {
                                  return 'Please enter your email';
                                }

                                if (!RegExp(
                                  r'^[^@]+@[^@]+\.[^@]+$',
                                ).hasMatch(value.trim())) {
                                  return 'Enter a valid email';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 20),

                            // PASSWORD

                            const Text(
                              'Password',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 9),

                            TextFormField(
                              controller: passwordController,

                              obscureText: hidePassword,

                              decoration: inputDecoration(
                                'Enter your password',
                                Icons.lock_outline_rounded,
                              ).copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    hidePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),

                                  onPressed: () {
                                    setState(() {
                                      hidePassword = !hidePassword;
                                    });
                                  },
                                ),
                              ),

                              validator: (value) {
                                if (value == null ||
                                    value.isEmpty) {
                                  return 'Please enter your password';
                                }

                                if (value.length < 6) {
                                  return 'Minimum 6 characters required';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 8),

                            // FORGOT PASSWORD

                            if (!isCreatingAccount)
                              Align(
                                alignment: Alignment.centerRight,

                                child: TextButton(
                                  onPressed: forgotPassword,

                                  child: const Text(
                                    'Forgot Password?',
                                    style: TextStyle(
                                      color: blue,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),

                            const SizedBox(height: 12),

                            // LOGIN / REGISTER

                            gradientButton(),

                            const SizedBox(height: 20),

                            // SWITCH LOGIN / REGISTER

                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,

                              children: [
                                Flexible(
                                  child: Text(
                                    isCreatingAccount
                                        ? 'Already have an account? '
                                        : 'New to CampusCare? ',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.blueGrey,
                                    ),
                                  ),
                                ),

                                TextButton(
                                  onPressed: isSubmitting
                                      ? null
                                      : () {
                                          setState(() {
                                            isCreatingAccount =
                                                !isCreatingAccount;

                                            nameController.clear();
                                            passwordController.clear();
                                            hidePassword = true;
                                          });

                                          formKey.currentState?.reset();
                                        },

                                  child: Text(
                                    isCreatingAccount
                                        ? 'Login'
                                        : 'Create Account',

                                    style: const TextStyle(
                                      color: blue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),

                            const Divider(),

                            const SizedBox(height: 12),

                            const Text(
                              'Secure Campus Complaint Management System',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.blueGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
