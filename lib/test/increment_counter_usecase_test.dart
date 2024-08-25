import 'package:flutter_test/flutter_test.dart';
import 'package:human_id/domain/usecases/increment_counter_usecases.dart';

void main() {
  test('should increment counter by 1', () {
    // Arrange
    final useCase = IncrementCounterUseCase();

    // Act
    final result = useCase.execute(0);

    // Assert
    expect(result, 1);
  });
}
