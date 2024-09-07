//lib/core/presentation/bloc/tenant_event.dart
import 'package:equatable/equatable.dart';
import 'package:human_id/core/domain/models/tenant.dart';

abstract class TenantEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class RegisterTenantEvent extends TenantEvent {
  final Tenant tenant;

  RegisterTenantEvent({required this.tenant});

  @override
  List<Object> get props => [tenant];
}

class RemoveTenantEvent extends TenantEvent {
  final String tenantId;

  RemoveTenantEvent({required this.tenantId});

  @override
  List<Object> get props => [tenantId];
}
