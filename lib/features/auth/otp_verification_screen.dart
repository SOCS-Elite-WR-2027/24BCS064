import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/disclaimer_banner.dart';
import '../../services/auth/auth_service.dart';
import '../../state/app_state.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.appState,
    required this.email,
    required this.initialLocalOtp,
  });

  final AppState appState;
  final String email;
  final String initialLocalOtp;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  late String _activeLocalOtp;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _activeLocalOtp = widget.initialLocalOtp;
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await widget.appState.verifyOtp(
        email: widget.email,
        code: _otpController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account verified successfully.')),
      );
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resend() async {
    try {
      final code = await widget.appState.resendOtp(widget.email);
      if (!mounted) return;
      setState(() => _activeLocalOtp = code);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New local verification code generated.')),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OTP Verification')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Verify ${widget.email}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),
                    DisclaimerBanner(
                      message:
                          'Offline mode: no SMS/email gateway is configured. Local verification code: $_activeLocalOtp',
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        labelText: '6-digit Verification Code',
                        prefixIcon: Icon(Icons.pin_outlined),
                      ),
                      validator: (v) => (v == null || !Validators.isValidOtp(v))
                          ? 'Enter the 6-digit code'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _isLoading ? null : _verify,
                      child: Text(_isLoading ? 'Verifying...' : 'Verify OTP'),
                    ),
                    TextButton(
                      onPressed: _resend,
                      child: const Text('Generate New Code'),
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
