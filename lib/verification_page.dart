import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'login_page.dart';
import 'home_page.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final _authService = AuthService();
  bool _isLoading = false;
  bool _isVerified = false;
  bool _resendLoading = false;
  DateTime? _lastResendAt;

  @override
  void initState() {
    super.initState();
    _checkVerification();
  }

  Future<void> _checkVerification() async {
    setState(() => _isLoading = true);
    final verified = await _authService.refreshEmailVerificationStatus();
    if (mounted) {
      setState(() {
        _isVerified = verified;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0F0C29),
                  Color(0xFF302B63),
                  Color(0xFF24243E),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 35,
                  horizontal: 25,
                ),
                width: 350,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(20),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(76),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon
                    Icon(
                      _isVerified ? Icons.verified_user : Icons.mail_outline,
                      size: 64,
                      color: _isVerified ? Colors.green : Colors.white70,
                    ),
                    const SizedBox(height: 25),

                    // Title
                    Text(
                      _isVerified ? 'Email Verified!' : 'Verify Your Email',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Instructions
                    Text(
                      _isVerified
                          ? 'Your email has been verified. You can now login to your account.'
                          : 'We have sent a verification email to your address. Please check your inbox and click the verification link.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Loading indicator or buttons
                    if (_isLoading)
                      const CircularProgressIndicator(color: Colors.white)
                    else if (_isVerified)
                      ElevatedButton(
                        onPressed: () async {
                          // ensure latest verification state then go to home
                          final navigator = Navigator.of(context);
                          setState(() => _isLoading = true);
                          await _authService.refreshEmailVerificationStatus();
                          if (!mounted) return;
                          setState(() => _isLoading = false);
                          navigator.pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const HomePage()),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8E2DE2),
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Continue to Login",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      Column(
                        children: [
                          // Check status button
                          ElevatedButton(
                            onPressed: _checkVerification,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8E2DE2),
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Check Status",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Resend verification email button
                          SizedBox(
                            width: double.infinity,
                            child: _resendLoading
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                  )
                                : ElevatedButton(
                                    onPressed: () async {
                                      final messenger = ScaffoldMessenger.of(
                                        context,
                                      );
                                      // simple cooldown to avoid accidental spam
                                      if (_lastResendAt != null &&
                                          DateTime.now()
                                                  .difference(_lastResendAt!)
                                                  .inSeconds <
                                              30) {
                                        if (!mounted) return;
                                        messenger.showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Please wait before resending.',
                                            ),
                                            backgroundColor: Colors.orange,
                                          ),
                                        );
                                        return;
                                      }
                                      setState(() {
                                        _resendLoading = true;
                                      });
                                      final res = await _authService
                                          .sendEmailVerification();
                                      if (!mounted) return;
                                      setState(() {
                                        _resendLoading = false;
                                        _lastResendAt = DateTime.now();
                                      });
                                      if (!mounted) return;
                                      if (res['success'] == true) {
                                        messenger.showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Verification email resent.',
                                            ),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      } else {
                                        final msg =
                                            (res['message'] ??
                                                    res['code'] ??
                                                    'Failed to resend email')
                                                .toString();
                                        messenger.showSnackBar(
                                          SnackBar(
                                            content: Text(msg),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      side: const BorderSide(
                                        color: Colors.white24,
                                      ),
                                      minimumSize: const Size(
                                        double.infinity,
                                        50,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text(
                                      "Resend Verification Email",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 12),

                          // Back to login button
                          TextButton(
                            onPressed: () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginPage(),
                              ),
                            ),
                            child: const Text(
                              "← Back to Login",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
