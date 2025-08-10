import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_demo/features/projects/presentation/widgets/add_project_modal.dart';
import 'package:app_demo/shared/models/project.dart';

void main() {
  group('AddProjectModal Widget Tests', () {
    late Function(Project) mockOnProjectAdded;

    setUp(() {
      mockOnProjectAdded = (Project project) {};
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) =>
                      AddProjectModal(onProjectAdded: mockOnProjectAdded),
                );
              },
              child: const Text('Open Modal'),
            ),
          ),
        ),
      );
    }

    testWidgets('should display modal when opened', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Add New Project'), findsOneWidget);
      expect(find.byType(TextFormField), findsAtLeast(2));
    });

    testWidgets('should display image picker section', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Add Project Image'), findsOneWidget);
      expect(find.text('Choose Image'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);
    });

    testWidgets('should display form fields', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Project Name *'), findsOneWidget);
      expect(find.text('Subtitle'), findsOneWidget);
    });

    testWidgets('should show validation error for empty title', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Project'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Please enter a project name'), findsOneWidget);
    });

    testWidgets('should close modal when close button is tapped', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Add New Project'), findsNothing);
    });

    testWidgets(
      'should display image source dialog when choose image is tapped',
      (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(createTestWidget());

        // Act
        await tester.tap(find.text('Open Modal'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Choose Image'));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('Choose Image Source'), findsOneWidget);
        expect(find.text('Camera'), findsOneWidget);
        expect(find.text('Gallery'), findsOneWidget);
      },
    );

    testWidgets('should close image source dialog when camera is selected', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose Image'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Choose Image Source'), findsNothing);
    });

    testWidgets('should close image source dialog when gallery is selected', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose Image'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gallery'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Choose Image Source'), findsNothing);
    });

    testWidgets('should display loading state when saving', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      // Fill in required fields
      await tester.enterText(find.byType(TextFormField).first, 'Test Project');
      await tester.enterText(find.byType(TextFormField).last, 'Test Subtitle');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Project'));
      await tester.pump(); // Don't settle to see loading state

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should handle form input correctly', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'My Test Project',
      );
      await tester.enterText(
        find.byType(TextFormField).last,
        'My Test Subtitle',
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('My Test Project'), findsOneWidget);
      expect(find.text('My Test Subtitle'), findsOneWidget);
    });

    testWidgets('should display proper modal styling', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act
      await tester.tap(find.text('Open Modal'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(Container), findsWidgets);
      expect(find.byType(Column), findsWidgets);
      expect(find.byType(Row), findsWidgets);
    });
  });
}
