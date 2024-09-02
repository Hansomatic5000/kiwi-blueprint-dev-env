// lib/core/domain/rule.dart

class ObjectRule {
  final String ruleName;
  final String condition;
  final Function action;

  ObjectRule({
    required this.ruleName,
    required this.condition,
    required this.action,
  });
}
