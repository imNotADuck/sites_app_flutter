import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  // Set status bar style for the entire app
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF0F172A), // Match the navigation bar color
      statusBarIconBrightness: Brightness.light, // White status bar icons
      statusBarBrightness: Brightness.dark, // Dark status bar for iOS
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Polaris Clone',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F172A), // Much darker blue
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const ProjectListView(),
    );
  }
}

class ProjectListView extends StatefulWidget {
  const ProjectListView({super.key});

  @override
  State<ProjectListView> createState() => _ProjectListViewState();
}

class _ProjectListViewState extends State<ProjectListView> {
  @override
  void initState() {
    super.initState();
    // Ensure status bar styling is applied
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF0F172A),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );
  }

  final List<Project> _projects = [
    Project(
      id: '1',
      title: 'Art Museum',
      subtitle: 'My workspace',
      imageUrl:
          'https://images.unsplash.com/photo-1541961017774-22349e4a1262?w=400&h=300&fit=crop',
      isFavorite: true,
    ),
    Project(
      id: '2',
      title: 'Residence Building',
      subtitle: 'My workspace',
      imageUrl:
          'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?w=400&h=300&fit=crop',
      isFavorite: true,
    ),
    Project(
      id: '3',
      title: 'Pet Food Factory',
      subtitle: 'My workspace',
      imageUrl:
          'https://images.unsplash.com/photo-1581091226825-a6a2a5aee158?w=400&h=300&fit=crop',
      isFavorite: true,
    ),
    Project(
      id: '4',
      title: 'Heineken Factory',
      subtitle: 'Workspace A',
      imageUrl:
          'https://images.unsplash.com/photo-1581091226825-a6a2a5aee158?w=400&h=300&fit=crop',
      isFavorite: false,
    ),
    Project(
      id: '5',
      title: 'Skyscraper',
      subtitle: 'Workspace A',
      imageUrl:
          'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=400&h=300&fit=crop',
      isFavorite: false,
    ),
  ];

  List<Project> get favoriteProjects =>
      _projects.where((p) => p.isFavorite).toList();

  void _toggleFavorite(String projectId) {
    setState(() {
      final project = _projects.firstWhere((p) => p.id == projectId);
      project.isFavorite = !project.isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Top Navigation Bar with status bar styling
          Container(
            color: const Color(0xFF0F172A), // Match the navigation bar color
            child: SafeArea(bottom: false, child: _buildTopNavigationBar()),
          ),

          // Main Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  const Text(
                    'Projects',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Favorites Section
                  if (favoriteProjects.isNotEmpty) ...[
                    _buildSectionHeader(
                      'Favorites (${favoriteProjects.length})',
                      Icons.star,
                    ),
                    const SizedBox(height: 12),
                    _buildFavoritesGrid(),
                    const SizedBox(height: 32),
                  ],

                  // All Projects Section
                  _buildSectionHeader('All projects', null),
                  const SizedBox(height: 12),
                  _buildFilterBar(),
                  const SizedBox(height: 16),
                  _buildProjectsList(),
                  const SizedBox(height: 80), // Add bottom padding for FAB
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add new project functionality
        },
        backgroundColor: const Color(0xFF0F172A), // Darker color to match theme
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTopNavigationBar() {
    return Container(
      color: const Color(0xFF0F172A), // Darker color to match theme
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              // Menu functionality
            },
            icon: const Icon(Icons.menu, color: Colors.white),
          ),
          const Expanded(
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.business, color: Colors.white, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'App Demo',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              // Notifications functionality
            },
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData? icon) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: Colors.amber, size: 20),
          const SizedBox(width: 8),
        ],
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildFavoritesGrid() {
    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: favoriteProjects.length,
        itemBuilder: (context, index) {
          final project = favoriteProjects[index];
          return Container(
            width: 200,
            margin: const EdgeInsets.only(right: 16),
            child: _buildProjectCard(project, isFavorite: true),
          );
        },
      ),
    );
  }

  Widget _buildFilterBar() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              // Filter functionality
            },
            icon: const Icon(Icons.filter_list, size: 18),
            label: const Text('Filter'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey[700],
              side: BorderSide(color: Colors.grey[300]!),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              // Sort functionality
            },
            icon: const Icon(Icons.sort, size: 18),
            label: const Text('Sort'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey[700],
              side: BorderSide(color: Colors.grey[300]!),
            ),
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          onPressed: () {
            // Search functionality
          },
          icon: Icon(Icons.search, color: Colors.grey[700]),
        ),
      ],
    );
  }

  Widget _buildProjectsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _projects.length,
      itemBuilder: (context, index) {
        final project = _projects[index];
        return _buildProjectListItem(project);
      },
    );
  }

  Widget _buildProjectCard(Project project, {bool isFavorite = false}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // Prevent expansion
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: Image.network(
                  project.imageUrl,
                  height: 90, // Reduced from 100 to 90
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 90, // Reduced from 100 to 90
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, color: Colors.grey),
                    );
                  },
                ),
              ),
              Positioned(
                top: 6, // Reduced from 8 to 6
                right: 6, // Reduced from 8 to 6
                child: GestureDetector(
                  onTap: () => _toggleFavorite(project.id),
                  child: Container(
                    padding: const EdgeInsets.all(3), // Reduced from 4 to 3
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        10,
                      ), // Reduced from 12 to 10
                    ),
                    child: Icon(
                      project.isFavorite ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 14, // Reduced from 16 to 14
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(6), // Reduced from 8 to 6
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, // Prevent expansion
              children: [
                Text(
                  project.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13, // Reduced from 14 to 13
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1), // Reduced from 2 to 1
                Text(
                  project.subtitle,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 11,
                  ), // Reduced from 12 to 11
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectListItem(Project project) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Project Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              project.imageUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, color: Colors.grey),
                );
              },
            ),
          ),
          const SizedBox(width: 16),

          // Project Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  project.subtitle,
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
          ),

          // Favorite Button
          GestureDetector(
            onTap: () => _toggleFavorite(project.id),
            child: Icon(
              project.isFavorite ? Icons.star : Icons.star_border,
              color: project.isFavorite ? Colors.amber : Colors.grey[400],
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class Project {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  bool isFavorite;

  Project({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.isFavorite = false,
  });
}
