import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mental_wellness/features/auth/bloc/auth_bloc.dart';
import 'package:mental_wellness/features/auth/bloc/auth_event.dart';
import 'package:mental_wellness/features/auth/bloc/auth_state.dart';
import 'package:mental_wellness/features/home/screens/home_screen.dart';
import 'package:mental_wellness/features/onboarding/screens/onboarding_screen.dart';

import '../../../core/widgets/app_button.dart';

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    // بدء الفحص بعد ظهور الشاشة وتسجيل المستمع.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      final authBloc = context.read<AuthBloc>();

      if (authBloc.state is AuthAuthenticated) {
        _openScreen(const HomeScreen());
      } else {
        authBloc.add(const AuthSessionCheckRequested());
      }
    });
  }

  void _openScreen(Widget screen) {
    if (!mounted || _hasNavigated) {
      return;
    }

    _hasNavigated = true;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => screen),
      (route) => false,
    );
  }

  void _retry() {
    context.read<AuthBloc>().add(const AuthSessionCheckRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          // الجلسة محفوظة والحساب موجود.
          _openScreen(const HomeScreen());
        } else if (state is AuthInitial) {
          // انتهى الفحص ولا توجد جلسة صالحة.
          _openScreen(const OnboardingScreen());
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: state is AuthFailure
                      ? SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline, size: 48),
                              const SizedBox(height: 16),
                              Text(
                                state.message,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 24),
                              AppButton(text: 'Try again', onPressed: _retry),
                            ],
                          ),
                        )
                      : const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 20),
                            Text('Loading your account...'),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
