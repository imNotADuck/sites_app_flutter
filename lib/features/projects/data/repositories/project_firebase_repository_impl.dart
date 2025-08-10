import '../../../../shared/models/project.dart';
import '../datasources/project_firebase_data_source.dart';
import '../../domain/repositories/project_repository.dart';

class ProjectFirebaseRepositoryImpl implements ProjectRepository {
  final ProjectFirebaseDataSource _firebaseDataSource;

  ProjectFirebaseRepositoryImpl(this._firebaseDataSource);

  @override
  Future<List<Project>> getProjects() async {
    return await _firebaseDataSource.getProjects();
  }

  @override
  Future<List<Project>> getFavoriteProjects() async {
    return await _firebaseDataSource.getFavoriteProjects();
  }

  @override
  Future<Project> getProjectById(String id) async {
    return await _firebaseDataSource.getProjectById(id);
  }

  @override
  Future<Project> createProject(Project project) async {
    return await _firebaseDataSource.createProject(project);
  }

  @override
  Future<Project> updateProject(Project project) async {
    return await _firebaseDataSource.updateProject(project);
  }

  @override
  Future<void> deleteProject(String id) async {
    return await _firebaseDataSource.deleteProject(id);
  }

  @override
  Future<Project> toggleFavorite(String projectId) async {
    return await _firebaseDataSource.toggleFavorite(projectId);
  }

  @override
  Future<List<Project>> searchProjects(String query) async {
    return await _firebaseDataSource.searchProjects(query);
  }

  @override
  Future<List<Project>> getProjectsByWorkspace(String workspaceId) async {
    return await _firebaseDataSource.getProjectsByWorkspace(workspaceId);
  }
}
