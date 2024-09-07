import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:human_id/core/domain/models/tenant.dart';
import 'package:human_id/core/data/repositories/tenant_repository.dart';
import 'tenant_event.dart';
import 'tenant_state.dart';

class TenantBloc extends Bloc<TenantEvent, TenantState> {
  final TenantRepository repository;

  TenantBloc({required this.repository}) : super(TenantInitial()) {
    on<RegisterTenantEvent>((event, emit) async {
      try {
        await repository.registerTenant(event.tenant);
        emit(TenantRegistered(tenant: event.tenant));
      } catch (e) {
        emit(TenantError(message: e.toString()));
      }
    });

    on<RemoveTenantEvent>((event, emit) async {
      try {
        await repository.removeTenant(event.tenantId);
        emit(TenantRemoved(tenantId: event.tenantId));
      } catch (e) {
        emit(TenantError(message: e.toString()));
      }
    });
  }
}
