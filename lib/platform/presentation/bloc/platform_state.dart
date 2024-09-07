//lib/platform/presentation/bloc/platform_state.dart

import 'package:equatable/equatable.dart';
import 'package:human_id/platform/domain/platform.dart';

abstract class PlatformState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PlatformLoading extends PlatformState {}

class PlatformLoaded extends PlatformState {
  final Platform platform;

  PlatformLoaded(this.platform);

  @override
  List<Object?> get props => [platform];
}

class PlatformError extends PlatformState {
  final String message;

  PlatformError({required this.message}); // Korrekt benannte Parameter

  @override
  List<Object?> get props => [message];
}
