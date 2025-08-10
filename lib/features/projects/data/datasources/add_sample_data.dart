import 'package:cloud_firestore/cloud_firestore.dart';

class SampleDataAdder {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'sites';

  static Future<void> addSampleProjects() async {
    try {
      print('Adding sample projects to Firebase...');

      final sampleProjects = [
        {
          'title': 'Residence Building',
          'subtitle': 'My workspace',
          'imageUrl':
              'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?w=400&h=300&fit=crop',
          'workspaceId': 'workspace-1',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
          'isFavorite': true,
          'metadata': [],
        },
        {
          'title': 'Pet Food Factory',
          'subtitle': 'My workspace',
          'imageUrl':
              'https://images.unsplash.com/photo-1581091226825-a6a2a5aee158?w=400&h=300&fit=crop',
          'workspaceId': 'workspace-1',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
          'isFavorite': false,
          'metadata': [],
        },
        {
          'title': 'Heineken Factory',
          'subtitle': 'My workspace',
          'imageUrl':
              'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400&h=300&fit=crop',
          'workspaceId': 'workspace-1',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
          'isFavorite': false,
          'metadata': [],
        },
        {
          'title': 'Skyscraper',
          'subtitle': 'My workspace',
          'imageUrl':
              'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=400&h=300&fit=crop',
          'workspaceId': 'workspace-1',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
          'isFavorite': true,
          'metadata': [],
        },
        {
          'title': 'Shopping Mall',
          'subtitle': 'My workspace',
          'imageUrl':
              'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400&h=300&fit=crop',
          'workspaceId': 'workspace-1',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
          'isFavorite': false,
          'metadata': [],
        },
        {
          'title': 'Office Complex',
          'subtitle': 'My workspace',
          'imageUrl':
              'https://images.unsplash.com/photo-1497366216548-37526070297c?w=400&h=300&fit=crop',
          'workspaceId': 'workspace-1',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
          'isFavorite': true,
          'metadata': [],
        },
      ];

      for (final project in sampleProjects) {
        await _firestore.collection(_collection).add(project);
        print('Added project: ${project['title']}');
      }

      print('Successfully added ${sampleProjects.length} sample projects!');
    } catch (e) {
      print('Error adding sample projects: $e');
    }
  }
}
