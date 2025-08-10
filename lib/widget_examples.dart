import 'package:flutter/material.dart';

// Example 1: Stateless Widget - Static display
class ProjectTitle extends StatelessWidget {
  final String title;

  const ProjectTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }
}

// Example 2: Stateless Widget - Configuration
class ProjectCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const ProjectCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Image.network(imageUrl, width: 50, height: 50),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: IconButton(
          icon: Icon(isFavorite ? Icons.star : Icons.star_border),
          onPressed: onFavoriteToggle,
        ),
      ),
    );
  }
}

// Example 3: Stateful Widget - Interactive counter
class ProjectCounter extends StatefulWidget {
  const ProjectCounter({super.key});

  @override
  State<ProjectCounter> createState() => _ProjectCounterState();
}

class _ProjectCounterState extends State<ProjectCounter> {
  int _count = 0;

  void _increment() {
    setState(() {
      _count++;
    });
  }

  void _decrement() {
    setState(() {
      _count--;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Project Count: $_count'),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _decrement,
              child: const Icon(Icons.remove),
            ),
            const SizedBox(width: 16),
            ElevatedButton(onPressed: _increment, child: const Icon(Icons.add)),
          ],
        ),
      ],
    );
  }
}

// Example 4: Stateful Widget - Form with validation
class ProjectForm extends StatefulWidget {
  const ProjectForm({super.key});

  @override
  State<ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<ProjectForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Simulate API call
      Future.delayed(const Duration(seconds: 2), () {
        setState(() {
          _isLoading = false;
        });
        // Handle success
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Project Title'),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a title';
              }
              return null;
            },
          ),
          TextFormField(
            controller: _subtitleController,
            decoration: const InputDecoration(labelText: 'Project Subtitle'),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a subtitle';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _isLoading ? null : _submitForm,
            child: _isLoading
                ? const CircularProgressIndicator()
                : const Text('Create Project'),
          ),
        ],
      ),
    );
  }
}

// Example 5: Stateless Widget - Pure function (no side effects)
class ProjectStats extends StatelessWidget {
  final int totalProjects;
  final int favoriteProjects;

  const ProjectStats({
    super.key,
    required this.totalProjects,
    required this.favoriteProjects,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Total Projects: $totalProjects'),
            Text('Favorites: $favoriteProjects'),
            Text('Regular: ${totalProjects - favoriteProjects}'),
          ],
        ),
      ),
    );
  }
}
