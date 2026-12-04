import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../l10n/strings.dart';
import '../services/social_auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_ui.dart';
import 'login_screen.dart';

/// Dark-themed email/password sign-up screen matching the CarCare design
/// system. Distinct from [AuthScreen] (an older combined log-in/sign-up
/// screen) — this and [LoginScreen] are the pair reached from Profile's
/// "Sign in" menu item.
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _submitting = false;
  String? _loadingProvider;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onSignedIn(String message) async {
    if (!mounted) return;
    await showAuthSuccessSnackBar(context, message);
    if (!mounted) return;
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmPasswordController.text) {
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
      if (current != null && current.isAnonymous) {
        // Upgrades today's anonymous session in place — My Vehicles and the
        // profile already filled in stay attached to the same account.
        await current.linkWithCredential(credential);
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
      if (!mounted) return;
      await _onSignedIn(context.tr('auth_signup_success'));
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = authErrorMessageFor(context, e));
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
      _loadingProvider = 'google';
      _errorMessage = null;
    });
    try {
      final result = await SocialAuthService.signInWithGoogle();
      if (!mounted) return;
      if (result != null) await _onSignedIn(context.tr('auth_login_success'));
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = context.tr('auth_error_generic'));
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
          _loadingProvider = null;
        });
      }
    }
  }

  Future<void> _submitApple() async {
    setState(() {
      _submitting = true;
      _loadingProvider = 'apple';
      _errorMessage = null;
    });
    try {
      await SocialAuthService.signInWithApple();
      if (!mounted) return;
      await _onSignedIn(context.tr('auth_login_success'));
    } on SignInWithAppleAuthorizationException catch (e) {
      // User dismissed the system sheet — not an error worth surfacing.
      if (e.code == AuthorizationErrorCode.canceled) return;
      if (!mounted) return;
      setState(() => _errorMessage = context.tr('auth_error_generic'));
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = context.tr('auth_error_generic'));
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
          _loadingProvider = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemOverlay.forDarkScreens,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthBackButton(onTap: () => Navigator.of(context).maybePop()),
                      const SizedBox(height: 20),
                      Text(
                        context.tr('auth_create_account'),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr('auth_create_account_page_subtitle'),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 28),
                      AuthFieldLabel(context.tr('auth_email_label')),
                      const SizedBox(height: 8),
                      AuthTextField(
                        controller: _emailController,
                        hintText: context.tr('auth_email_hint'),
                        icon: HugeIcons.strokeRoundedMail01,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => (v == null || v.trim().isEmpty) ? '' : null,
                      ),
                      const SizedBox(height: 18),
                      AuthFieldLabel(context.tr('auth_password_label')),
                      const SizedBox(height: 8),
                      AuthTextField(
                        controller: _passwordController,
                        hintText: context.tr('auth_password_hint'),
                        icon: HugeIcons.strokeRoundedSquareLock02,
                        obscureText: _obscurePassword,
                        onToggleObscure: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                        validator: (v) => (v == null || v.isEmpty) ? '' : null,
                      ),
                      const SizedBox(height: 18),
                      AuthFieldLabel(context.tr('auth_confirm_password_label')),
                      const SizedBox(height: 8),
                      AuthTextField(
                        controller: _confirmPasswordController,
                        hintText: context.tr('auth_confirm_password_hint'),
                        icon: HugeIcons.strokeRoundedSquareLock02,
                        obscureText: _obscureConfirmPassword,
                        onToggleObscure: () => setState(
                          () => _obscureConfirmPassword = !_obscureConfirmPassword,
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? '' : null,
                      ),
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
                      const SizedBox(height: 26),
                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _submitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(27),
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
                                  context.tr('auth_create_account'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      AuthOrDivider(label: context.tr('auth_or_simple')),
                      const SizedBox(height: 22),
                      GoogleSignInButton(
                        onPressed: _submitting ? null : _submitGoogle,
                        loading: _loadingProvider == 'google',
                      ),
                      if (Platform.isIOS) ...[
                        const SizedBox(height: 12),
                        AppleSignInButton(
                          onPressed: _submitting ? null : _submitApple,
                          loading: _loadingProvider == 'apple',
                        ),
                      ],
                      const SizedBox(height: 22),
                      Center(
                        child: TextButton(
                          onPressed: _submitting
                              ? null
                              : () => Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) => const LoginScreen(),
                                    ),
                                  ),
                          child: Text.rich(
                            TextSpan(
                              text: '${context.tr('auth_have_account')} ',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13.5,
                              ),
                              children: [
                                TextSpan(
                                  text: context.tr('auth_log_in'),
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
      ),
    );
  }
}
