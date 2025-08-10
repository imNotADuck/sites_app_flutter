import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../shared/models/project.dart';
// import '../../../../core/services/local_storage_service.dart'; // Disabled to avoid Firebase Storage costs

class ProjectFirebaseDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // final LocalStorageService _storageService = LocalStorageService(); // Disabled to avoid Firebase Storage costs
  final String _collection = 'sites'; // Changed to match your collection

  // Get all projects
  Future<List<Project>> getProjects() async {
    try {
      print('Firebase: Fetching projects from collection: $_collection');
      final QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .get();

      print('Firebase: Found ${snapshot.docs.length} documents');

      final projects = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        print('Firebase: Document ${doc.id} data: $data');
        return Project.fromFirestore(doc.id, data);
      }).toList();

      print('Firebase: Parsed ${projects.length} projects');
      return projects;
    } catch (e) {
      print('Firebase Error: $e');
      throw Exception('Failed to fetch projects: $e');
    }
  }

  // Get favorite projects
  Future<List<Project>> getFavoriteProjects() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('isFavorite', isEqualTo: true)
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Project.fromFirestore(doc.id, data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch favorite projects: $e');
    }
  }

  // Get project by ID
  Future<Project> getProjectById(String id) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(id)
          .get();
      if (!doc.exists) {
        throw Exception('Project not found');
      }
      final data = doc.data() as Map<String, dynamic>;
      return Project.fromFirestore(doc.id, data);
    } catch (e) {
      throw Exception('Failed to fetch project: $e');
    }
  }

  // Create new project
  Future<Project> createProject(Project project) async {
    try {
      final docRef = await _firestore
          .collection(_collection)
          .add(project.toFirestore());
      final doc = await docRef.get();
      final data = doc.data() as Map<String, dynamic>;
      return Project.fromFirestore(doc.id, data);
    } catch (e) {
      throw Exception('Failed to create project: $e');
    }
  }

  // Update project
  Future<Project> updateProject(Project project) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(project.id)
          .update(project.toFirestore());
      return project;
    } catch (e) {
      throw Exception('Failed to update project: $e');
    }
  }

  // Delete project
  Future<void> deleteProject(String id) async {
    try {
      // First, get the project to access its image URL
      final project = await getProjectById(id);

      // Delete the project document
      await _firestore.collection(_collection).doc(id).delete();

      // TODO: Image deletion functionality disabled to avoid Firebase Storage costs
      // Delete the associated image from local storage if it's not a default image
      // if (project.imageUrl.isNotEmpty &&
      //     !project.imageUrl.contains('unsplash.com') &&
      //     !project.imageUrl.startsWith('/private/')) {
      //   try {
      //     await _storageService.deleteImage(project.imageUrl);
      //     print('Firebase: Deleted image from local storage: ${project.imageUrl}');
      //   } catch (e) {
      //     print('Firebase: Warning - Could not delete image from local storage: $e');
      //     // Don't fail the project deletion if image deletion fails
      //   }
      // }

      print('Firebase: Project deleted successfully: $id');
    } catch (e) {
      print('Firebase: Error deleting project: $e');
      throw Exception('Failed to delete project: $e');
    }
  }

  // Toggle favorite
  Future<Project> toggleFavorite(String projectId) async {
    try {
      print('Firebase: Starting toggle favorite for project $projectId');

      final doc = await _firestore.collection(_collection).doc(projectId).get();
      if (!doc.exists) {
        throw Exception('Project not found');
      }

      final data = doc.data() as Map<String, dynamic>;
      final currentFavorite = data['isFavorite'] ?? false;
      final newFavorite = !currentFavorite;

      print(
        'Firebase: Current favorite: $currentFavorite, New favorite: $newFavorite',
      );

      await _firestore.collection(_collection).doc(projectId).update({
        'isFavorite': newFavorite,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('Firebase: Successfully updated document in Firestore');

      // Return updated project with the new favorite status
      final updatedData = {
        ...data,
        'isFavorite': newFavorite,
        'updatedAt': Timestamp.now(), // Use Timestamp instead of DateTime
      };

      print('Firebase: Creating project from updated data');
      final updatedProject = Project.fromFirestore(doc.id, updatedData);
      print('Firebase: Successfully created updated project');

      return updatedProject;
    } catch (e) {
      print('Firebase: Error in toggleFavorite: $e');
      throw Exception('Failed to toggle favorite: $e');
    }
  }

  // Search projects
  Future<List<Project>> searchProjects(String query) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThan: query + '\uf8ff')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Project.fromFirestore(doc.id, data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to search projects: $e');
    }
  }

  // Get projects by workspace
  Future<List<Project>> getProjectsByWorkspace(String workspaceId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('workspaceId', isEqualTo: workspaceId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Project.fromFirestore(doc.id, data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch workspace projects: $e');
    }
  }
}
