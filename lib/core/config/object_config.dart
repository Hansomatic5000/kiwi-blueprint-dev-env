// lib/core/config/object_config.dart

import '../domain/attribute.dart';
import '../domain/relation.dart';
// import '../domain/rule.dart';

class ObjectConfig {
  final String type;
  final List<ObjectAttribute> attributes;
  final List<ObjectRelation> relations;
  final List<dynamic> rules;

  ObjectConfig({
    required this.type,
    required this.attributes,
    this.relations = const [],
    this.rules = const [],
  });
}
