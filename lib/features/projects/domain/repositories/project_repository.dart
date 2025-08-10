import '../../../../shared/models/project.dart';
import '../../../../core/errors/failures.dart';

abstract class ProjectRepository {
  // Get all projects
  Future<List<Project>> getProjects();

  // Get favorite projects
  Future<List<Project>> getFavoriteProjects();

  // Get project by ID
  Future<Project> getProjectById(String id);

  // Create new project
  Future<Project> createProject(Project project);

  // Update project
  Future<Project> updateProject(Project project);

  // Delete project
  Future<void> deleteProject(String id);

  // Toggle favorite status
  Future<Project> toggleFavorite(String projectId);

  // Search projects
  Future<List<Project>> searchProjects(String query);

  // Get projects by workspace
  Future<List<Project>> getProjectsByWorkspace(String workspaceId);
}
