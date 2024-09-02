// lib/core/domain/attribute.dart

class ObjectAttribute {
  final String name;
  final String dataType;
  final bool isRequired;
  final dynamic defaultValue;

  ObjectAttribute({
    required this.name,
    required this.dataType,
    this.isRequired = false,
    this.defaultValue,
  });
}
