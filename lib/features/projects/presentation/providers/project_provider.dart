import 'package:flutter/foundation.dart';
import '../../../../shared/models/project.dart';
import '../../domain/usecases/get_projects_usecase.dart';

enum ProjectState { initial, loading, loaded, error }

class ProjectProvider with ChangeNotifier {
  final GetProjectsUseCase getProjectsUseCase;
  final GetFavoriteProjectsUseCase getFavoriteProjectsUseCase;
  final ToggleFavoriteUseCase toggleFavoriteUseCase;
  final CreateProjectUseCase createProjectUseCase;
  final SearchProjectsUseCase searchProjectsUseCase;
  final DeleteProjectUseCase deleteProjectUseCase;

  ProjectProvider({
    required this.getProjectsUseCase,
    required this.getFavoriteProjectsUseCase,
    required this.toggleFavoriteUseCase,
    required this.createProjectUseCase,
    required this.searchProjectsUseCase,
    required this.deleteProjectUseCase,
  });

  // State
  ProjectState _state = ProjectState.initial;
  List<Project> _projects = [];
  List<Project> _favoriteProjects = [];
  List<Project> _searchResults = [];
  String? _errorMessage;
  bool _isSearching = false;

  // Getters
  ProjectState get state => _state;
  List<Project> get projects => _projects;
  List<Project> get favoriteProjects => _favoriteProjects;
  List<Project> get searchResults => _searchResults;
  String? get errorMessage => _errorMessage;
  bool get isSearching => _isSearching;

  // Load all projects
  Future<void> loadProjects() async {
    _setState(ProjectState.loading);
    try {
      _projects = await getProjectsUseCase();
      _favoriteProjects = await getFavoriteProjectsUseCase();
      _setState(ProjectState.loaded);
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Toggle favorite with optimistic updates
  Future<void> toggleFavorite(String projectId) async {
    print('Toggling favorite for project: $projectId'); // Debug

    // Find the project
    final projectIndex = _projects.indexWhere((p) => p.id == projectId);
    if (projectIndex == -1) {
      print('Project not found: $projectId'); // Debug
      return;
    }

    final project = _projects[projectIndex];
    final newFavoriteState = !project.isFavorite;

    print(
      'Project: ${project.title}, Current favorite: ${project.isFavorite}, New state: $newFavoriteState',
    ); // Debug

    // Optimistic update - immediately update UI
    final updatedProject = project.copyWith(isFavorite: newFavoriteState);
    _projects[projectIndex] = updatedProject;

    // Update favorites list immediately
    if (newFavoriteState) {
      if (!_favoriteProjects.any((p) => p.id == projectId)) {
        _favoriteProjects.add(updatedProject);
      }
    } else {
      _favoriteProjects.removeWhere((p) => p.id == projectId);
    }

    // Notify listeners immediately for instant UI feedback
    print('Notifying listeners...'); // Debug
    notifyListeners();
    print('Listeners notified'); // Debug

    print('Updated projects list length: ${_projects.length}'); // Debug
    print(
      'Updated favorites list length: ${_favoriteProjects.length}',
    ); // Debug

    // Sync with Firebase backend (silently)
    try {
      print('Firebase: Starting sync for project $projectId');
      final updatedProject = await toggleFavoriteUseCase(projectId);
      print(
        'Firebase: Successfully synced favorite status for project $projectId',
      );
      print(
        'Firebase: Updated project favorite status: ${updatedProject.isFavorite}',
      );
    } catch (e) {
      print('Firebase: Failed to sync favorite status: $e');
      print('Firebase: Error type: ${e.runtimeType}');
      // If backend fails, revert the optimistic update
      _projects[projectIndex] = project;
      if (newFavoriteState) {
        _favoriteProjects.removeWhere((p) => p.id == projectId);
      } else {
        if (!_favoriteProjects.any((p) => p.id == projectId)) {
          _favoriteProjects.add(project);
        }
      }
      notifyListeners();
      _setError('Failed to sync favorite status: $e');
    }
  }

  // Create new project
  Future<void> createProject(Project project) async {
    try {
      print('Provider: Creating new project: ${project.title}');
      final newProject = await createProjectUseCase(project);
      print('Provider: Project created successfully with ID: ${newProject.id}');

      // Add to the beginning of the list
      _projects.insert(0, newProject);

      // If it's a favorite, add to favorites list
      if (newProject.isFavorite) {
        _favoriteProjects.insert(0, newProject);
      }

      notifyListeners();
      print('Provider: Project added to UI successfully');
    } catch (e) {
      print('Provider: Error creating project: $e');
      _setError(e.toString());
    }
  }

  // Delete project
  Future<void> deleteProject(String projectId) async {
    try {
      print('Provider: Deleting project: $projectId');
      await deleteProjectUseCase(projectId);
      print('Provider: Project deleted successfully from Firebase');

      // Remove from projects list
      _projects.removeWhere((project) => project.id == projectId);

      // Remove from favorites list
      _favoriteProjects.removeWhere((project) => project.id == projectId);

      notifyListeners();
      print('Provider: Project removed from UI successfully');
    } catch (e) {
      print('Provider: Error deleting project: $e');
      _setError(e.toString());
    }
  }

  // Get project by ID
  Future<Project> getProjectById(String id) async {
    try {
      // For now, find from existing projects
      final project = _projects.firstWhere((p) => p.id == id);
      return project;
    } catch (e) {
      throw Exception('Project not found');
    }
  }

  // Search projects
  Future<void> searchProjects(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await searchProjectsUseCase(query);
      _isSearching = false;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _isSearching = false;
    }
  }

  // Clear search
  void clearSearch() {
    _searchResults = [];
    _isSearching = false;
    notifyListeners();
  }

  // Private methods
  void _setState(ProjectState state) {
    _state = state;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _state = ProjectState.error;
    _errorMessage = message;
    notifyListeners();
  }

  // Refresh data
  Future<void> refresh() async {
    await loadProjects();
  }
}
