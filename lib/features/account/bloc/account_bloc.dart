import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/models/auth_exception.dart';
import '../repositories/account_repository.dart';
import 'account_event.dart';
import 'account_state.dart';

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  AccountBloc({
    required AccountRepository accountRepository,
    required int userId,
  }) : _accountRepository = accountRepository,
       _userId = userId,
       super(const AccountInitial()) {
    on<AccountUpdateRequested>(_onAccountUpdateRequested);
  }

  final AccountRepository _accountRepository;
  final int _userId;

  Future<void> _onAccountUpdateRequested(
    AccountUpdateRequested event,
    Emitter<AccountState> emit,
  ) async {
    // منع تكرار طلب الحفظ أثناء تنفيذ الطلب الحالي.
    if (state is AccountSaving) {
      return;
    }

    emit(const AccountSaving());

    try {
      final updatedUser = await _accountRepository.updateProfile(
        userId: _userId,
        username: event.username,
        phone: event.phone,
        gender: event.gender,
      );

      emit(AccountUpdateSuccess(user: updatedUser));
    } on AuthException catch (error) {
      // عرض رسائل التحقق، مثل تكرار رقم الهاتف.
      emit(AccountFailure(message: error.message));
    } catch (_) {
      emit(
        const AccountFailure(
          message: 'Unable to update your account. Please try again.',
        ),
      );
    }
  }
}
