import '../../../../shared/models/project.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/project_remote_data_source.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final ProjectRemoteDataSource remoteDataSource;

  ProjectRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Project>> getProjects() async {
    try {
      return await remoteDataSource.getProjects();
    } catch (e) {
      throw ServerFailure('Failed to fetch projects: $e');
    }
  }

  @override
  Future<List<Project>> getFavoriteProjects() async {
    try {
      return await remoteDataSource.getFavoriteProjects();
    } catch (e) {
      throw ServerFailure('Failed to fetch favorite projects: $e');
    }
  }

  @override
  Future<Project> getProjectById(String id) async {
    try {
      return await remoteDataSource.getProjectById(id);
    } catch (e) {
      throw ServerFailure('Failed to fetch project: $e');
    }
  }

  @override
  Future<Project> createProject(Project project) async {
    try {
      return await remoteDataSource.createProject(project);
    } catch (e) {
      throw ServerFailure('Failed to create project: $e');
    }
  }

  @override
  Future<Project> updateProject(Project project) async {
    try {
      return await remoteDataSource.updateProject(project);
    } catch (e) {
      throw ServerFailure('Failed to update project: $e');
    }
  }

  @override
  Future<void> deleteProject(String id) async {
    try {
      await remoteDataSource.deleteProject(id);
    } catch (e) {
      throw ServerFailure('Failed to delete project: $e');
    }
  }

  @override
  Future<Project> toggleFavorite(String projectId) async {
    try {
      return await remoteDataSource.toggleFavorite(projectId);
    } catch (e) {
      throw ServerFailure('Failed to toggle favorite: $e');
    }
  }

  @override
  Future<List<Project>> searchProjects(String query) async {
    try {
      return await remoteDataSource.searchProjects(query);
    } catch (e) {
      throw ServerFailure('Failed to search projects: $e');
    }
  }

  @override
  Future<List<Project>> getProjectsByWorkspace(String workspaceId) async {
    try {
      return await remoteDataSource.getProjectsByWorkspace(workspaceId);
    } catch (e) {
      throw ServerFailure('Failed to fetch workspace projects: $e');
    }
  }
}
