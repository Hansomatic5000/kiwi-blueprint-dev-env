import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Login Events
abstract class LoginEvent {}

class LoginEmailChanged extends LoginEvent {
  final String email;
  LoginEmailChanged(this.email);
}

class LoginPasswordChanged extends LoginEvent {
  final String password;
  LoginPasswordChanged(this.password);
}

class LoginSubmitted extends LoginEvent {}

// Login States
abstract class LoginState {}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {}

class LoginFailure extends LoginState {
  final String error;
  LoginFailure(this.error);
}

class LoginValid extends LoginState {}

// LoginBloc
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  String email = '';
  String password = '';

  LoginBloc() : super(LoginInitial()) {
    on<LoginEmailChanged>((event, emit) {
      email = event.email;
      emit(_validateFields());
    });

    on<LoginPasswordChanged>((event, emit) {
      password = event.password;
      emit(_validateFields());
    });

    on<LoginSubmitted>((event, emit) async {
      emit(LoginLoading());
      try {
        // Firebase Anmeldung
        UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        emit(LoginSuccess());
      } catch (error) {
        emit(LoginFailure(error.toString()));
      }
    });
  }

  LoginState _validateFields() {
    if (email.isNotEmpty && password.isNotEmpty) {
      return LoginValid();
    } else {
      return LoginInitial();
    }
  }
}
