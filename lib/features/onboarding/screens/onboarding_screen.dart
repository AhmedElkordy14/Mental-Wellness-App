import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/screens/register_screen.dart';
import '../widgets/feature_item.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  bool _animationStarted = false;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // احترام إعداد تقليل الحركة على الجهاز.
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    if (reduceMotion) {
      _animationController.value = 1;
      _animationStarted = true;
    } else if (!_animationStarted) {
      _animationStarted = true;
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _animatedItem({
    required double start,
    required double end,
    required Widget child,
  }) {
    final animation = _animationController.drive(
      CurveTween(curve: Interval(start, end, curve: Curves.easeOutCubic)),
    );

    return FadeTransition(
      opacity: animation,
      child: AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, 18 * (1 - animation.value)),
            child: child,
          );
        },
      ),
    );
  }

  void _openRegister() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const RegisterScreen()));
  }

  void _openLogin() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final safePadding = MediaQuery.of(context).padding;

              final artworkHeight = constraints.maxWidth * 0.64;

              final topSpace = artworkHeight > safePadding.top
                  ? artworkHeight - safePadding.top
                  : 0.0;

              final horizontalPadding = constraints.maxWidth < 360
                  ? 20.0
                  : 26.0;

              return Stack(
                fit: StackFit.expand,
                children: [
                  // الخلفية ثابتة حتى تبقى القراءة مريحة.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: Image.asset(
                          'assets/images/onboarding_background.png',
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),
                  ),

                  SafeArea(
                    child: LayoutBuilder(
                      builder: (context, safeConstraints) {
                        return SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            0,
                            horizontalPadding,
                            20,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: safeConstraints.maxHeight > 20
                                  ? safeConstraints.maxHeight - 20
                                  : 0,
                            ),
                            child: IntrinsicHeight(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(height: topSpace),

                                  _animatedItem(
                                    start: 0,
                                    end: 0.45,
                                    child: Text(
                                      'Understand your\nwellbeing',
                                      style: textTheme.headlineLarge?.copyWith(
                                        fontFamily: 'serif',
                                        fontSize: 32,
                                        height: 1.08,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.7,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  _animatedItem(
                                    start: 0.08,
                                    end: 0.53,
                                    child: Text(
                                      'Answer simple questions, view '
                                      'your results, and keep a personal '
                                      'assessment history.',
                                      style: textTheme.bodyLarge?.copyWith(
                                        fontSize: 15,
                                        height: 1.4,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  _animatedItem(
                                    start: 0.18,
                                    end: 0.63,
                                    child: const FeatureItem(
                                      icon: Icons.assignment_outlined,
                                      backgroundColor: Color(0xFFDDEADD),
                                      iconColor: AppColors.primary,
                                      title: 'Choose an assessment',
                                      description:
                                          'Explore questionnaires to '
                                          'reflect on your wellbeing.',
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  _animatedItem(
                                    start: 0.28,
                                    end: 0.73,
                                    child: const FeatureItem(
                                      icon: Icons.access_time,
                                      backgroundColor: Color(0xFFECE5F3),
                                      iconColor: AppColors.purple,
                                      title: 'Answer at your own pace',
                                      description:
                                          'Take your time, whenever '
                                          'it suits you.',
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  _animatedItem(
                                    start: 0.38,
                                    end: 0.83,
                                    child: const FeatureItem(
                                      icon: Icons.bar_chart_rounded,
                                      backgroundColor: Color(0xFFE1E8D4),
                                      iconColor: AppColors.primary,
                                      title: 'Review your history',
                                      description:
                                          'Keep track of your past '
                                          'results in one place.',
                                    ),
                                  ),
                                  const SizedBox(height: 28),

                                  const Spacer(),

                                  _animatedItem(
                                    start: 0.5,
                                    end: 1,
                                    child: AnimatedBuilder(
                                      animation: _animationController,
                                      builder: (context, child) {
                                        // منع الضغط قبل ظهور الأزرار.
                                        final buttonsVisible =
                                            _animationController.value > 0.5;

                                        return IgnorePointer(
                                          ignoring: !buttonsVisible,
                                          child: ExcludeSemantics(
                                            excluding: !buttonsVisible,
                                            child: child!,
                                          ),
                                        );
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          AppButton(
                                            text: 'Get started',
                                            onPressed: _openRegister,
                                          ),
                                          const SizedBox(height: 10),
                                          AppButton(
                                            text: 'I already have an account',
                                            isOutlined: true,
                                            onPressed: _openLogin,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
