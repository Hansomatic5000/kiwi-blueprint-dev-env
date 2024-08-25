import 'package:flutter_bloc/flutter_bloc.dart';

// Authentication Events
abstract class AuthenticationEvent {}

class LoginEmailChanged extends AuthenticationEvent {
  final String email;
  LoginEmailChanged(this.email);
}

class LoginPasswordChanged extends AuthenticationEvent {
  final String password;
  LoginPasswordChanged(this.password);
}

class LoginSubmitted extends AuthenticationEvent {}

class RegisterNameChanged extends AuthenticationEvent {
  final String fullName;
  RegisterNameChanged(this.fullName);
}

class RegisterEmailChanged extends AuthenticationEvent {
  final String email;
  RegisterEmailChanged(this.email);
}

class RegisterPasswordChanged extends AuthenticationEvent {
  final String password;
  RegisterPasswordChanged(this.password);
}

class RegisterSubmitted extends AuthenticationEvent {}

// Authentication States
abstract class AuthenticationState {}

class AuthenticationInitial extends AuthenticationState {}

class AuthenticationLoading extends AuthenticationState {}

class AuthenticationSuccess extends AuthenticationState {}

class AuthenticationFailure extends AuthenticationState {
  final String error;
  AuthenticationFailure(this.error);
}

class AuthenticationValid extends AuthenticationState {}

// AuthenticationBloc
class AuthenticationBloc extends Bloc<AuthenticationEvent, AuthenticationState> {
  String fullName = '';
  String email = '';
  String password = '';

  AuthenticationBloc() : super(AuthenticationInitial()) {
    on<LoginEmailChanged>((event, emit) {
      email = event.email;
      emit(_validateFields());
    });
    on<LoginPasswordChanged>((event, emit) {
      password = event.password;
      emit(_validateFields());
    });
    on<LoginSubmitted>((event, emit) async {
      emit(AuthenticationLoading());
      try {
        // Implementiere hier die Logik zur Authentifizierung
        emit(AuthenticationSuccess());
      } catch (error) {
        emit(AuthenticationFailure(error.toString()));
      }
    });
    on<RegisterNameChanged>((event, emit) {
      fullName = event.fullName;
      emit(_validateFields());
    });
    on<RegisterEmailChanged>((event, emit) {
      email = event.email;
      emit(_validateFields());
    });
    on<RegisterPasswordChanged>((event, emit) {
      password = event.password;
      emit(_validateFields());
    });
    on<RegisterSubmitted>((event, emit) async {
      emit(AuthenticationLoading());
      try {
        // Implementiere hier die Registrierungslogik
        emit(AuthenticationSuccess());
      } catch (error) {
        emit(AuthenticationFailure(error.toString()));
      }
    });
  }

  AuthenticationState _validateFields() {
    if (email.isNotEmpty && password.isNotEmpty && fullName.isNotEmpty) {
      return AuthenticationValid();
    } else {
      return AuthenticationInitial();
    }
  }
}
