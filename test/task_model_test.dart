import 'package:flutter_test/flutter_test.dart';
import 'package:mini_taskhub/dashboard/task_model.dart';

void main() {
  group('Task Model Tests', () {
    test('Task fromJson should create correct Task object', () {
      // Arrange
      final json = {
        'id': 'test-id-123',
        'title': 'Test Task',
        'is_completed': true,
      };

      // Act
      final task = Task.fromJson(json);

      // Assert
      expect(task.id, 'test-id-123');
      expect(task.title, 'Test Task');
      expect(task.isCompleted, true);
    });

    test('Task fromJson should handle missing is_completed field', () {
      // Arrange
      final json = {
        'id': 'test-id-456',
        'title': 'Test Task 2',
      };

      // Act
      final task = Task.fromJson(json);

      // Assert
      expect(task.id, 'test-id-456');
      expect(task.title, 'Test Task 2');
      expect(task.isCompleted, false); // Default value
    });

    test('Task toJson should return correct JSON map', () {
      // Arrange
      final task = Task(
        id: 'test-id-789',
        title: 'Test Task 3',
        isCompleted: false,
      );

      // Act
      final json = task.toJson();

      // Assert
      expect(json['id'], 'test-id-789');
      expect(json['title'], 'Test Task 3');
      expect(json['is_completed'], false);
    });

    test('Task fromJson/toJson should be reversible', () {
      // Arrange
      final originalTask = Task(
        id: 'test-id-reversible',
        title: 'Reversible Task',
        isCompleted: true,
      );

      // Act
      final json = originalTask.toJson();
      final recreatedTask = Task.fromJson(json);

      // Assert
      expect(recreatedTask.id, originalTask.id);
      expect(recreatedTask.title, originalTask.title);
      expect(recreatedTask.isCompleted, originalTask.isCompleted);
    });
  });
}
