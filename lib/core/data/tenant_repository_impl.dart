//lib/core/data/tenant_repository_impl.dart
import 'repositories/tenant_repository.dart';
import '../domain/models/tenant.dart';

class TenantRepositoryImpl extends TenantRepository {
  final List<Tenant> _tenants = [];

  @override
  Future<void> registerTenant(Tenant tenant) async {
    _tenants.add(tenant);
  }

  @override
  Future<Tenant?> getTenantById(String id) async {
    try {
      return _tenants.firstWhere((tenant) => tenant.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> removeTenant(String id) async {
    _tenants.removeWhere((tenant) => tenant.id == id);
  }
}
