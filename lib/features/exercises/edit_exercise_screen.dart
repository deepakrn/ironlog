import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_event.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/tag.dart';
import 'package:ironlog/data/repositories/tag_repository.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';

class EditExerciseScreen extends StatefulWidget {
  final Exercise exercise;

  const EditExerciseScreen({Key? key, required this.exercise}) : super(key: key);

  @override
  State<EditExerciseScreen> createState() => _EditExerciseScreenState();
}

class _EditExerciseScreenState extends State<EditExerciseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _videoUrlController;
  late List<Tag> _selectedTags;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.exercise.name);
    _videoUrlController = TextEditingController(text: widget.exercise.videoUrl);
    _selectedTags = List.from(widget.exercise.tags);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Exercise'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _videoUrlController,
                decoration: const InputDecoration(labelText: 'Video URL (Optional)'),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final uri = Uri.tryParse(value);
                    if (uri == null || !uri.isAbsolute) {
                      return 'Please enter a valid URL';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<Tag>>(
                future: context.read<TagRepository>().getAll(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  final tags = snapshot.data!;
                  return MultiSelectDialogField<Tag>(
                    items: tags.map((tag) => MultiSelectItem<Tag>(tag, tag.name)).toList(),
                    title: const Text('Tags'),
                    selectedColor: Colors.blue,
                    initialValue: _selectedTags,
                    onConfirm: (values) {
                      _selectedTags = values;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final updatedExercise = widget.exercise.copyWith(
                      name: _nameController.text,
                      videoUrl: _videoUrlController.text,
                      tags: _selectedTags,
                    );
                    context.read<ExerciseBloc>().add(UpdateExercise(updatedExercise));
                    Navigator.pop(context);
                  }
                },
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
