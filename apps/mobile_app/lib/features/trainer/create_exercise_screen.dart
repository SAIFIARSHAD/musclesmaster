
import 'package:material_ui/material_ui.dart';

import 'exercise_service.dart';

class CreateExerciseScreen extends StatefulWidget {
  const CreateExerciseScreen({super.key});

  @override
  State<CreateExerciseScreen> createState() =>
      _CreateExerciseScreenState();
}

class _CreateExerciseScreenState extends State<CreateExerciseScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _muscleGroupController = TextEditingController();
  final _equipmentController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _imageUrlController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _muscleGroupController.dispose();
    _equipmentController.dispose();
    _descriptionController.dispose();
    _instructionsController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  List<String> _parseList(String value) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList();
  }

  String? _requiredValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  Future<void> _saveExercise() async {
    if (!_formKey.currentState!.validate()) return;

    final muscleGroups = _parseList(_muscleGroupController.text);
    final equipment = _parseList(_equipmentController.text);

    if (muscleGroups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter at least one muscle group.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await ExerciseService.createExercise(
        name: _nameController.text.trim(),
        category: _categoryController.text.trim(),
        muscleGroup: muscleGroups,
        equipment: equipment,
        description: _descriptionController.text.trim(),
        instructions: _instructionsController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exercise created successfully.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    String? hint,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Exercise'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Exercise Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              _buildField(
                label: 'Exercise Name *',
                controller: _nameController,
                hint: 'e.g. Barbell Bench Press',
                validator: (value) =>
                    _requiredValidator(value, 'Exercise name'),
              ),

              _buildField(
                label: 'Category *',
                controller: _categoryController,
                hint: 'e.g. Chest, Back, Legs, Cardio',
                validator: (value) =>
                    _requiredValidator(value, 'Category'),
              ),

              _buildField(
                label: 'Muscle Groups *',
                controller: _muscleGroupController,
                hint: 'e.g. Chest, Triceps, Front Deltoids',
                validator: (value) {
                  final error =
                      _requiredValidator(value, 'Muscle group');
                  if (error != null) return error;
                  return null;
                },
              ),

              _buildField(
                label: 'Equipment',
                controller: _equipmentController,
                hint: 'e.g. Barbell, Bench, Weight Plates',
              ),

              const SizedBox(height: 8),
              const Text(
                'Additional Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              _buildField(
                label: 'Description',
                controller: _descriptionController,
                hint: 'Describe this exercise',
                maxLines: 3,
              ),

              _buildField(
                label: 'Instructions',
                controller: _instructionsController,
                hint: 'Step-by-step exercise instructions',
                maxLines: 5,
              ),

              _buildField(
                label: 'Image URL',
                controller: _imageUrlController,
                hint: 'https://example.com/exercise.jpg',
                keyboardType: TextInputType.url,
              ),

              const SizedBox(height: 12),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveExercise,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF762D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Create Exercise',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
