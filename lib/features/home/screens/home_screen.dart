import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/animated_page.dart';
import '../../../core/widgets/app_button.dart';
import '../../account/screens/edit_account_screen.dart';
import '../../assessments/screens/assessments_screen.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';
import '../../auth/models/user_model.dart';
import '../../history/screens/history_screen.dart';
import '../../onboarding/screens/onboarding_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (_selectedIndex == index) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildSelectedPage(UserModel user) {
    final Widget page;

    switch (_selectedIndex) {
      case 0:
        page = const AssessmentsScreen();
        break;

      case 1:
        page = const HistoryScreen();
        break;

      case 2:
        page = _buildAccountPage(user);
        break;

      default:
        page = const AssessmentsScreen();
    }

    return AnimatedPage(key: ValueKey(_selectedIndex), child: page);
  }

  void _openEditAccount() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const EditAccountScreen()));
  }

  void _logout() {
    context.read<AuthBloc>().add(const AuthLogoutRequested());
  }

  Widget _buildAccountPage(UserModel user) {
    final textTheme = Theme.of(context).textTheme;

    final genderLabel = user.gender == 'male'
        ? 'Male'
        : user.gender == 'female'
        ? 'Female'
        : 'Not specified';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Account'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: CircleAvatar(
                      radius: 42,
                      backgroundColor: AppColors.lightGreen,
                      child: Icon(
                        Icons.person_outline,
                        size: 44,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    user.username,
                    style: textTheme.headlineSmall?.copyWith(
                      fontFamily: 'serif',
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  Text(
                    user.hasEmail ? user.email! : user.phone,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildAccountField(
                          label: 'Username',
                          value: user.username,
                        ),
                        const Divider(height: 28),

                        _buildAccountField(
                          label: 'Email',
                          value: user.hasEmail ? user.email! : 'Not added yet',
                        ),
                        const Divider(height: 28),

                        _buildAccountField(
                          label: 'Phone number',
                          value: user.phone,
                        ),
                        const Divider(height: 28),

                        _buildAccountField(label: 'Gender', value: genderLabel),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  AppButton(text: 'Edit account', onPressed: _openEditAccount),
                  const SizedBox(height: 16),

                  TextButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Log out'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountField({required String label, required String value}) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }

        if (state is AuthInitial) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const OnboardingScreen()),
            (route) => false,
          );
        }
      },
      builder: (context, state) {
        if (state is! AuthAuthenticated) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: _buildSelectedPage(state.user),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              backgroundColor: AppColors.background,
              indicatorColor: AppColors.lightGreen,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              animationDuration: const Duration(milliseconds: 300),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: const [
                NavigationDestination(
                  icon: Icon(
                    Icons.assignment_outlined,
                    color: AppColors.textSecondary,
                  ),
                  selectedIcon: Icon(
                    Icons.assignment,
                    color: AppColors.primary,
                  ),
                  label: 'Assessments',
                ),
                NavigationDestination(
                  icon: Icon(
                    Icons.history_outlined,
                    color: AppColors.textSecondary,
                  ),
                  selectedIcon: Icon(Icons.history, color: AppColors.primary),
                  label: 'History',
                ),
                NavigationDestination(
                  icon: Icon(
                    Icons.person_outline,
                    color: AppColors.textSecondary,
                  ),
                  selectedIcon: Icon(Icons.person, color: AppColors.primary),
                  label: 'Account',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
