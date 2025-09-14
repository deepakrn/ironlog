import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_bloc.dart';
import 'package:ironlog/blocs/exercise/exercise_event.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/tag.dart';
import 'package:ironlog/data/repositories/tag_repository.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';

class AddExerciseScreen extends StatefulWidget {
  const AddExerciseScreen({Key? key}) : super(key: key);

  @override
  State<AddExerciseScreen> createState() => _AddExerciseScreenState();
}

class _AddExerciseScreenState extends State<AddExerciseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _videoUrlController = TextEditingController();
  List<Tag> _selectedTags = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Exercise'),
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
                    final exercise = Exercise(
                      name: _nameController.text,
                      videoUrl: _videoUrlController.text,
                      tags: _selectedTags,
                    );
                    context.read<ExerciseBloc>().add(AddExercise(exercise));
                    Navigator.pop(context);
                  }
                },
                child: const Text('Add Exercise'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
