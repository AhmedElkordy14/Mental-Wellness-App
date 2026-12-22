import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class AuthBackground extends StatefulWidget {
  const AuthBackground({
    super.key,
    required this.child,
    this.topSpacing = 80,
    this.canGoBack = true,
  });

  final Widget child;
  final double topSpacing;
  final bool canGoBack;

  @override
  State<AuthBackground> createState() => _AuthBackgroundState();
}

class _AuthBackgroundState extends State<AuthBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _movementAnimation;

  bool _animationStarted = false;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );

    _fadeAnimation = _animationController.drive(
      CurveTween(curve: Curves.easeOut),
    );

    _movementAnimation = _animationController.drive(
      CurveTween(curve: Curves.easeOutCubic),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // خلفية ثابتة أثناء الحركة وفتح لوحة المفاتيح.
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Image.asset(
                  'assets/images/auth_background.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(26, widget.topSpacing, 26, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: AnimatedBuilder(
                        animation: _animationController,
                        child: widget.child,
                        builder: (context, child) {
                          final contentVisible =
                              _animationController.value > 0.1;

                          return IgnorePointer(
                            ignoring: !contentVisible,
                            child: ExcludeSemantics(
                              excluding: !contentVisible,
                              child: Transform.translate(
                                offset: Offset(
                                  0,
                                  24 * (1 - _movementAnimation.value),
                                ),
                                child: child,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // زر الرجوع.
          Positioned(
            top: 0,
            left: 8,
            child: SafeArea(
              child: IconButton(
                tooltip: 'Back',
                onPressed: widget.canGoBack
                    ? () => Navigator.of(context).maybePop()
                    : null,
                icon: const Icon(Icons.arrow_back),
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
