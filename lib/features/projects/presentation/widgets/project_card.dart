import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../../../shared/models/project.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/project_provider.dart';
import '../pages/project_detail_page.dart';

class ProjectCard extends StatelessWidget {
  final Project project;

  const ProjectCard({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProjectDetailPage(project: project),
          ),
        );
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              child: project.imageUrl.startsWith('http')
                  ? Image.network(
                      project.imageUrl,
                      height: AppConstants.imageHeight,
                      width: AppConstants.cardWidth,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: AppConstants.imageHeight,
                          width: AppConstants.cardWidth,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image, color: Colors.grey),
                        );
                      },
                    )
                  : Image.file(
                      File(project.imageUrl),
                      height: AppConstants.imageHeight,
                      width: AppConstants.cardWidth,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: AppConstants.imageHeight,
                          width: AppConstants.cardWidth,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image, color: Colors.grey),
                        );
                      },
                    ),
            ),
            // Favorite Icon
            Positioned(
              top: 8, // Adjusted for no margin
              right: 8, // Adjusted for no margin
              child: Consumer<ProjectProvider>(
                builder: (context, projectProvider, child) {
                  // Get the current favorite state from provider
                  final currentProject =
                      projectProvider.projects
                          .where((p) => p.id == project.id)
                          .firstOrNull ??
                      project;

                  return GestureDetector(
                    onTap: () => projectProvider.toggleFavorite(project.id),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        currentProject.isFavorite
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                        size: 14,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
