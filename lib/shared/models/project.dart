import 'package:cloud_firestore/cloud_firestore.dart';

class Project {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String workspaceId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFavorite;
  final Map<String, dynamic> metadata;

  const Project({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.workspaceId,
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
    this.metadata = const {},
  });

  // Factory constructor for creating from JSON (for API responses)
  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      imageUrl: json['image_url'] as String,
      workspaceId: json['workspace_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isFavorite: json['is_favorite'] as bool? ?? false,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  // Convert to JSON (for API requests)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'image_url': imageUrl,
      'workspace_id': workspaceId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_favorite': isFavorite,
      'metadata': metadata,
    };
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'workspaceId': workspaceId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'isFavorite': isFavorite,
      'metadata': metadata,
    };
  }

  // Create from Firestore document
  factory Project.fromFirestore(String id, Map<String, dynamic> data) {
    // Handle metadata which could be a List or Map
    Map<String, dynamic> metadata = {};
    if (data['metadata'] != null) {
      if (data['metadata'] is Map<String, dynamic>) {
        metadata = data['metadata'] as Map<String, dynamic>;
      } else if (data['metadata'] is List) {
        // Convert list to map if needed, or just use empty map
        metadata = {};
      }
    }

    return Project(
      id: id,
      title: data['title'] as String? ?? 'Untitled',
      subtitle: data['subtitle'] as String? ?? 'No description',
      imageUrl: data['imageUrl'] as String? ?? '',
      workspaceId: data['workspaceId'] as String? ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      isFavorite: data['isFavorite'] as bool? ?? false,
      metadata: metadata,
    );
  }

  // Create a copy with updated fields
  Project copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? imageUrl,
    String? workspaceId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFavorite,
    Map<String, dynamic>? metadata,
  }) {
    return Project(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      imageUrl: imageUrl ?? this.imageUrl,
      workspaceId: workspaceId ?? this.workspaceId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFavorite: isFavorite ?? this.isFavorite,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Project && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Project(id: $id, title: $title, workspaceId: $workspaceId)';
  }
}
