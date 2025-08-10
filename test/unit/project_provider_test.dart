import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:app_demo/features/projects/domain/usecases/get_projects_usecase.dart';
import 'package:app_demo/features/projects/presentation/providers/project_provider.dart';
import 'package:app_demo/shared/models/project.dart';

import 'project_provider_test.mocks.dart';

@GenerateMocks([
  GetProjectsUseCase,
  GetFavoriteProjectsUseCase,
  ToggleFavoriteUseCase,
  CreateProjectUseCase,
  SearchProjectsUseCase,
  DeleteProjectUseCase,
])
void main() {
  group('ProjectProvider Tests', () {
    late ProjectProvider provider;
    late MockGetProjectsUseCase mockGetProjectsUseCase;
    late MockGetFavoriteProjectsUseCase mockGetFavoriteProjectsUseCase;
    late MockToggleFavoriteUseCase mockToggleFavoriteUseCase;
    late MockCreateProjectUseCase mockCreateProjectUseCase;
    late MockSearchProjectsUseCase mockSearchProjectsUseCase;
    late MockDeleteProjectUseCase mockDeleteProjectUseCase;

    final testProjects = [
      Project(
        id: '1',
        title: 'Test Project 1',
        subtitle: 'Test Subtitle 1',
        imageUrl: 'https://example.com/image1.jpg',
        workspaceId: 'workspace-1',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isFavorite: true,
        metadata: {},
      ),
      Project(
        id: '2',
        title: 'Test Project 2',
        subtitle: 'Test Subtitle 2',
        imageUrl: 'https://example.com/image2.jpg',
        workspaceId: 'workspace-1',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isFavorite: false,
        metadata: {},
      ),
    ];

    setUp(() {
      mockGetProjectsUseCase = MockGetProjectsUseCase();
      mockGetFavoriteProjectsUseCase = MockGetFavoriteProjectsUseCase();
      mockToggleFavoriteUseCase = MockToggleFavoriteUseCase();
      mockCreateProjectUseCase = MockCreateProjectUseCase();
      mockSearchProjectsUseCase = MockSearchProjectsUseCase();
      mockDeleteProjectUseCase = MockDeleteProjectUseCase();

      provider = ProjectProvider(
        getProjectsUseCase: mockGetProjectsUseCase,
        getFavoriteProjectsUseCase: mockGetFavoriteProjectsUseCase,
        toggleFavoriteUseCase: mockToggleFavoriteUseCase,
        createProjectUseCase: mockCreateProjectUseCase,
        searchProjectsUseCase: mockSearchProjectsUseCase,
        deleteProjectUseCase: mockDeleteProjectUseCase,
      );
    });

    group('loadProjects', () {
      test('should load projects successfully', () async {
        // Arrange
        when(mockGetProjectsUseCase()).thenAnswer((_) async => testProjects);
        when(
          mockGetFavoriteProjectsUseCase(),
        ).thenAnswer((_) async => [testProjects[0]]);

        // Act
        await provider.loadProjects();

        // Assert
        expect(provider.state, ProjectState.loaded);
        expect(provider.projects, testProjects);
        expect(provider.favoriteProjects, [testProjects[0]]);
        expect(provider.errorMessage, isNull);
      });

      test('should handle error when loading projects fails', () async {
        // Arrange
        when(
          mockGetProjectsUseCase(),
        ).thenThrow(Exception('Failed to load projects'));

        // Act
        await provider.loadProjects();

        // Assert
        expect(provider.state, ProjectState.error);
        expect(provider.errorMessage, contains('Failed to load projects'));
        expect(provider.projects, isEmpty);
      });
    });

    group('toggleFavorite', () {
      test('should toggle favorite status successfully', () async {
        // Arrange
        when(mockGetProjectsUseCase()).thenAnswer((_) async => testProjects);
        when(
          mockGetFavoriteProjectsUseCase(),
        ).thenAnswer((_) async => [testProjects[0]]);

        final updatedProject = testProjects[1].copyWith(isFavorite: true);
        when(
          mockToggleFavoriteUseCase('2'),
        ).thenAnswer((_) async => updatedProject);

        // Load projects first
        await provider.loadProjects();

        // Act
        await provider.toggleFavorite('2');

        // Assert
        expect(provider.projects[1].isFavorite, true);
        expect(provider.favoriteProjects.length, 2);
        expect(provider.favoriteProjects.any((p) => p.id == '2'), true);
      });

      test('should handle project not found', () async {
        // Arrange
        when(mockGetProjectsUseCase()).thenAnswer((_) async => testProjects);
        when(
          mockGetFavoriteProjectsUseCase(),
        ).thenAnswer((_) async => [testProjects[0]]);

        // Load projects first
        await provider.loadProjects();

        // Act
        await provider.toggleFavorite('non-existent-id');

        // Assert
        expect(provider.projects, testProjects); // Should remain unchanged
        expect(provider.favoriteProjects, [testProjects[0]]);
      });
    });

    group('createProject', () {
      test('should create project successfully', () async {
        // Arrange
        final newProject = Project(
          id: '',
          title: 'New Project',
          subtitle: 'New Subtitle',
          imageUrl: 'https://example.com/new-image.jpg',
          workspaceId: 'workspace-1',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isFavorite: false,
          metadata: {},
        );

        final createdProject = newProject.copyWith(id: 'new-id');
        when(
          mockCreateProjectUseCase(newProject),
        ).thenAnswer((_) async => createdProject);

        // Act
        await provider.createProject(newProject);

        // Assert
        expect(provider.projects.contains(createdProject), true);
        expect(provider.projects.length, 1);
      });
    });

    group('deleteProject', () {
      test('should delete project successfully', () async {
        // Arrange
        when(mockGetProjectsUseCase()).thenAnswer((_) async => testProjects);
        when(
          mockGetFavoriteProjectsUseCase(),
        ).thenAnswer((_) async => [testProjects[0]]);

        when(mockDeleteProjectUseCase('1')).thenAnswer((_) async {});

        // Load projects first
        await provider.loadProjects();

        // Act
        await provider.deleteProject('1');

        // Assert
        expect(provider.projects.length, 1);
        expect(provider.projects.contains(testProjects[0]), false);
        expect(provider.favoriteProjects, isEmpty);
      });
    });

    group('searchProjects', () {
      test('should search projects successfully', () async {
        // Arrange
        final searchResults = [testProjects[0]];
        when(
          mockSearchProjectsUseCase('Test'),
        ).thenAnswer((_) async => searchResults);

        // Act
        await provider.searchProjects('Test');

        // Assert
        expect(provider.isSearching, true);
        expect(provider.searchResults, searchResults);
      });

      test('should clear search when query is empty', () async {
        // Arrange
        final searchResults = [testProjects[0]];
        when(mockSearchProjectsUseCase('')).thenAnswer((_) async => []);

        // Act
        await provider.searchProjects('');

        // Assert
        expect(provider.isSearching, false);
        expect(provider.searchResults, isEmpty);
      });
    });

    group('clearSearch', () {
      test('should clear search results', () async {
        // Arrange
        final searchResults = [testProjects[0]];
        when(
          mockSearchProjectsUseCase('Test'),
        ).thenAnswer((_) async => searchResults);

        await provider.searchProjects('Test');
        expect(provider.isSearching, true);
        expect(provider.searchResults, searchResults);

        // Act
        provider.clearSearch();

        // Assert
        expect(provider.isSearching, false);
        expect(provider.searchResults, isEmpty);
      });
    });
  });
}
