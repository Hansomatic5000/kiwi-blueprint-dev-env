// lib/data/repositories/tenant_repository_impl.dart
import 'package:human_id/core/domain/models/tenant.dart';
import 'package:human_id/core/data/repositories/tenant_repository.dart';

class TenantRepositoryImpl implements TenantRepository {
  final List<Tenant> _tenants = [];

  @override
  Future<void> registerTenant(Tenant tenant) async {
    _tenants.add(tenant);
  }

  @override
  Future<Tenant?> getTenantById(String id) async {
    try {
      return _tenants.firstWhere(
            (tenant) => tenant.id == id,
      );
    } catch (e) {
      return null; // Return null if no tenant is found
    }
  }

  @override
  Future<void> removeTenant(String id) async {
    _tenants.removeWhere((tenant) => tenant.id == id);
  }
}
