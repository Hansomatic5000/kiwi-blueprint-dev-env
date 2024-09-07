//lib/core/data/tenant_repository.dart
import 'package:human_id/core/domain/tenant.dart';

abstract class TenantRepository {
  Future<void> registerTenant(Tenant tenant);
  Future<Tenant?> getTenantById(String id);
  Future<void> removeTenant(String id);
}
