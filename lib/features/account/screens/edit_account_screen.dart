import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';
import '../../auth/models/user_model.dart';
import '../bloc/account_bloc.dart';
import '../bloc/account_event.dart';
import '../bloc/account_state.dart';
import '../repositories/account_repository.dart';

class EditAccountScreen extends StatelessWidget {
  const EditAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;

    if (authState is! AuthAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit account')),
        body: const Center(child: Text('Please log in to edit your account.')),
      );
    }

    return BlocProvider(
      create: (context) => AccountBloc(
        accountRepository: AccountRepository(database: AppDatabase.instance),
        userId: authState.user.id,
      ),
      child: EditAccountView(user: authState.user),
    );
  }
}

class EditAccountView extends StatefulWidget {
  const EditAccountView({super.key, required this.user});

  final UserModel user;

  @override
  State<EditAccountView> createState() => _EditAccountViewState();
}

class _EditAccountViewState extends State<EditAccountView> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _usernameController;
  late final TextEditingController _phoneController;

  String? _gender;

  @override
  void initState() {
    super.initState();

    _usernameController = TextEditingController(text: widget.user.username);

    _phoneController = TextEditingController(text: widget.user.phone);

    final gender = widget.user.gender;

    _gender = gender == 'male' || gender == 'female' ? gender : null;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();

    super.dispose();
  }

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your username.';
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

  void _saveChanges() {
    final bloc = context.read<AccountBloc>();

    if (bloc.state is AccountSaving) {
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

    bloc.add(
      AccountUpdateRequested(
        username: _usernameController.text,
        phone: _phoneController.text,
        gender: gender,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<AccountBloc, AccountState>(
      listener: (context, state) {
        if (state is AccountFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }

        if (state is AccountUpdateSuccess) {
          // تحديث بيانات المستخدم في جلسة تسجيل الدخول.
          context.read<AuthBloc>().add(AuthUserUpdated(user: state.user));

          // عرض القيم بعد تنظيفها وحفظها.
          _usernameController.text = state.user.username;
          _phoneController.text = state.user.phone;

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(content: Text('Your account has been updated.')),
            );
        }
      },
      builder: (context, state) {
        final isSaving = state is AccountSaving;

        return PopScope(
          canPop: !isSaving,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Edit account'),
              leading: IconButton(
                tooltip: 'Back',
                onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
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
                          const SizedBox(height: 28),

                          Text('Username', style: textTheme.titleSmall),
                          const SizedBox(height: 8),

                          AppTextField(
                            controller: _usernameController,
                            hintText: 'Username',
                            prefixIcon: Icons.person_outline,
                            enabled: !isSaving,
                            textInputAction: TextInputAction.next,
                            validator: _validateUsername,
                          ),
                          const SizedBox(height: 20),

                          Text('Phone number', style: textTheme.titleSmall),
                          const SizedBox(height: 8),

                          AppTextField(
                            controller: _phoneController,
                            hintText: 'Phone number',
                            prefixIcon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            enabled: !isSaving,
                            validator: _validatePhone,
                            onFieldSubmitted: (_) => _saveChanges(),
                          ),
                          const SizedBox(height: 20),

                          Text('Gender', style: textTheme.titleSmall),
                          const SizedBox(height: 8),

                          DropdownButtonFormField<String>(
                            value: _gender,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              hintText: 'Select gender',
                              prefixIcon: Icon(Icons.people_outline),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'male',
                                child: Text('Male'),
                              ),
                              DropdownMenuItem(
                                value: 'female',
                                child: Text('Female'),
                              ),
                            ],
                            onChanged: isSaving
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
                          const SizedBox(height: 32),

                          AppButton(
                            text: 'Save changes',
                            isLoading: isSaving,
                            onPressed: isSaving ? null : _saveChanges,
                          ),
                          const SizedBox(height: 12),

                          AppButton(
                            text: 'Cancel',
                            isOutlined: true,
                            onPressed: isSaving
                                ? null
                                : () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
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
