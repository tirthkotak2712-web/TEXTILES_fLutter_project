import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:textiles/core/validators.dart';
import 'package:textiles/repositories/store_repository.dart';
import 'package:textiles/resources/app_styles.dart';
import 'package:textiles/widgets/app_bar.dart';
import 'package:textiles/widgets/common.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final error = await context
        .read<StoreRepository>()
        .resetPassword(email: _email.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showAppMessage(context, error);
      return;
    }
    showAppMessage(
      context,
      'Password reset email sent! Check your inbox.',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => goBack(context),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
            const Text(
              'Forgot Password',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            const Text(
              'Enter the email on your account and we\'ll send you a reset link.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 18),
            Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Email',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    validator: AppValidators.email,
                    decoration: AppStyles.field(hint: 'Enter your email'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _busy
                ? const Center(child: CircularProgressIndicator())
                : PrimaryButton(
                    label: 'Send Reset Link',
                    onPressed: _submit,
                  ),
          ],
        ),
      ),
    );
  }
}
