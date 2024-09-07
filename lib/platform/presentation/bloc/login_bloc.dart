//lib/platform/presentation/bloc/login_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:human_id/platform/data/authentication_repository.dart';

// Login Events
abstract class LoginEvent {}

class LoginButtonPressed extends LoginEvent {
  final String email;
  final String password;

  LoginButtonPressed({required this.email, required this.password});
}

// Login States
abstract class LoginState {}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {
  final User user;
  LoginSuccess({required this.user});
}

class LoginFailure extends LoginState {
  final String error;
  LoginFailure({required this.error});
}

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthenticationRepository authenticationRepository;

  LoginBloc({required this.authenticationRepository}) : super(LoginInitial()) {
    // Verwende 'on<LoginButtonPressed>', um das Event zu registrieren
    on<LoginButtonPressed>((event, emit) async {
      emit(LoginLoading());

      try {
        User? user = await authenticationRepository.signInWithEmailAndPassword(
          event.email,
          event.password,
        );

        if (user != null) {
          emit(LoginSuccess(user: user));
        }
      } catch (e) {
        emit(LoginFailure(error: e.toString()));
      }
    });
  }

  // Entferne diese Methode, da 'add' direkt verwendet wird
  Future<void> loginUser(String email, String password) async {
    add(LoginButtonPressed(email: email, password: password));
  }
}
