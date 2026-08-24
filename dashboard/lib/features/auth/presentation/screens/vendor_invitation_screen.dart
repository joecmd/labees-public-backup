import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/network/dio_client.dart';
import 'package:labees_dashboard/core/services/dashboard_push_service.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';

class VendorInvitationScreen extends StatefulWidget {
  const VendorInvitationScreen({super.key, required this.token});

  static const routePath = '/vendor-invite';
  final String token;

  @override
  State<VendorInvitationScreen> createState() => _VendorInvitationScreenState();
}

class _VendorInvitationScreenState extends State<VendorInvitationScreen> {
  late final Dio _publicDio = Dio(
    BaseOptions(
      baseUrl: DioClient.getDio().options.baseUrl,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      queryParameters: const {'localized': true},
    ),
  );
  final _otpController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  ConfirmationResult? _confirmation;
  RecaptchaVerifier? _recaptchaVerifier;
  String _fullName = '';
  String _phoneNumber = '';
  String? _firebaseIdToken;
  String? _error;
  bool _loading = true;
  bool _busy = false;
  bool _activated = false;

  @override
  void initState() {
    super.initState();
    _loadInvitation();
  }

  @override
  void dispose() {
    try {
      _recaptchaVerifier?.clear();
    } catch (_) {
      // The browser may already have removed the widget.
    }
    _otpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _normalizeQatarPhone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 8) return '+974$digits';
    if (digits.length == 11 && digits.startsWith('974')) return '+$digits';
    throw StateError('The invitation contains an invalid Qatar phone number.');
  }

  void _clearRecaptcha() {
    try {
      _recaptchaVerifier?.clear();
    } catch (_) {
      // The browser may have already destroyed the widget.
    }
    _recaptchaVerifier = null;
  }

  void _handleRecaptchaError(FirebaseAuthException error) {
    if (!mounted) return;
    setState(() {
      _confirmation = null;
      _busy = false;
      final detail = error.message?.trim();
      _error = detail == null || detail.isEmpty
          ? 'The security check could not be completed. Please try again.'
          : 'Security check failed (${error.code}): $detail';
    });
  }

  void _handleRecaptchaExpired() {
    if (!mounted) return;
    setState(() {
      _confirmation = null;
      _otpController.clear();
      _busy = false;
      _error = 'The security check expired. Send a new verification code.';
    });
  }

  Future<void> _loadInvitation() async {
    if (widget.token.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'This invitation link is incomplete.';
      });
      return;
    }
    try {
      Response<dynamic> response;
      try {
        response = await _publicDio.get(
          '/vendor-invitations/${Uri.encodeComponent(widget.token)}',
        );
      } on DioException catch (error) {
        // Cloud Run may need a cold start. Retry one timeout automatically so
        // users do not see a valid invite described as expired.
        if (error.type != DioExceptionType.connectionTimeout &&
            error.type != DioExceptionType.receiveTimeout) {
          rethrow;
        }
        response = await _publicDio.get(
          '/vendor-invitations/${Uri.encodeComponent(widget.token)}',
        );
      }
      final data = response.data['data'] as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _fullName = data['fullName'] as String? ?? '';
        _phoneNumber = data['phoneNumber'] as String? ?? '';
        _emailController.text = data['email'] as String? ?? '';
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _message(error, 'Could not load the invitation.');
      });
    }
  }

  Future<void> _sendOtp() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    RecaptchaVerifier? verifier;
    try {
      final configured = await DashboardPushService.instance.prepareAuth();
      if (!configured) {
        final detail =
            DashboardPushService.instance.firebaseInitializationError;
        throw StateError(
          detail == null || detail.isEmpty
              ? 'Phone verification is not configured.'
              : 'Firebase could not start: $detail',
        );
      }
      final phoneNumber = _normalizeQatarPhone(_phoneNumber);

      // A verifier is single-use. Reusing a stale widget is a common source
      // of auth/argument-error and auth/captcha-check-failed on WebKit.
      _clearRecaptcha();
      _confirmation = null;
      _firebaseIdToken = null;
      _otpController.clear();
      await FirebaseAuth.instance.signOut();
      verifier = RecaptchaVerifier(
        // FlutterFire 5 exposes the web verifier through its platform delegate
        // but marks delegateFor protected; this is the same app delegate used
        // internally by FirebaseAuth.signInWithPhoneNumber.
        // ignore: invalid_use_of_protected_member
        auth: FirebaseAuthPlatform.instance.delegateFor(app: Firebase.app()),
        container: 'recaptcha-container',
        size: RecaptchaVerifierSize.normal,
        theme: RecaptchaVerifierTheme.light,
        onError: _handleRecaptchaError,
        onExpired: _handleRecaptchaExpired,
      );
      _recaptchaVerifier = verifier;
      // Render before sending so the user completes the same challenge that
      // is attached to this confirmation request, including on iOS Safari.
      await verifier.render();
      final confirmation = await FirebaseAuth.instance.signInWithPhoneNumber(
        phoneNumber,
        verifier,
      );
      if (!mounted) return;
      setState(() {
        _confirmation = confirmation;
        _busy = false;
      });
    } catch (error) {
      if (verifier != null && identical(_recaptchaVerifier, verifier)) {
        _clearRecaptcha();
      }
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _message(error, 'Could not send the verification SMS.');
      });
    }
  }

  Future<void> _verifyOtp() async {
    final code = _otpController.text.replaceAll(RegExp(r'\D'), '');
    final confirmation = _confirmation;
    if (code.length != 6 || confirmation == null) {
      setState(() => _error = 'Enter the 6-digit code sent to your phone.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final credential = await confirmation.confirm(code);
      final token = await credential.user?.getIdToken(true);
      if (token == null || token.isEmpty) {
        throw StateError('Phone verification did not return a token.');
      }
      _clearRecaptcha();
      if (!mounted) return;
      setState(() {
        _firebaseIdToken = token;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      final errorCode = error is FirebaseAuthException ? error.code : '';
      final expired =
          errorCode == 'code-expired' || errorCode == 'session-expired';
      setState(() {
        if (expired) {
          _confirmation = null;
          _otpController.clear();
        }
        _busy = false;
        _error = _message(
          error,
          'The verification code is invalid or expired.',
        );
      });
    }
  }

  Future<void> _activate() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final firebaseIdToken = _firebaseIdToken;
    if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
      setState(
        () => _error = 'Verify your phone before activating the account.',
      );
      return;
    }
    if (!email.contains('@')) {
      setState(() => _error = 'Enter your invited email address.');
      return;
    }
    if (password.length < 8 ||
        !RegExp(r'[A-Z]').hasMatch(password) ||
        !RegExp(r'[a-z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password) ||
        !RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      setState(
        () => _error =
            'Password needs 8 characters with upper/lowercase, a number and a symbol.',
      );
      return;
    }
    if (password != _confirmPasswordController.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _publicDio.post(
        '/vendor-invitations/${Uri.encodeComponent(widget.token)}/claim',
        data: {
          'firebaseIdToken': firebaseIdToken,
          'email': email,
          'password': password,
          'confirmPassword': _confirmPasswordController.text,
        },
      );
      try {
        await FirebaseAuth.instance.signOut();
      } catch (error) {
        // The API claim is already committed. A browser sign-out failure must
        // not make a successful activation look like a failed one.
        debugPrint('[Firebase] post-activation sign-out skipped: $error');
      }
      if (!mounted) return;
      setState(() {
        _activated = true;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _message(error, 'Could not activate the vendor account.');
      });
    }
  }

  String _message(Object error, String fallback) {
    if (error is FirebaseAuthException && error.message?.isNotEmpty == true) {
      return '${error.code}: ${error.message!}';
    }
    if (error is DioException) {
      final body = error.response?.data;
      if (body is Map<String, dynamic>) {
        final message = body['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    }
    // Do not hide an unexpected Firebase/reCAPTCHA browser error. This text is
    // safe to show (it contains no token/password) and lets support identify
    // configuration, quota, popup and network failures precisely.
    final detail = error.toString().trim();
    if (detail.isNotEmpty && detail != 'Exception') {
      return '$fallback ($detail)';
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _buildContent(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_activated) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 64),
          const SizedBox(height: 16),
          const Text(
            'Vendor account activated',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('You can now sign in with ${_emailController.text.trim()}.'),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => context.go(LoginScreen.routePath),
            child: const Text('Go to sign in'),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Activate your Labees vendor account',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(_fullName.isEmpty ? 'Vendor invitation' : 'Welcome, $_fullName'),
        const SizedBox(height: 24),
        if (_error != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFFFFEBEE),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          ),
          const SizedBox(height: 16),
        ],
        if (_fullName.isEmpty) ...[
          const Text(
            'The invitation details could not be loaded. Please retry.',
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy
                ? null
                : () {
                    setState(() {
                      _loading = true;
                      _error = null;
                    });
                    _loadInvitation();
                  },
            child: const Text('Retry'),
          ),
        ] else if (_confirmation == null && _firebaseIdToken == null) ...[
          Text(
            'We will send a verification code to $_phoneNumber. Keep this page open while you complete the security check.',
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _sendOtp,
            child: Text(_busy ? 'Sending…' : 'Send verification SMS'),
          ),
        ] else if (_firebaseIdToken == null) ...[
          TextField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: '6-digit verification code',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _verifyOtp,
            child: Text(_busy ? 'Verifying…' : 'Verify phone'),
          ),
          TextButton(
            onPressed: _busy ? null : _sendOtp,
            child: const Text('Send a new code'),
          ),
        ] else ...[
          const Text(
            'Phone verified. Add your required email and choose a password.',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email address',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirmPasswordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Confirm password',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _activate,
            child: Text(_busy ? 'Activating…' : 'Activate vendor account'),
          ),
        ],
      ],
    );
  }
}
