import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/session_service.dart';
import '../models/auth_exception.dart';
import '../repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthRepository authRepository,
    required SessionService sessionService,
  }) : _authRepository = authRepository,
       _sessionService = sessionService,
       super(const AuthInitial()) {
    on<AuthSessionCheckRequested>(_onSessionCheckRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthUserUpdated>(_onUserUpdated);
  }

  final AuthRepository _authRepository;
  final SessionService _sessionService;

  // استعادة الجلسة عند تشغيل التطبيق.
  Future<void> _onSessionCheckRequested(
    AuthSessionCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading || state is AuthAuthenticated) {
      return;
    }

    emit(const AuthLoading());

    try {
      final userId = await _sessionService.getUserId();

      if (userId == null) {
        emit(const AuthInitial());
        return;
      }

      final user = await _authRepository.getUserById(userId);

      if (user == null) {
        await _sessionService.clearSession();
        emit(const AuthInitial());
        return;
      }

      emit(AuthAuthenticated(user: user));
    } catch (_) {
      emit(
        const AuthFailure(
          message: 'Unable to restore your session. Please try again.',
        ),
      );
    }
  }

  // إنشاء حساب بالإيميل وحفظ الجلسة.
  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading || state is AuthAuthenticated) {
      return;
    }

    emit(const AuthLoading());

    try {
      final user = await _authRepository.register(
        username: event.username,
        email: event.email,
        phone: event.phone,
        password: event.password,
        gender: event.gender,
      );

      try {
        await _sessionService.saveUserId(user.id);
      } catch (_) {
        // الحساب أُنشئ بالفعل، لكن حفظ الجلسة فشل.
        emit(
          const AuthFailure(
            message:
                'Your account was created, but your session '
                'could not be saved. Please log in.',
          ),
        );
        return;
      }

      emit(AuthAuthenticated(user: user));
    } on AuthException catch (error) {
      emit(AuthFailure(message: error.message));
    } catch (_) {
      emit(
        const AuthFailure(
          message: 'Unable to create your account. Please try again.',
        ),
      );
    }
  }

  // تسجيل الدخول بالإيميل وكلمة المرور.
  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading || state is AuthAuthenticated) {
      return;
    }

    emit(const AuthLoading());

    try {
      final user = await _authRepository.login(
        email: event.email,
        password: event.password,
      );

      await _sessionService.saveUserId(user.id);

      emit(AuthAuthenticated(user: user));
    } on AuthException catch (error) {
      emit(AuthFailure(message: error.message));
    } catch (_) {
      emit(
        const AuthFailure(
          message:
              'Unable to log in or save your session. '
              'Please try again.',
        ),
      );
    }
  }

  // حذف الجلسة دون حذف الحساب أو نتائجه.
  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final previousState = state;

    if (previousState is! AuthAuthenticated) {
      return;
    }

    emit(const AuthLoading());

    try {
      await _sessionService.clearSession();

      emit(const AuthInitial());
    } catch (_) {
      emit(const AuthFailure(message: 'Unable to log out. Please try again.'));

      // عدم اعتبار الخروج ناجحًا إذا لم تُحذف الجلسة.
      emit(previousState);
    }
  }

  // تحديث بيانات الحساب بعد حفظ التعديلات.
  void _onUserUpdated(AuthUserUpdated event, Emitter<AuthState> emit) {
    final currentState = state;

    if (currentState is! AuthAuthenticated) {
      return;
    }

    if (currentState.user.id != event.user.id) {
      return;
    }

    emit(AuthAuthenticated(user: event.user));
  }
}
