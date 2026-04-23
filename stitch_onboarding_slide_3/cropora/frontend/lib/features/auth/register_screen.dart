import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../shared/widgets.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'auth_provider.dart';
import 'otp_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)?.fillAllFields ?? 'Please fill all fields')),
      );
      return;
    }

    final identifier = _emailController.text.trim();
    final isEmail = identifier.contains('@');

    if (isEmail) {
      // Backend /register automatically generates and sends the first OTP
      final success = await ref.read(authProvider.notifier).register(
        _nameController.text.trim(),
        identifier,
        _passwordController.text,
      );
      
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)?.accountCreated ?? 'Account created. OTP sent to your email.')),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtpScreen(
              name: _nameController.text.trim(),
              email: identifier,
              password: _passwordController.text,
            ),
          ),
        );
      } else if (mounted) {
        final error = ref.read(authProvider).error;
        if (error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error)),
          );
        }
      }
    } else {
      // Mobile registration flow remains normal
      final success = await ref.read(authProvider.notifier).register(
        _nameController.text.trim(),
        identifier,
        _passwordController.text,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)?.registrationSuccessful ?? 'Registration successful. Please login.')),
        );
        Navigator.pop(context);
      } else if (mounted) {
        final error = ref.read(authProvider).error;
        if (error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error)),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(loc?.createAccount ?? 'Create Account', style: AppTextStyles.heading1),
              const SizedBox(height: 8),
              Text(loc?.signupSubtitle ?? 'Sign up to start your smart farming journey', style: AppTextStyles.body2),
              const SizedBox(height: 32),
              CustomTextField(
                controller: _nameController,
                hint: loc?.fullName ?? 'Full Name',
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                hint: loc?.emailOrPhone ?? 'Email or Mobile Number',
                prefixIcon: Icons.contact_mail_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _passwordController,
                hint: loc?.password ?? 'Password',
                isPassword: true,
                prefixIcon: Icons.lock_outline,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: loc?.signupButton ?? 'Sign Up / Send OTP',
                isLoading: authState.isLoading,
                onPressed: _handleRegister,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
