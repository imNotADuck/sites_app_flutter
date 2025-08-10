import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../../../shared/models/project.dart';
import '../providers/project_provider.dart';
import '../pages/project_detail_page.dart';

class ProjectListItem extends StatelessWidget {
  final Project project;

  const ProjectListItem({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, projectProvider, child) {
        // Get the current project state from provider
        final currentProject = projectProvider.projects.firstWhere(
          (p) => p.id == project.id,
          orElse: () => project,
        );

        print(
          'UI: Project ${project.id} (${project.title}) - Provider state: ${currentProject.isFavorite}',
        ); // Debug

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) =>
                    ProjectDetailPage(project: currentProject),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                // Project Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: currentProject.imageUrl.startsWith('http')
                      ? Image.network(
                          currentProject.imageUrl,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 60,
                              height: 60,
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.image,
                                color: Colors.grey,
                              ),
                            );
                          },
                        )
                      : Image.file(
                          File(currentProject.imageUrl),
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 60,
                              height: 60,
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.image,
                                color: Colors.grey,
                              ),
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
                        currentProject.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentProject.subtitle,
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ),

                // Favorite Button
                GestureDetector(
                  onTap: () => projectProvider.toggleFavorite(project.id),
                  child: Icon(
                    currentProject.isFavorite ? Icons.star : Icons.star_border,
                    color: currentProject.isFavorite
                        ? Colors.amber
                        : Colors.grey[400],
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
