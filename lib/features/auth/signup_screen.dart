import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/providers/signup_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  /// Provider selection is INTENT ONLY
  String _selectedRoleIntent = 'user';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signup() {
    if (!_formKey.currentState!.validate()) return;

    ref.read(signupProvider.notifier).signup(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      role: _selectedRoleIntent,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SignupState>(signupProvider, (previous, next) {
      if (next.status == SignupStatus.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
        ref.read(signupProvider.notifier).reset();
      }

      if (next.status == SignupStatus.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created successfully')),
        );

        // 🔔 Provider intent will be handled AFTER signup
        // e.g. onboarding / upgrade flow
        ref.read(signupProvider.notifier).reset();
      }
    });

    final signupState = ref.watch(signupProvider);
    final isLoading = signupState.status == SignupStatus.loading;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: Stack(
        children: [
          Container(
            height: 280,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00B4DB), Color(0xFF0083B0)],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Create account",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 20),

                        const Text(
                          "Sign up as",
                          style: TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        _roleSelector(),

                        const SizedBox(height: 20),
                        _field(
                          controller: _nameController,
                          label: "Full name",
                          icon: Icons.person_outline,
                          validator: (v) =>
                          v!.isEmpty ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: 14),
                        _field(
                          controller: _emailController,
                          label: "Email",
                          icon: Icons.email_outlined,
                          validator: (v) =>
                          !v!.contains('@') ? 'Invalid email' : null,
                        ),
                        const SizedBox(height: 14),
                        _field(
                          controller: _passwordController,
                          label: "Password",
                          icon: Icons.lock_outline,
                          obscure: true,
                          validator: (v) =>
                          v!.length < 6 ? 'Min 6 characters' : null,
                        ),
                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _signup,
                            child: isLoading
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : const Text("Sign up"),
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
    );
  }

  Widget _roleSelector() {
    return Row(
      children: [
        _roleButton("User", "user"),
        _roleButton("Provider", "provider"),
      ],
    );
  }

  Widget _roleButton(String label, String value) {
    final selected = _selectedRoleIntent == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRoleIntent = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          color: selected ? Colors.blue : Colors.grey.shade200,
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    bool obscure = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }
}
