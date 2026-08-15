import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/routes/app_routes.dart';
import '../../core/network/api_client.dart';
import '../../providers/auth_provider.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  const OtpVerifyScreen({super.key, required this.mobile, required this.role});
  final String mobile;
  final String role;

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final _otpController = TextEditingController();
  bool _loading = false;
  String? _error;
  int _secondsLeft = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _secondsLeft = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft == 0) {
        t.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _resend() async {
    try {
      final data = await ref.read(authControllerProvider.notifier).requestOtp(widget.mobile);
      _startTimer();
      if (data['dev_otp'] != null && mounted) {
        _showDevOtpBanner(data['dev_otp'].toString());
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    }
  }

  void _showDevOtpBanner(String otp) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('DEV MODE — your OTP is $otp')),
    );
  }

  Future<void> _verify() async {
    if (_otpController.text.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await ref.read(authControllerProvider.notifier).verifyOtp(
            mobile: widget.mobile,
            otp: _otpController.text.trim(),
            role: widget.role,
          );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.homeForRole(user.primaryRole), (route) => false);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Enter the OTP sent to +91 ${widget.mobile}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 24),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 8),
                decoration: const InputDecoration(counterText: '', hintText: '••••••'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(_secondsLeft > 0 ? 'Resend OTP in ${_secondsLeft}s' : "Didn't get it?"),
                  const Spacer(),
                  TextButton(
                    onPressed: _secondsLeft == 0 ? _resend : null,
                    child: const Text('RESEND OTP'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _verify,
                  child: _loading
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('VERIFY & CONTINUE'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
