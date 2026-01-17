import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_event.dart';
import 'auth_repository.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
  }

  final AuthRepository _repository;

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _repository.login(
        email: event.email,
        password: event.password,
      );
      emit(const AuthSuccess());
    } catch (error) {
      emit(AuthFailure(_mapError(error)));
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _repository.register(
        name: event.name,
        email: event.email,
        password: event.password,
      );
      emit(const AuthSuccess());
    } catch (error) {
      emit(AuthFailure(_mapError(error)));
    }
  }

  String _mapError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Неверный формат email';
        case 'user-not-found':
          return 'Пользователь не найден';
        case 'wrong-password':
          return 'Неверный пароль';
        case 'email-already-in-use':
          return 'Email уже зарегистрирован';
        case 'weak-password':
          return 'Слишком слабый пароль';
        case 'missing-user':
          return 'Не удалось создать пользователя';
        default:
          return error.message ?? 'Ошибка авторизации';
      }
    }
    return 'Ошибка авторизации';
  }
}
