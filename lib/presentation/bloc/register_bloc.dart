import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Register Events
abstract class RegisterEvent {}

class RegisterNameChanged extends RegisterEvent {
  final String fullName;
  RegisterNameChanged(this.fullName);
}

class RegisterEmailChanged extends RegisterEvent {
  final String email;
  RegisterEmailChanged(this.email);
}

class RegisterPasswordChanged extends RegisterEvent {
  final String password;
  RegisterPasswordChanged(this.password);
}

class RegisterSubmitted extends RegisterEvent {}

// Register States
abstract class RegisterState {}

class RegisterInitial extends RegisterState {}

class RegisterLoading extends RegisterState {}

class RegisterSuccess extends RegisterState {}

class RegisterFailure extends RegisterState {
  final String error;
  RegisterFailure(this.error);
}

class RegisterValid extends RegisterState {}

// RegisterBloc
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  String fullName = '';
  String email = '';
  String password = '';

  RegisterBloc() : super(RegisterInitial()) {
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
      emit(RegisterLoading());
      try {
        // Firebase Registrierung
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        emit(RegisterSuccess());
      } catch (error) {
        emit(RegisterFailure(error.toString()));
      }
    });
  }

  RegisterState _validateFields() {
    if (fullName.isNotEmpty && email.isNotEmpty && password.isNotEmpty) {
      return RegisterValid();
    } else {
      return RegisterInitial();
    }
  }
}
