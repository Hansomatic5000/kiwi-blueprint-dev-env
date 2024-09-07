//lib/core/presentation/bloc/tenant_state.dart

import 'package:equatable/equatable.dart';
import 'package:human_id/core/domain/models/tenant.dart';

abstract class TenantState extends Equatable {
  @override
  List<Object?> get props => [];
}

class TenantInitial extends TenantState {}

class TenantRegistered extends TenantState {
  final Tenant tenant;

  TenantRegistered({required this.tenant});

  @override
  List<Object?> get props => [tenant];
}

class TenantRemoved extends TenantState {
  final String tenantId;

  TenantRemoved({required this.tenantId});

  @override
  List<Object?> get props => [tenantId];
}

class TenantError extends TenantState {
  final String message;

  TenantError({required this.message});

  @override
  List<Object?> get props => [message];
}
