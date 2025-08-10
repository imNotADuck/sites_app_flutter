import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app_demo/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Polaris Clone App Integration Tests', () {
    testWidgets('should display project list on app start', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.text('Projects'), findsOneWidget);
    });

    testWidgets('should display add project button', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('should open add project modal when FAB is tapped', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Add New Project'), findsOneWidget);
      expect(
        find.byType(TextFormField),
        findsAtLeast(2),
      ); // Title and subtitle fields
    });

    testWidgets('should display image picker in add project modal', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Add Project Image'), findsOneWidget);
      expect(find.text('Choose Image'), findsOneWidget);
    });

    testWidgets('should show image source dialog when choose image is tapped', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose Image'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Choose Image Source'), findsOneWidget);
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text('Gallery'), findsOneWidget);
    });

    testWidgets('should validate required fields in add project form', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Please enter a project name'), findsOneWidget);
    });

    testWidgets('should create project with valid data', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Fill in project details
      await tester.enterText(find.byType(TextFormField).first, 'Test Project');
      await tester.enterText(find.byType(TextFormField).last, 'Test Subtitle');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Project added successfully!'), findsOneWidget);
    });

    testWidgets('should display favorites section', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Favorites'), findsOneWidget);
    });

    testWidgets('should display all projects section', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('All Projects'), findsOneWidget);
    });

    testWidgets('should handle swipe to delete gesture', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Look for project cards
      final projectCards = find.byType(Card);
      if (projectCards.evaluate().isNotEmpty) {
        // Act
        await tester.drag(projectCards.first, const Offset(-300, 0));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('Delete Project'), findsOneWidget);
      }
    });

    testWidgets('should display search functionality', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Assert
      expect(
        find.byType(TextField),
        findsAtLeast(1),
      ); // Search field should be present
    });

    testWidgets('should handle app navigation', (WidgetTester tester) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Act - Navigate through different sections
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Add New Project'), findsNothing);
    });

    testWidgets('should display proper app theme and styling', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(Scaffold), findsAtLeast(1));
    });

    testWidgets('should handle long press on favorite items', (
      WidgetTester tester,
    ) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      // Look for favorite project cards
      final favoriteCards = find.byType(Card);
      if (favoriteCards.evaluate().isNotEmpty) {
        // Act
        await tester.longPress(favoriteCards.first);
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('Delete Project'), findsOneWidget);
      }
    });
  });
}
