import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../l10n/strings.dart';
import '../services/social_auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_badge.dart';

/// Reached from Profile's "Sign in" menu item — not a startup gate. Auth is
/// anonymous by default (see `main.dart`), so this screen's job is to
/// upgrade that session to a real Google/Apple/email identity via
/// [SocialAuthService], not to unlock the app; on success it just pops
/// back to whatever pushed it.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _signUpMode = false;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _signUpMode = !_signUpMode;
      _errorMessage = null;
    });
  }

  String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return context.tr('auth_error_invalid_email');
      case 'user-not-found':
        return context.tr('auth_error_user_not_found');
      case 'wrong-password':
      case 'invalid-credential':
        return context.tr('auth_error_wrong_password');
      case 'email-already-in-use':
        return context.tr('auth_error_email_in_use');
      case 'weak-password':
        return context.tr('auth_error_weak_password');
      default:
        return context.tr('auth_error_generic');
    }
  }

  void _onSignedIn() {
    if (!mounted) return;
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_signUpMode &&
        _passwordController.text != _confirmPasswordController.text) {
      setState(() => _errorMessage = context.tr('auth_error_password_mismatch'));
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      final current = FirebaseAuth.instance.currentUser;
      final credential = EmailAuthProvider.credential(email: email, password: password);
      if (_signUpMode && current != null && current.isAnonymous) {
        // Upgrades today's anonymous session in place — My Vehicles and the
        // profile already filled in stay attached to the same account.
        await current.linkWithCredential(credential);
      } else if (_signUpMode) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
      _onSignedIn();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = _messageFor(e));
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = context.tr('auth_error_generic'));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitGoogle() async {
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      final result = await SocialAuthService.signInWithGoogle();
      if (result != null) _onSignedIn();
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = context.tr('auth_error_generic'));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitApple() async {
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      await SocialAuthService.signInWithApple();
      _onSignedIn();
    } on SignInWithAppleAuthorizationException catch (e) {
      // User dismissed the system sheet — not an error worth surfacing.
      if (e.code == AuthorizationErrorCode.canceled) return;
      if (!mounted) return;
      setState(() => _errorMessage = context.tr('auth_error_generic'));
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = context.tr('auth_error_generic'));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: AppBadge(size: 64)),
                    const SizedBox(height: 24),
                    Text(
                      _signUpMode
                          ? context.tr('auth_create_account')
                          : context.tr('auth_welcome_back'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _signUpMode
                          ? context.tr('auth_create_account_subtitle')
                          : context.tr('auth_welcome_back_subtitle'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 28),
                    if (Platform.isIOS) ...[
                      _AppleButton(onPressed: _submitting ? null : _submitApple),
                      const SizedBox(height: 12),
                    ],
                    _GoogleButton(onPressed: _submitting ? null : _submitGoogle),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: AppColors.divider)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            context.tr('auth_or_divider'),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: AppColors.divider)),
                      ],
                    ),
                    const SizedBox(height: 22),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: context.tr('auth_email_label'),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? '' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: context.tr('auth_password_label'),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? '' : null,
                    ),
                    if (_signUpMode) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: context.tr('auth_confirm_password_label'),
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? '' : null,
                      ),
                    ],
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.button,
                            ),
                          ),
                        ),
                        child: _submitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _signUpMode
                                    ? context.tr('auth_sign_up')
                                    : context.tr('auth_log_in'),
                              ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: TextButton(
                        onPressed: _submitting ? null : _toggleMode,
                        child: Text.rich(
                          TextSpan(
                            text: _signUpMode
                                ? '${context.tr('auth_have_account')} '
                                : '${context.tr('auth_no_account')} ',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                            children: [
                              TextSpan(
                                text: _signUpMode
                                    ? context.tr('auth_log_in')
                                    : context.tr('auth_sign_up'),
                                style: const TextStyle(
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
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

class _GoogleButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const _GoogleButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          side: const BorderSide(color: AppColors.divider),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _GoogleGlyph(),
            const SizedBox(width: 10),
            Text(
              context.tr('auth_continue_with_google'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

/// A lightweight stand-in for Google's "G" mark using its brand colors —
/// avoids bundling Google's actual logo asset for what's otherwise a
/// plain-text button.
class _GoogleGlyph extends StatelessWidget {
  const _GoogleGlyph();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF4285F4)),
    );
  }
}

class _AppleButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const _AppleButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.apple, size: 22),
            const SizedBox(width: 8),
            Text(
              context.tr('auth_continue_with_apple'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
