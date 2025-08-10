import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/project.dart';
import '../providers/project_provider.dart';
import '../widgets/project_card.dart';
import '../widgets/project_list_item.dart';
import '../widgets/add_project_modal.dart';
import '../widgets/top_navigation_bar.dart';

class ProjectListPage extends StatefulWidget {
  const ProjectListPage({super.key});

  @override
  State<ProjectListPage> createState() => _ProjectListPageState();
}

class _ProjectListPageState extends State<ProjectListPage> {
  @override
  void initState() {
    super.initState();
    // Ensure status bar styling is applied
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(AppConstants.primaryColorHex),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    // Load projects when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProjectProvider>().loadProjects();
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
            color: const Color(AppConstants.primaryColorHex),
            child: const SafeArea(bottom: false, child: TopNavigationBar()),
          ),

          // Main Content
          Expanded(
            child: Consumer<ProjectProvider>(
              builder: (context, projectProvider, child) {
                switch (projectProvider.state) {
                  case ProjectState.initial:
                  case ProjectState.loading:
                    return const Center(child: CircularProgressIndicator());

                  case ProjectState.error:
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Error: ${projectProvider.errorMessage}',
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => projectProvider.refresh(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );

                  case ProjectState.loaded:
                    return _buildContent(projectProvider);
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProjectModal(context),
        backgroundColor: const Color(AppConstants.primaryColorHex),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildContent(ProjectProvider projectProvider) {
    return RefreshIndicator(
      onRefresh: projectProvider.refresh,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: const Text(
                'Projects',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Favorites Section
            if (projectProvider.favoriteProjects.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildSectionHeader(
                  'Favorites (${projectProvider.favoriteProjects.length})',
                  Icons.star,
                ),
              ),
              const SizedBox(height: 12),
              _buildFavoritesGrid(projectProvider),
              const SizedBox(height: 32),
            ],

            // All Projects Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildSectionHeader('All projects', null),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildFilterBar(projectProvider),
            ),
            const SizedBox(height: 16),
            _buildProjectsList(projectProvider),
            const SizedBox(height: 80), // Add bottom padding for FAB
          ],
        ),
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

  Widget _buildFavoritesGrid(ProjectProvider projectProvider) {
    return SizedBox(
      height: AppConstants.cardHeight + 80, // Increased space for text below
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: projectProvider.favoriteProjects.length,
        itemBuilder: (context, index) {
          final project = projectProvider.favoriteProjects[index];
          return Container(
            width: AppConstants.cardWidth,
            margin: const EdgeInsets.only(right: 0),
            child: Column(
              mainAxisSize: MainAxisSize.min, // Prevent overflow
              crossAxisAlignment:
                  CrossAxisAlignment.start, // Align children to start
              children: [
                GestureDetector(
                  onLongPress: () {
                    HapticFeedback.mediumImpact();
                    _showDeleteConfirmation(context, project).then((confirmed) {
                      if (confirmed) {
                        projectProvider.deleteProject(project.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${project.title} deleted successfully',
                              ),
                              action: SnackBarAction(
                                label: 'Undo',
                                onPressed: () {
                                  // TODO: Implement undo functionality
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Undo not implemented yet'),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        }
                      }
                    });
                  },
                  child: ProjectCard(project: project),
                ),
                const SizedBox(height: 8),
                // Project name
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text(
                    project.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                  ),
                ),
                const SizedBox(height: 2),
                // Secondary text
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text(
                    project.subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterBar(ProjectProvider projectProvider) {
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

  Widget _buildProjectsList(ProjectProvider projectProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: projectProvider.projects.length,
        key: const PageStorageKey('projects_list'),
        itemBuilder: (context, index) {
          final project = projectProvider.projects[index];
          return Dismissible(
            key: ValueKey(project.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20.0),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete, color: Colors.white, size: 24),
                  SizedBox(height: 4),
                  Text(
                    'Delete',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            confirmDismiss: (direction) async {
              HapticFeedback.mediumImpact();
              return await _showDeleteConfirmation(context, project);
            },
            onDismissed: (direction) async {
              await projectProvider.deleteProject(project.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${project.title} deleted successfully'),
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () {
                        // TODO: Implement undo functionality
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Undo not implemented yet'),
                          ),
                        );
                      },
                    ),
                  ),
                );
              }
            },
            child: ProjectListItem(project: project),
          );
        },
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(
    BuildContext context,
    Project project,
  ) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: true,
          builder: (context) => _buildIOSStyleDialog(context, project),
        ) ??
        false;
  }

  Widget _buildIOSStyleDialog(BuildContext context, Project project) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Column(
                children: [
                  // Warning Icon
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Title
                  const Text(
                    'Delete Project',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Message
                  Text(
                    'Are you sure you want to delete "${project.title}"? This action cannot be undone.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            // Divider
            Container(height: 0.5, color: Colors.grey[300]),
            // Delete Button (Destructive action - top)
            GestureDetector(
              onTap: () {
                HapticFeedback.heavyImpact();
                Navigator.pop(context, true);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: const BoxDecoration(color: Colors.white),
                child: const Text(
                  'Delete',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.red,
                  ),
                ),
              ),
            ),
            // Divider
            Container(height: 0.5, color: Colors.grey[300]),
            // Cancel Button (Safe action - bottom)
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context, false);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(14),
                    bottomRight: Radius.circular(14),
                  ),
                ),
                child: const Text(
                  'Cancel',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddProjectModal(BuildContext context) {
    final projectProvider = context.read<ProjectProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddProjectModal(
          onProjectAdded: (project) async {
            await projectProvider.createProject(project);
          },
        ),
      ),
    );
  }
}
