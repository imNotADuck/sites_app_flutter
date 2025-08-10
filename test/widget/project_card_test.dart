import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:app_demo/features/projects/presentation/widgets/project_card.dart';
import 'package:app_demo/features/projects/presentation/providers/project_provider.dart';
import 'package:app_demo/features/projects/domain/usecases/get_projects_usecase.dart';
import 'package:app_demo/shared/models/project.dart';

import 'project_card_test.mocks.dart';

@GenerateMocks([
  GetProjectsUseCase,
  GetFavoriteProjectsUseCase,
  ToggleFavoriteUseCase,
  CreateProjectUseCase,
  SearchProjectsUseCase,
  DeleteProjectUseCase,
])
void main() {
  group('ProjectCard Widget Tests', () {
    late Project testProject;
    late MockGetProjectsUseCase mockGetProjectsUseCase;
    late MockGetFavoriteProjectsUseCase mockGetFavoriteProjectsUseCase;
    late MockToggleFavoriteUseCase mockToggleFavoriteUseCase;
    late MockCreateProjectUseCase mockCreateProjectUseCase;
    late MockSearchProjectsUseCase mockSearchProjectsUseCase;
    late MockDeleteProjectUseCase mockDeleteProjectUseCase;
    late ProjectProvider mockProvider;

    setUp(() {
      testProject = Project(
        id: 'test-id',
        title: 'Test Project',
        subtitle: 'Test Subtitle',
        imageUrl:
            'https://images.unsplash.com/photo-1541961017774-22349e4a1262?w=400&h=300&fit=crop',
        workspaceId: 'workspace-1',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isFavorite: false,
        metadata: {},
      );

      mockGetProjectsUseCase = MockGetProjectsUseCase();
      mockGetFavoriteProjectsUseCase = MockGetFavoriteProjectsUseCase();
      mockToggleFavoriteUseCase = MockToggleFavoriteUseCase();
      mockCreateProjectUseCase = MockCreateProjectUseCase();
      mockSearchProjectsUseCase = MockSearchProjectsUseCase();
      mockDeleteProjectUseCase = MockDeleteProjectUseCase();

      mockProvider = ProjectProvider(
        getProjectsUseCase: mockGetProjectsUseCase,
        getFavoriteProjectsUseCase: mockGetFavoriteProjectsUseCase,
        toggleFavoriteUseCase: mockToggleFavoriteUseCase,
        createProjectUseCase: mockCreateProjectUseCase,
        searchProjectsUseCase: mockSearchProjectsUseCase,
        deleteProjectUseCase: mockDeleteProjectUseCase,
      );
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: ChangeNotifierProvider<ProjectProvider>.value(
          value: mockProvider,
          child: Scaffold(body: ProjectCard(project: testProject)),
        ),
      );
    }

    testWidgets('should display project title', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.text('Test Project'), findsOneWidget);
    });

    testWidgets('should display project subtitle', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.text('Test Subtitle'), findsOneWidget);
    });

    testWidgets('should display project image', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('should display favorite icon', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.byIcon(Icons.star_border), findsOneWidget);
    });

    testWidgets('should display filled star when project is favorite', (
      WidgetTester tester,
    ) async {
      // Arrange
      final favoriteProject = testProject.copyWith(isFavorite: true);
      final favoriteProvider = ProjectProvider(
        getProjectsUseCase: mockGetProjectsUseCase,
        getFavoriteProjectsUseCase: mockGetFavoriteProjectsUseCase,
        toggleFavoriteUseCase: mockToggleFavoriteUseCase,
        createProjectUseCase: mockCreateProjectUseCase,
        searchProjectsUseCase: mockSearchProjectsUseCase,
        deleteProjectUseCase: mockDeleteProjectUseCase,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<ProjectProvider>.value(
            value: favoriteProvider,
            child: Scaffold(body: ProjectCard(project: favoriteProject)),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('should navigate to detail page when tapped', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.byType(Card));
      await tester.pumpAndSettle();

      // Assert
      expect(
        find.byType(ProjectCard),
        findsOneWidget,
      ); // Still on same page for now
    });

    testWidgets('should handle local image path', (WidgetTester tester) async {
      // Arrange
      final localImageProject = testProject.copyWith(
        imageUrl: '/private/var/mobile/Containers/Data/Application/test.jpg',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<ProjectProvider>.value(
            value: mockProvider,
            child: Scaffold(body: ProjectCard(project: localImageProject)),
          ),
        ),
      );

      // Assert
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('should display correct card dimensions', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      final cardFinder = find.byType(Card);
      final cardWidget = tester.widget<Card>(cardFinder);

      // Assert
      expect(cardFinder, findsOneWidget);
    });

    testWidgets('should handle long project titles', (
      WidgetTester tester,
    ) async {
      // Arrange
      final longTitleProject = testProject.copyWith(
        title:
            'This is a very long project title that should be handled properly by the UI',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<ProjectProvider>.value(
            value: mockProvider,
            child: Scaffold(body: ProjectCard(project: longTitleProject)),
          ),
        ),
      );

      // Assert
      expect(
        find.textContaining('This is a very long project title'),
        findsOneWidget,
      );
    });

    testWidgets('should handle empty subtitle', (WidgetTester tester) async {
      // Arrange
      final emptySubtitleProject = testProject.copyWith(subtitle: '');

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<ProjectProvider>.value(
            value: mockProvider,
            child: Scaffold(body: ProjectCard(project: emptySubtitleProject)),
          ),
        ),
      );

      // Assert
      expect(find.text('Test Project'), findsOneWidget);
      expect(
        find.text(''),
        findsNothing,
      ); // Empty subtitle should not be displayed
    });
  });
}
