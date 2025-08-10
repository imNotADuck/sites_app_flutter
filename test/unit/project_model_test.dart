import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_demo/shared/models/project.dart';

void main() {
  group('Project Model Tests', () {
    test('should create Project from JSON', () {
      // Arrange
      final json = {
        'id': 'test-id',
        'title': 'Test Project',
        'subtitle': 'Test Subtitle',
        'image_url': 'https://example.com/image.jpg',
        'workspace_id': 'workspace-1',
        'created_at': '2024-01-15T10:30:00Z',
        'updated_at': '2024-01-15T10:30:00Z',
        'is_favorite': true,
        'metadata': {'key': 'value'},
      };

      // Act
      final project = Project.fromJson(json);

      // Assert
      expect(project.id, 'test-id');
      expect(project.title, 'Test Project');
      expect(project.subtitle, 'Test Subtitle');
      expect(project.imageUrl, 'https://example.com/image.jpg');
      expect(project.workspaceId, 'workspace-1');
      expect(project.isFavorite, true);
      expect(project.metadata, {'key': 'value'});
    });

    test('should convert Project to JSON', () {
      // Arrange
      final project = Project(
        id: 'test-id',
        title: 'Test Project',
        subtitle: 'Test Subtitle',
        imageUrl: 'https://example.com/image.jpg',
        workspaceId: 'workspace-1',
        createdAt: DateTime.parse('2024-01-15T10:30:00Z'),
        updatedAt: DateTime.parse('2024-01-15T10:30:00Z'),
        isFavorite: true,
        metadata: {'key': 'value'},
      );

      // Act
      final json = project.toJson();

      // Assert
      expect(json['id'], 'test-id');
      expect(json['title'], 'Test Project');
      expect(json['subtitle'], 'Test Subtitle');
      expect(json['image_url'], 'https://example.com/image.jpg');
      expect(json['workspace_id'], 'workspace-1');
      expect(json['is_favorite'], true);
      expect(json['metadata'], {'key': 'value'});
    });

    test('should create Project from Firestore document', () {
      // Arrange
      final data = {
        'title': 'Test Project',
        'subtitle': 'Test Subtitle',
        'imageUrl': 'https://example.com/image.jpg',
        'workspaceId': 'workspace-1',
        'createdAt': Timestamp.fromDate(DateTime.parse('2024-01-15T10:30:00Z')),
        'updatedAt': Timestamp.fromDate(DateTime.parse('2024-01-15T10:30:00Z')),
        'isFavorite': true,
        'metadata': {'key': 'value'},
      };

      // Act
      final project = Project.fromFirestore('test-id', data);

      // Assert
      expect(project.id, 'test-id');
      expect(project.title, 'Test Project');
      expect(project.subtitle, 'Test Subtitle');
      expect(project.imageUrl, 'https://example.com/image.jpg');
      expect(project.workspaceId, 'workspace-1');
      expect(project.isFavorite, true);
      expect(project.metadata, {'key': 'value'});
    });

    test('should convert Project to Firestore document', () {
      // Arrange
      final project = Project(
        id: 'test-id',
        title: 'Test Project',
        subtitle: 'Test Subtitle',
        imageUrl: 'https://example.com/image.jpg',
        workspaceId: 'workspace-1',
        createdAt: DateTime.parse('2024-01-15T10:30:00Z'),
        updatedAt: DateTime.parse('2024-01-15T10:30:00Z'),
        isFavorite: true,
        metadata: {'key': 'value'},
      );

      // Act
      final firestoreData = project.toFirestore();

      // Assert
      expect(firestoreData['title'], 'Test Project');
      expect(firestoreData['subtitle'], 'Test Subtitle');
      expect(firestoreData['imageUrl'], 'https://example.com/image.jpg');
      expect(firestoreData['workspaceId'], 'workspace-1');
      expect(firestoreData['isFavorite'], true);
      expect(firestoreData['metadata'], {'key': 'value'});
      expect(firestoreData['createdAt'], isA<DateTime>());
      expect(firestoreData['updatedAt'], isA<DateTime>());
    });

    test('should create copy of Project with updated fields', () {
      // Arrange
      final originalProject = Project(
        id: 'test-id',
        title: 'Original Title',
        subtitle: 'Original Subtitle',
        imageUrl: 'https://example.com/original.jpg',
        workspaceId: 'workspace-1',
        createdAt: DateTime.parse('2024-01-15T10:30:00Z'),
        updatedAt: DateTime.parse('2024-01-15T10:30:00Z'),
        isFavorite: false,
        metadata: {},
      );

      // Act
      final updatedProject = originalProject.copyWith(
        title: 'Updated Title',
        isFavorite: true,
      );

      // Assert
      expect(updatedProject.id, 'test-id');
      expect(updatedProject.title, 'Updated Title');
      expect(updatedProject.subtitle, 'Original Subtitle'); // Unchanged
      expect(
        updatedProject.imageUrl,
        'https://example.com/original.jpg',
      ); // Unchanged
      expect(updatedProject.isFavorite, true);
      expect(updatedProject.metadata, {}); // Unchanged
    });

    test('should handle empty metadata in Firestore document', () {
      // Arrange
      final data = {
        'title': 'Test Project',
        'subtitle': 'Test Subtitle',
        'imageUrl': 'https://example.com/image.jpg',
        'workspaceId': 'workspace-1',
        'createdAt': Timestamp.fromDate(DateTime.parse('2024-01-15T10:30:00Z')),
        'updatedAt': Timestamp.fromDate(DateTime.parse('2024-01-15T10:30:00Z')),
        'isFavorite': true,
        'metadata': [], // Empty list instead of map
      };

      // Act
      final project = Project.fromFirestore('test-id', data);

      // Assert
      expect(project.metadata, {}); // Should convert to empty map
    });
  });
}
