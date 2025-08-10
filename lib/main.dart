import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'features/projects/data/datasources/project_adaptive_data_source.dart';
import 'features/projects/data/datasources/project_firebase_data_source.dart';
import 'features/projects/data/repositories/project_firebase_repository_impl.dart';
import 'features/projects/data/datasources/add_sample_data.dart';
import 'features/projects/domain/usecases/get_projects_usecase.dart';
import 'features/projects/presentation/providers/project_provider.dart';
import 'features/projects/presentation/pages/project_list_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set status bar style for the entire app
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF0F172A), // Match the navigation bar color
      statusBarIconBrightness: Brightness.light, // White status bar icons
      statusBarBrightness: Brightness.dark, // Dark status bar for iOS
    ),
  );

  // Initialize Firebase with error handling
  try {
    await Firebase.initializeApp();
    print('Firebase initialized successfully');

    // Test Firebase connection
    final firestore = FirebaseFirestore.instance;
    print('Firestore instance created successfully');

    // Uncomment the next line to add sample data (run once, then comment out)
    // await SampleDataAdder.addSampleProjects();
  } catch (e) {
    print('Firebase initialization failed: $e');
    // Continue without Firebase for now
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(AppConstants.primaryColorHex),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: ChangeNotifierProvider(
        create: (context) {
          // Setup adaptive data source (Firebase if available, mock if not)
          final apiClient = ApiClient();
          final projectAdaptiveDataSource = ProjectAdaptiveDataSource(
            apiClient,
          );
          final projectRepository = ProjectFirebaseRepositoryImpl(
            ProjectFirebaseDataSource(),
          );

          // Create use cases
          final getProjectsUseCase = GetProjectsUseCase(projectRepository);
          final getFavoriteProjectsUseCase = GetFavoriteProjectsUseCase(
            projectRepository,
          );
          final toggleFavoriteUseCase = ToggleFavoriteUseCase(
            projectRepository,
          );
          final createProjectUseCase = CreateProjectUseCase(projectRepository);
          final searchProjectsUseCase = SearchProjectsUseCase(
            projectRepository,
          );
          final deleteProjectUseCase = DeleteProjectUseCase(projectRepository);

          // Return provider
          return ProjectProvider(
            getProjectsUseCase: getProjectsUseCase,
            getFavoriteProjectsUseCase: getFavoriteProjectsUseCase,
            toggleFavoriteUseCase: toggleFavoriteUseCase,
            createProjectUseCase: createProjectUseCase,
            searchProjectsUseCase: searchProjectsUseCase,
            deleteProjectUseCase: deleteProjectUseCase,
          );
        },
        child: const ProjectListPage(),
      ),
    );
  }
}
