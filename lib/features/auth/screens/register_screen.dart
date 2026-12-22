import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/validators/password_validator.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../home/screens/home_screen.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_background.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _gender;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
  }

  void _register() {
    if (context.read<AuthBloc>().state is AuthLoading) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final gender = _gender;

    if (gender == null) {
      return;
    }

    FocusScope.of(context).unfocus();

    context.read<AuthBloc>().add(
      AuthRegisterRequested(
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        gender: gender,
      ),
    );
  }

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your username.';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();

    if (email.isEmpty) {
      return 'Please enter your email.';
    }

    if (email.length > 254 ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    final phone = (value ?? '').trim().replaceAll(RegExp(r'[\s()-]'), '');

    if (phone.isEmpty) {
      return 'Please enter your phone number.';
    }

    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(phone)) {
      return 'Please enter a valid phone number.';
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }

    if (value != _passwordController.text) {
      return 'Passwords do not match.';
    }

    return null;
  }

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        // التعامل مع الأحداث عندما تكون هذه الشاشة ظاهرة فقط.
        if (ModalRoute.of(context)?.isCurrent != true) {
          return;
        }

        if (state is AuthFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }

        if (state is AuthAuthenticated) {
          _passwordController.clear();
          _confirmPasswordController.clear();

          ScaffoldMessenger.of(context).hideCurrentSnackBar();

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return PopScope(
          canPop: !isLoading,
          child: AuthBackground(
            topSpacing: 100,
            canGoBack: !isLoading,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Create your account',
                    style: textTheme.headlineLarge?.copyWith(
                      fontFamily: 'serif',
                      fontSize: 30,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Text(
                    'Set up your account to get started.',
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 15,
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // اسم المستخدم.
                  AppTextField(
                    controller: _usernameController,
                    hintText: 'Username',
                    prefixIcon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    enabled: !isLoading,
                    validator: _validateUsername,
                  ),
                  const SizedBox(height: 14),

                  // البريد الإلكتروني المستخدم لتسجيل الدخول.
                  AppTextField(
                    controller: _emailController,
                    hintText: 'Email',
                    prefixIcon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: !isLoading,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 14),

                  // رقم الهاتف ضمن بيانات الحساب.
                  AppTextField(
                    controller: _phoneController,
                    hintText: 'Phone number',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    enabled: !isLoading,
                    validator: _validatePhone,
                  ),
                  const SizedBox(height: 14),

                  // كلمة المرور وفق الشروط المشتركة.
                  AppTextField(
                    controller: _passwordController,
                    hintText: 'Password',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    textInputAction: TextInputAction.next,
                    enabled: !isLoading,
                    validator: PasswordValidator.validate,
                  ),
                  const SizedBox(height: 8),

                  Text(
                    'Use at least 8 characters, including an uppercase '
                    'letter, a lowercase letter, a number, and a symbol '
                    'such as ! @ #.',
                    style: textTheme.bodySmall?.copyWith(
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // تأكيد كلمة المرور.
                  AppTextField(
                    controller: _confirmPasswordController,
                    hintText: 'Confirm password',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    enabled: !isLoading,
                    validator: _validateConfirmPassword,
                    onFieldSubmitted: (_) => _register(),
                  ),
                  const SizedBox(height: 14),

                  // الجنس.
                  DropdownButtonFormField<String>(
                    initialValue: _gender,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      hintText: 'Gender',
                      prefixIcon: Icon(Icons.people_outline),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'male', child: Text('Male')),
                      DropdownMenuItem(value: 'female', child: Text('Female')),
                    ],
                    onChanged: isLoading
                        ? null
                        : (value) {
                            setState(() {
                              _gender = value;
                            });
                          },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select your gender.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 28),

                  AppButton(
                    text: 'Create account',
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _register,
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Already registered?', style: textTheme.bodyMedium),
                      TextButton(
                        onPressed: isLoading ? null : _openLogin,
                        child: const Text(
                          'Log in',
                          style: TextStyle(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
