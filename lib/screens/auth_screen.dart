import 'package:flutter/material.dart';
import '../components/auralyx_button.dart';
import '../components/auralyx_input.dart';
import '../components/auralyx_logo.dart';
import '../theme/app_colors.dart';
import 'verification_screen.dart';

/// Login e Create Account (mesmo layout, card muda de conteúdo).
class AuthScreen extends StatefulWidget {
  final VoidCallback onAuthenticated;

  const AuthScreen({super.key, required this.onAuthenticated});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _register = false;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_register) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VerificationScreen(
            email: _email.text.trim().isEmpty ? 'name@domain.com' : _email.text.trim(),
            onVerified: widget.onAuthenticated,
          ),
        ),
      );
    } else {
      widget.onAuthenticated();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
          child: Column(
            children: [
              const AuralyxLogo(),
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AuralyxColors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _register ? 'Create Account' : 'Login',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 20),
                    if (_register) ...[
                      AuralyxField(label: 'Full Name', hint: 'Full name', controller: _name),
                      const SizedBox(height: 14),
                    ],
                    AuralyxField(
                      label: 'Email Address',
                      hint: 'name@domain.com',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    AuralyxField(
                      label: 'Password',
                      hint: '••••••••',
                      controller: _password,
                      obscure: true,
                    ),
                    const SizedBox(height: 24),
                    AuralyxButton(
                      label: _register ? 'Create Account →' : 'Login',
                      onPressed: _submit,
                    ),
                    if (_register) ...[
                      const SizedBox(height: 16),
                      const Center(
                        child: Text(
                          'Or continue with',
                          style: TextStyle(color: AuralyxColors.textMuted, fontSize: 9),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(child: _GoogleButton(onTap: widget.onAuthenticated)),
                    ] else
                      const SizedBox(height: 8),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _SwitchLink(
                prefix: _register ? 'Already have an account? ' : "Don't have an account? ",
                link: _register ? 'Sign in' : 'Sign up',
                onTap: () => setState(() => _register = !_register),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchLink extends StatelessWidget {
  final String prefix;
  final String link;
  final VoidCallback onTap;

  const _SwitchLink({required this.prefix, required this.link, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(prefix, style: const TextStyle(color: AuralyxColors.textSecondary, fontSize: 10.5)),
        GestureDetector(
          onTap: onTap,
          child: Text(
            link,
            style: const TextStyle(
              color: AuralyxColors.accent,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _GoogleButton extends StatelessWidget {
  final VoidCallback onTap;

  const _GoogleButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 124,
        height: 36,
        decoration: BoxDecoration(
          color: AuralyxColors.voidBlack,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AuralyxColors.border),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('G', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
            SizedBox(width: 8),
            Text('Google', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
