import '../../../../shared/models/project.dart';
import '../../../../core/network/api_client.dart';

abstract class ProjectRemoteDataSource {
  Future<List<Project>> getProjects();
  Future<List<Project>> getFavoriteProjects();
  Future<Project> getProjectById(String id);
  Future<Project> createProject(Project project);
  Future<Project> updateProject(Project project);
  Future<void> deleteProject(String id);
  Future<Project> toggleFavorite(String projectId);
  Future<List<Project>> searchProjects(String query);
  Future<List<Project>> getProjectsByWorkspace(String workspaceId);
}

class ProjectRemoteDataSourceImpl implements ProjectRemoteDataSource {
  final ApiClient apiClient;
  List<Project> _mockProjects = [];

  ProjectRemoteDataSourceImpl(this.apiClient) {
    _mockProjects = _getMockProjects();
  }

  @override
  Future<List<Project>> getProjects() async {
    try {
      final response = await apiClient.get('/projects');
      final List<dynamic> projectsJson = response['data'] as List<dynamic>;
      return projectsJson.map((json) => Project.fromJson(json)).toList();
    } catch (e) {
      // For now, return mock data until backend is ready
      return _mockProjects;
    }
  }

  @override
  Future<List<Project>> getFavoriteProjects() async {
    try {
      final response = await apiClient.get('/projects/favorites');
      final List<dynamic> projectsJson = response['data'] as List<dynamic>;
      return projectsJson.map((json) => Project.fromJson(json)).toList();
    } catch (e) {
      // Return mock favorites
      return _mockProjects.where((p) => p.isFavorite).toList();
    }
  }

  @override
  Future<Project> getProjectById(String id) async {
    try {
      final response = await apiClient.get('/projects/$id');
      return Project.fromJson(response['data']);
    } catch (e) {
      // Mock get project by id
      final project = _mockProjects.firstWhere(
        (p) => p.id == id,
        orElse: () => throw Exception('Project not found'),
      );
      return project;
    }
  }

  @override
  Future<Project> createProject(Project project) async {
    try {
      final response = await apiClient.post(
        '/projects',
        body: project.toJson(),
      );
      return Project.fromJson(response['data']);
    } catch (e) {
      throw Exception('Failed to create project');
    }
  }

  @override
  Future<Project> updateProject(Project project) async {
    try {
      final response = await apiClient.put(
        '/projects/${project.id}',
        body: project.toJson(),
      );
      return Project.fromJson(response['data']);
    } catch (e) {
      throw Exception('Failed to update project');
    }
  }

  @override
  Future<void> deleteProject(String id) async {
    try {
      await apiClient.delete('/projects/$id');
    } catch (e) {
      throw Exception('Failed to delete project');
    }
  }

  @override
  Future<Project> toggleFavorite(String projectId) async {
    try {
      final response = await apiClient.put('/projects/$projectId/favorite');
      return Project.fromJson(response['data']);
    } catch (e) {
      // Mock toggle favorite functionality
      final projectIndex = _mockProjects.indexWhere((p) => p.id == projectId);

      if (projectIndex != -1) {
        final project = _mockProjects[projectIndex];
        final updatedProject = project.copyWith(
          isFavorite: !project.isFavorite,
        );

        // Update the project in our mock data
        _mockProjects[projectIndex] = updatedProject;

        return updatedProject;
      }

      throw Exception('Project not found');
    }
  }

  @override
  Future<List<Project>> searchProjects(String query) async {
    try {
      final response = await apiClient.get('/projects/search?q=$query');
      final List<dynamic> projectsJson = response['data'] as List<dynamic>;
      return projectsJson.map((json) => Project.fromJson(json)).toList();
    } catch (e) {
      // Mock search
      return _mockProjects
          .where(
            (p) =>
                p.title.toLowerCase().contains(query.toLowerCase()) ||
                p.subtitle.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
  }

  @override
  Future<List<Project>> getProjectsByWorkspace(String workspaceId) async {
    try {
      final response = await apiClient.get('/workspaces/$workspaceId/projects');
      final List<dynamic> projectsJson = response['data'] as List<dynamic>;
      return projectsJson.map((json) => Project.fromJson(json)).toList();
    } catch (e) {
      // Mock workspace projects
      return _mockProjects.where((p) => p.workspaceId == workspaceId).toList();
    }
  }

  // Mock data for development
  List<Project> _getMockProjects() {
    final now = DateTime.now();
    return [
      Project(
        id: '1',
        title: 'Art Museum',
        subtitle: 'My workspace',
        imageUrl:
            'https://images.unsplash.com/photo-1541961017774-22349e4a1262?w=400&h=300&fit=crop',
        workspaceId: 'workspace-1',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
        isFavorite: true,
      ),
      Project(
        id: '2',
        title: 'Residence Building',
        subtitle: 'My workspace',
        imageUrl:
            'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?w=400&h=300&fit=crop',
        workspaceId: 'workspace-1',
        createdAt: now.subtract(const Duration(days: 25)),
        updatedAt: now,
        isFavorite: true,
      ),
      Project(
        id: '3',
        title: 'Pet Food Factory',
        subtitle: 'My workspace',
        imageUrl:
            'https://images.unsplash.com/photo-1581091226825-a6a2a5aee158?w=400&h=300&fit=crop',
        workspaceId: 'workspace-1',
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now,
        isFavorite: true,
      ),
      Project(
        id: '4',
        title: 'Heineken Factory',
        subtitle: 'Workspace A',
        imageUrl:
            'https://images.unsplash.com/photo-1581091226825-a6a2a5aee158?w=400&h=300&fit=crop',
        workspaceId: 'workspace-2',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
        isFavorite: false,
      ),
      Project(
        id: '5',
        title: 'Skyscraper',
        subtitle: 'Workspace A',
        imageUrl:
            'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=400&h=300&fit=crop',
        workspaceId: 'workspace-2',
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now,
        isFavorite: false,
      ),
    ];
  }
}
