import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/tag/tag_bloc.dart';
import 'package:ironlog/blocs/tag/tag_event.dart';
import 'package:ironlog/blocs/tag/tag_state.dart';
import 'package:ironlog/data/models/tag.dart';
import 'package:ironlog/features/tags/tag_exercises_screen.dart';

class TagsScreen extends StatefulWidget {
  const TagsScreen({Key? key}) : super(key: key);

  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tags'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Search Tags',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<TagBloc, TagState>(
              builder: (context, state) {
                if (state is TagLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is TagLoaded) {
                  final filteredTags = state.tags
                      .where((tag) => tag.name.toLowerCase().contains(_searchQuery.toLowerCase()))
                      .toList();
                  return ListView.builder(
                    itemCount: filteredTags.length,
                    itemBuilder: (context, index) {
                      final tag = filteredTags[index];
                      return ListTile(
                        title: Text(tag.name),
                        onTap: () => _showEditTagDialog(context, tag),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _showDeleteConfirmationDialog(context, tag),
                        ),
                      );
                    },
                  );
                }
                if (state is TagError) {
                  return Center(child: Text(state.message));
                }
                return const Center(child: Text('Something went wrong.'));
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTagDialog(context),
        child: const Icon(Icons.add),
        tooltip: 'Add Tag',
      ),
    );
  }

  void _showAddTagDialog(BuildContext context) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Add Tag'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Tag Name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  final tagName = nameController.text.trim();
                  final capitalizedTag = tagName[0].toUpperCase() + tagName.substring(1);
                  context.read<TagBloc>().add(AddTag(Tag(name: capitalizedTag)));
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showEditTagDialog(BuildContext context, Tag tag) {
    final nameController = TextEditingController(text: tag.name);
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Edit Tag'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Tag Name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  final tagName = nameController.text.trim();
                  final capitalizedTag = tagName[0].toUpperCase() + tagName.substring(1);
                  context.read<TagBloc>().add(UpdateTag(tag.copyWith(name: capitalizedTag)));
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, Tag tag) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Tag'),
          content: Text('Are you sure you want to delete the tag "${tag.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<TagBloc>().add(DeleteTag(tag));
                Navigator.pop(dialogContext);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
