import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../main.dart';
import '../snack_logo.dart';
import '../utils/translations.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // OAuth client ID for the snack-trend-box Firebase project.
  static const _androidGoogleServerClientId =
      '306867823823-m24pdgao4p582klanecdkku7qra6cl84.apps.googleusercontent.com';

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  late final StreamSubscription<User?> _authSubscription;
  static Future<void>? _googleInitialization;
  bool _isLoading = false;
  bool _openingHome = false;

  bool get _supportsGoogle =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null ||
          !mounted ||
          _openingHome ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      _openingHome = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    });
  }

  @override
  void dispose() {
    unawaited(_authSubscription.cancel());
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final lang = MyApp.of(context)?.language ?? 'th';
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(T.get('fill_fields_err', lang))));
      return;
    }
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String msg = T.get('generic_err', lang);
        if (e.code == 'user-not-found') msg = T.get('user_not_found_err', lang);
        if (e.code == 'wrong-password') msg = T.get('wrong_password_err', lang);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted && !_openingHome) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    if (_isLoading || _openingHome) return;
    final lang = MyApp.of(context)?.language ?? 'th';
    setState(() => _isLoading = true);
    try {
      final auth = FirebaseAuth.instance;
      if (kIsWeb) {
        final provider = GoogleAuthProvider()
          ..setCustomParameters({'prompt': 'select_account'});
        await auth.signInWithPopup(provider);
      } else {
        final google = GoogleSignIn.instance;
        await (_googleInitialization ??= google.initialize(
          serverClientId: _androidGoogleServerClientId,
        ));
        final account = await google.authenticate();
        final idToken = account.authentication.idToken;
        if (idToken == null) {
          _showGoogleMessage('google_auth_config', lang);
          return;
        }
        await auth.signInWithCredential(
          GoogleAuthProvider.credential(idToken: idToken),
        );
      }
    } on GoogleSignInException catch (error) {
      if (error.code != GoogleSignInExceptionCode.canceled) {
        final key =
            error.code == GoogleSignInExceptionCode.clientConfigurationError ||
                error.code ==
                    GoogleSignInExceptionCode.providerConfigurationError
            ? 'google_auth_config'
            : 'google_auth_error';
        _showGoogleMessage(key, lang);
      }
    } on FirebaseAuthException catch (error) {
      final key = switch (error.code) {
        'popup-closed-by-user' || 'cancelled-popup-request' => null,
        'account-exists-with-different-credential' => 'google_auth_existing',
        'popup-blocked' => 'google_auth_popup_blocked',
        'operation-not-allowed' ||
        'unauthorized-domain' => 'google_auth_config',
        _ => 'google_auth_error',
      };
      if (key != null) _showGoogleMessage(key, lang);
    } catch (_) {
      _showGoogleMessage('google_auth_error', lang);
    } finally {
      if (mounted && !_openingHome) setState(() => _isLoading = false);
    }
  }

  void _showGoogleMessage(String key, String lang) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(T.get(key, lang))));
  }

  void _navigateToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = MyApp.of(context)?.language ?? 'th';
    final isDark = MyApp.of(context)?.isDarkMode ?? false;

    final textColor = isDark ? Colors.white : Colors.black87;
    final hintColor = isDark ? Colors.grey : Colors.black54;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF9F9F7),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SnackLogo(size: 100),
                  const SizedBox(height: 24),
                  Text(
                    'SnackTrend Box',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    T.get('healthy_motto', lang),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: hintColor,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 34),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: T.get('email_hint', lang),
                      labelStyle: TextStyle(color: hintColor),
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: isDark ? Colors.grey : Colors.black54,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: isDark ? Colors.grey.shade800 : Colors.grey,
                        ),
                      ),
                      filled: true,
                      fillColor: cardColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: T.get('password_hint', lang),
                      labelStyle: TextStyle(color: hintColor),
                      prefixIcon: Icon(
                        Icons.lock_outline,
                        color: isDark ? Colors.grey : Colors.black54,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: isDark ? Colors.grey.shade800 : Colors.grey,
                        ),
                      ),
                      filled: true,
                      fillColor: cardColor,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _isLoading
                      ? const CircularProgressIndicator(
                          color: Color(0xFF4A6B22),
                        )
                      : Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4A6B22),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  T.get('login_btn', lang),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton(
                                onPressed: _navigateToRegister,
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFF4A6B22),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  T.get('register_btn', lang),
                                  style: const TextStyle(
                                    color: Color(0xFF4A6B22),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            if (_supportsGoogle) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: OutlinedButton(
                                  onPressed: _loginWithGoogle,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: textColor,
                                    backgroundColor: cardColor,
                                    side: BorderSide(
                                      color: isDark
                                          ? Colors.grey.shade700
                                          : Colors.grey,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Text(
                                    T.get('google_login_btn', lang),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
