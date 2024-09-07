//lib/core/data/tenant_repository.dart
import 'package:human_id/core/domain/models/tenant.dart';

abstract class TenantRepository {
  Future<void> registerTenant(Tenant tenant);
  Future<Tenant?> getTenantById(String id);
  Future<void> removeTenant(String id);
}
