import '../../../../shared/models/project.dart';
import '../../../../core/network/api_client.dart';
import 'project_remote_data_source.dart';
import 'project_firebase_data_source.dart';

class ProjectAdaptiveDataSource implements ProjectRemoteDataSource {
  final ApiClient apiClient;
  late final dynamic _dataSource;
  bool _isFirebaseAvailable = false;

  ProjectAdaptiveDataSource(this.apiClient) {
    _initializeDataSource();
  }

  void _initializeDataSource() {
    try {
      // Try to use Firebase first
      _dataSource = ProjectFirebaseDataSource();
      _isFirebaseAvailable = true;
      print('Using Firebase data source');
    } catch (e) {
      // Fall back to mock data
      _dataSource = ProjectRemoteDataSourceImpl(apiClient);
      _isFirebaseAvailable = false;
      print('Using mock data source: $e');
    }
  }

  @override
  Future<List<Project>> getProjects() async {
    return await _dataSource.getProjects();
  }

  @override
  Future<List<Project>> getFavoriteProjects() async {
    return await _dataSource.getFavoriteProjects();
  }

  @override
  Future<Project> getProjectById(String id) async {
    return await _dataSource.getProjectById(id);
  }

  @override
  Future<Project> createProject(Project project) async {
    return await _dataSource.createProject(project);
  }

  @override
  Future<Project> updateProject(Project project) async {
    return await _dataSource.updateProject(project);
  }

  @override
  Future<void> deleteProject(String id) async {
    return await _dataSource.deleteProject(id);
  }

  @override
  Future<Project> toggleFavorite(String projectId) async {
    return await _dataSource.toggleFavorite(projectId);
  }

  @override
  Future<List<Project>> searchProjects(String query) async {
    return await _dataSource.searchProjects(query);
  }

  @override
  Future<List<Project>> getProjectsByWorkspace(String workspaceId) async {
    return await _dataSource.getProjectsByWorkspace(workspaceId);
  }

  bool get isFirebaseAvailable => _isFirebaseAvailable;
}
