import '../../../../shared/models/project.dart';
import '../repositories/project_repository.dart';

class GetProjectsUseCase {
  final ProjectRepository repository;

  GetProjectsUseCase(this.repository);

  Future<List<Project>> call() async {
    return await repository.getProjects();
  }
}

class GetFavoriteProjectsUseCase {
  final ProjectRepository repository;

  GetFavoriteProjectsUseCase(this.repository);

  Future<List<Project>> call() async {
    return await repository.getFavoriteProjects();
  }
}

class ToggleFavoriteUseCase {
  final ProjectRepository repository;

  ToggleFavoriteUseCase(this.repository);

  Future<Project> call(String projectId) async {
    return await repository.toggleFavorite(projectId);
  }
}

class CreateProjectUseCase {
  final ProjectRepository repository;

  CreateProjectUseCase(this.repository);

  Future<Project> call(Project project) async {
    return await repository.createProject(project);
  }
}

class SearchProjectsUseCase {
  final ProjectRepository repository;

  SearchProjectsUseCase(this.repository);

  Future<List<Project>> call(String query) async {
    return await repository.searchProjects(query);
  }
}

class DeleteProjectUseCase {
  final ProjectRepository repository;

  DeleteProjectUseCase(this.repository);

  Future<void> call(String projectId) async {
    return await repository.deleteProject(projectId);
  }
}
