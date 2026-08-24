import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/network/dio_client.dart';
import 'package:labees_dashboard/core/services/dashboard_push_service.dart';
import 'package:labees_dashboard/features/auth/presentation/screens/login_screen.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  static const String routePath = '/login/create-account';

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  static const _emailVerificationContinueUrl =
      'https://portal.labees.qa/#/login/create-account';

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController(text: '+974 ');
  final _license = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  late final Dio _publicDio = Dio(
    BaseOptions(
      baseUrl: DioClient.getDio().options.baseUrl,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
    ),
  );

  bool _emailSent = false;
  String? _firebaseIdToken;
  bool _busy = false;
  bool _submitted = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _license.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  String get _normalizedPhone =>
      _phone.text.trim().replaceAll(RegExp(r'[\s()-]'), '');

  Future<void> _startVerification() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // Keep the Firebase session available in the original tab while the
      // user opens the verification message. Safari can reject this storage;
      // DashboardPushService falls back to a current-tab session safely.
      final configured = await DashboardPushService.instance.prepareAuth(
        persistence: Persistence.LOCAL,
      );
      if (!configured) throw StateError('Verification is not configured.');
      final auth = FirebaseAuth.instance;
      await auth.signOut();

      UserCredential credential;
      try {
        credential = await auth.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      } on FirebaseAuthException catch (error) {
        if (error.code != 'email-already-in-use') rethrow;
        credential = await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
      if (credential.user?.emailVerified != true) {
        await credential.user?.sendEmailVerification(
          ActionCodeSettings(
            url: _emailVerificationContinueUrl,
            // Firebase's hosted action handler verifies the code, then sends
            // the user back to the branded portal route.
            handleCodeInApp: false,
            linkDomain: 'portal.labees.qa',
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _emailSent = true;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _message(error, 'Could not start verification.');
      });
    }
  }

  Future<void> _finishEmailVerification() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final configured = await DashboardPushService.instance.prepareAuth(
        persistence: Persistence.LOCAL,
      );
      if (!configured) throw StateError('Verification is not configured.');
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw StateError(
          'Your verification session is no longer available. Return to the original tab and request a new link.',
        );
      }
      await currentUser.reload();
      final user = FirebaseAuth.instance.currentUser;
      if (user?.emailVerified != true) {
        throw StateError(
          'Email is not verified yet. Open the verification link, then retry.',
        );
      }
      final token = await user!.getIdToken(true);
      if (token == null) throw StateError('Verification token is missing.');
      if (!mounted) return;
      setState(() {
        _firebaseIdToken = token;
        _emailSent = false;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _message(error, 'Could not confirm email verification.');
      });
    }
  }

  Future<void> _submitVerifiedApplication() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final token = _firebaseIdToken;
    if (token == null) {
      setState(() => _error = 'Verify your email before applying.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _submit(token);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _message(error, 'Could not submit your application.');
      });
    }
  }

  Future<void> _submit(String firebaseIdToken) async {
    await _publicDio.post(
      '/vendor-applications',
      data: {
        'fullName': _name.text.trim(),
        'email': _email.text.trim(),
        'phoneNumber': _normalizedPhone,
        if (_license.text.trim().isNotEmpty)
          'licenseNumber': _license.text.trim(),
        'verificationMethod': 'email',
        'firebaseIdToken': firebaseIdToken,
        'password': _password.text,
        'confirmPassword': _confirmPassword.text,
      },
    );
    try {
      await FirebaseAuth.instance.signOut();
    } catch (error) {
      // The application was already accepted by the API. Do not show a false
      // submission failure because the browser could not clear auth state.
      debugPrint('[Firebase] post-application sign-out skipped: $error');
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _submitted = true;
    });
  }

  String _message(Object error, String fallback) {
    if (error is FirebaseAuthException && error.message?.isNotEmpty == true) {
      return error.message!;
    }
    if (error is DioException && error.response?.data is Map) {
      final body = Map<String, dynamic>.from(error.response!.data as Map);
      final message = body['message'];
      if (message is String && message.isNotEmpty) return message;
      final validation = body['error'];
      if (validation is Map && validation['details'] is List) {
        final details = validation['details'] as List;
        if (details.isNotEmpty && details.first is Map) {
          return (details.first as Map)['message']?.toString() ?? fallback;
        }
      }
    }
    final detail = error.toString().replaceFirst('Bad state: ', '').trim();
    return detail.isEmpty ? fallback : detail;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: _submitted ? _success() : _form(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _success() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(
        Icons.hourglass_top_rounded,
        size: 64,
        color: Color(0xFF123B63),
      ),
      const SizedBox(height: 16),
      const Text(
        'Application sent',
        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 10),
      const Text(
        'The Labees team will review your designer application. You can sign in after it is approved, then you will complete your brand profile, logo, banner, categories and delivery details.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 24),
      FilledButton(
        onPressed: () => context.go(LoginScreen.routePath),
        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF123B63)),
        child: const Text('Back to sign in'),
      ),
    ],
  );

  Widget _form() {
    final profileStep = _firebaseIdToken != null;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Labees Designer Portal',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Verify your email first, then complete your designer application for Labees review.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _step('1', 'Email', !profileStep),
              const Expanded(child: Divider()),
              _step('2', 'Verify', _emailSent),
              const Expanded(child: Divider()),
              _step('3', 'Application', profileStep),
            ],
          ),
          const SizedBox(height: 20),
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              color: const Color(0xFFFFEBEE),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
            const SizedBox(height: 16),
          ],
          if (!profileStep && !_emailSent) ...[
            _field(
              _email,
              'Business email address',
              keyboardType: TextInputType.emailAddress,
              validator: (value) => value?.contains('@') == true
                  ? null
                  : 'Enter a valid email address',
            ),
            _field(
              _password,
              'Create password',
              obscureText: true,
              validator: _passwordValidator,
            ),
            _field(
              _confirmPassword,
              'Confirm password',
              obscureText: true,
              validator: (value) =>
                  value == _password.text ? null : 'Passwords do not match',
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _busy ? null : _startVerification,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF123B63),
              ),
              child: Text(_busy ? 'Please wait…' : 'Send verification email'),
            ),
          ] else if (_emailSent) ...[
            Text(
              'A verification link was sent to ${_email.text.trim()}. Open it in a new tab, keep this page open, then return here.',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _finishEmailVerification,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF123B63),
              ),
              child: Text(
                _busy ? 'Checking…' : 'I verified my email — continue',
              ),
            ),
          ] else ...[
            const Text(
              'Email verified. Tell us about the person responsible for this designer account.',
            ),
            const SizedBox(height: 16),
            _field(_name, 'Full name', validator: _required),
            _field(
              _phone,
              'Qatar contact phone (+974 XXXXXXXX)',
              keyboardType: TextInputType.phone,
              validator: (_) =>
                  RegExp(r'^\+974\d{8}$').hasMatch(_normalizedPhone)
                  ? null
                  : 'Use +974 followed by 8 digits',
            ),
            _field(_license, 'Commercial/license number (optional)'),
            FilledButton(
              onPressed: _busy ? null : _submitVerifiedApplication,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF123B63),
              ),
              child: Text(_busy ? 'Submitting…' : 'Submit application'),
            ),
          ],
          const SizedBox(height: 12),
          TextButton(
            onPressed: _busy ? null : () => context.go(LoginScreen.routePath),
            child: const Text('Already approved? Sign in'),
          ),
        ],
      ),
    );
  }

  Widget _step(String number, String label, bool active) => Column(
    children: [
      CircleAvatar(
        radius: 17,
        backgroundColor: active
            ? const Color(0xFF123B63)
            : const Color(0xFFE1E6EB),
        foregroundColor: active ? Colors.white : const Color(0xFF65717C),
        child: Text(number),
      ),
      const SizedBox(height: 5),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  String? _passwordValidator(String? value) {
    final password = value ?? '';
    if (password.length < 8 ||
        !RegExp(r'[A-Z]').hasMatch(password) ||
        !RegExp(r'[a-z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password) ||
        !RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      return 'Use 8+ characters with upper/lowercase, a number and a symbol';
    }
    return null;
  }
}
