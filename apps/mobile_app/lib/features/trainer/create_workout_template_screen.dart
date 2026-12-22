import 'package:material_ui/material_ui.dart';

import 'exercise_model.dart';
import 'exercise_service.dart';
import 'workout_template_model.dart';
import 'workout_template_service.dart';

/// Exercise selected from the library with its workout configuration.
class ConfiguredExercise {
  final Exercise exercise;
  int sets;
  int reps;
  int restSeconds;

  ConfiguredExercise({
    required this.exercise,
    this.sets = 3,
    this.reps = 12,
    this.restSeconds = 60,
  });
}

class CreateWorkoutTemplateScreen extends StatefulWidget {
  final WorkoutTemplate? template;

  const CreateWorkoutTemplateScreen({
    super.key,
    this.template,
  });

  @override
  State<CreateWorkoutTemplateScreen> createState() =>
      _CreateWorkoutTemplateScreenState();
}

class _CreateWorkoutTemplateScreenState
    extends State<CreateWorkoutTemplateScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _exerciseSearchController = TextEditingController();

  static const Color _background = Color(0xFF07111D);
  static const Color _cardColor = Color(0xFF102438);
  static const Color _borderColor = Color(0xFF26394B);
  static const Color _mutedColor = Color(0xFFADB9C8);
  static const Color _accentColor = Color(0xFFFF762D);

  static const List<String> _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final List<bool> _isRestDay = List.generate(7, (_) => false);

  final Map<int, List<ConfiguredExercise>> _selectedExercises = {
    for (int i = 1; i <= 7; i++) i: [],
  };

  int _selectedDay = 1;

  bool _isLibraryLoading = false;
  bool _isSaving = false;

  String? _libraryError;

  List<Exercise> _availableExercises = [];
  List<Exercise> _filteredExercises = [];

  String _selectedCategory = 'All';

  List<String> get _categories {
    final categories = _availableExercises
        .map((exercise) => exercise.category)
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    return ['All', ...categories];
  }

  int get _totalSelectedExercises {
    return _selectedExercises.values.fold(
      0,
      (total, exercises) => total + exercises.length,
    );
  }

  @override
  void initState() {
    super.initState();

    if (widget.template != null) {
      _nameController.text = widget.template!.name;
      _descriptionController.text = widget.template!.description ?? '';
    }

    _loadExercises();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _exerciseSearchController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Exercise Library
  // ---------------------------------------------------------------------------

  Future<void> _loadExercises() async {
    setState(() {
      _isLibraryLoading = true;
      _libraryError = null;
    });

    try {
      final response = await ExerciseService.getExercises(
        page: 1,
        limit: 100,
      );

      if (!mounted) return;

      setState(() {
        _availableExercises = response.exercises;
        _applyExerciseFilters();
      });

      if (widget.template != null) {
        _populateTemplateForEditing(widget.template!);
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _libraryError = error.toString();
      });

      // Editing must remain possible from the template's saved exercise
      // snapshots even when the Exercise Library request fails.
      if (widget.template != null) {
        _populateTemplateForEditing(widget.template!);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLibraryLoading = false;
        });
      }
    }
  }

  /// Restores a saved template into the editor without dropping exercises
  /// that may no longer exist in the active Exercise Library.
  void _populateTemplateForEditing(WorkoutTemplate template) {
    for (int day = 1; day <= 7; day++) {
      _isRestDay[day - 1] = false;
      _selectedExercises[day] = [];
    }

    for (final savedDay in template.days) {
      final dayNumber = savedDay.dayOfWeek;
      if (dayNumber < 1 || dayNumber > 7) continue;

      _isRestDay[dayNumber - 1] = savedDay.isRestDay;
      if (savedDay.isRestDay) continue;

      for (int index = 0; index < savedDay.exercises.length; index++) {
        final savedExercise = savedDay.exercises[index];
        final normalizedName = savedExercise.name.trim().toLowerCase();

        final matches = _availableExercises.where(
          (exercise) => exercise.name.trim().toLowerCase() == normalizedName,
        );

        final Exercise exercise;
        if (matches.isNotEmpty) {
          exercise = matches.first;
        } else {
          // Keep the stored snapshot editable even if its library entry
          // was deleted, deactivated, or is no longer visible to this user.
          exercise = Exercise(
            id: 'template_snapshot_${dayNumber}_$index',
            name: savedExercise.name,
            description: savedExercise.description,
            category: 'Saved Exercise',
            muscleGroup: const [],
            equipment: const [],
            instructions: savedExercise.instructions,
            scope: 'BRANCH',
            isActive: false,
          );
        }

        _selectedExercises[dayNumber]!.add(
          ConfiguredExercise(
            exercise: exercise,
            sets: savedExercise.sets,
            reps: int.tryParse(savedExercise.reps) ?? 12,
            restSeconds: savedExercise.restSeconds,
          ),
        );
      }
    }

    if (mounted) setState(() {});
  }

  void _applyExerciseFilters() {
    final search = _exerciseSearchController.text.trim().toLowerCase();

    _filteredExercises = _availableExercises.where((exercise) {
      final matchesSearch = search.isEmpty ||
          exercise.name.toLowerCase().contains(search) ||
          exercise.category.toLowerCase().contains(search) ||
          exercise.muscleGroup.any(
            (group) => group.toLowerCase().contains(search),
          );

      final matchesCategory = _selectedCategory == 'All' ||
          exercise.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // Weekly Schedule
  // ---------------------------------------------------------------------------

  void _changeDay(int day) {
    setState(() {
      _selectedDay = day;
    });
  }

  void _toggleRestDay(int day) {
    setState(() {
      _isRestDay[day - 1] = !_isRestDay[day - 1];

      if (_isRestDay[day - 1]) {
        _selectedExercises[day]?.clear();
      }
    });
  }

  bool _isExerciseSelected(int day, String exerciseId) {
    return (_selectedExercises[day] ?? []).any(
      (item) => item.exercise.id == exerciseId,
    );
  }

  void _toggleExercise(Exercise exercise) {
    if (_isRestDay[_selectedDay - 1]) return;

    setState(() {
      final selected = _selectedExercises[_selectedDay]!;

      if (selected.any(
        (item) => item.exercise.id == exercise.id,
      )) {
        selected.removeWhere(
          (item) => item.exercise.id == exercise.id,
        );
      } else {
        selected.add(
          ConfiguredExercise(exercise: exercise),
        );
      }
    });
  }

  void _removeExercise(int day, String exerciseId) {
    setState(() {
      _selectedExercises[day]?.removeWhere(
        (item) => item.exercise.id == exerciseId,
      );
    });
  }

  /// New ReorderableListView.onReorderItem API adjusts newIndex automatically.
  void _reorderExercises(int oldIndex, int newIndex) {
    setState(() {
      final exercises = _selectedExercises[_selectedDay]!;

      final item = exercises.removeAt(oldIndex);
      exercises.insert(newIndex, item);
    });
  }

  // ---------------------------------------------------------------------------
  // Validation and API Integration
  // ---------------------------------------------------------------------------

  bool _validateExerciseConfigurations() {
    for (int day = 1; day <= 7; day++) {
      if (_isRestDay[day - 1]) continue;

      final exercises = _selectedExercises[day] ?? [];

      for (final item in exercises) {
        if (item.sets < 1) {
          _showMessage(
            '${item.exercise.name}: Sets must be at least 1.',
          );
          return false;
        }

        if (item.reps < 1) {
          _showMessage(
            '${item.exercise.name}: Reps must be at least 1.',
          );
          return false;
        }

        if (item.restSeconds < 0) {
          _showMessage(
            '${item.exercise.name}: Rest cannot be negative.',
          );
          return false;
        }
      }
    }

    return true;
  }

  Future<void> _validateAndContinue() async {
    if (_isSaving) return;

    final name = _nameController.text.trim();

    if (name.isEmpty) {
      _showMessage('Please enter workout name.');
      return;
    }

    if (_totalSelectedExercises == 0) {
      _showMessage('Please add at least one exercise.');
      return;
    }

    if (!_validateExerciseConfigurations()) {
      return;
    }

    // Prepare all seven days for backend.
    final days = <Map<String, dynamic>>[];

    for (int day = 1; day <= 7; day++) {
      final isRestDay = _isRestDay[day - 1];
      final exercises = _selectedExercises[day] ?? [];

      days.add({
        'dayOfWeek': day,
        'title': _dayNames[day - 1],
        'isRestDay': isRestDay,
        'exercises': isRestDay
            ? <Map<String, dynamic>>[]
            : exercises.map((item) {
                return {
                  'name': item.exercise.name,
                  'description': item.exercise.description,
                  'sets': item.sets,
                  'reps': item.reps.toString(),
                  'restSeconds': item.restSeconds,
                  'instructions': item.exercise.instructions,
                };
              }).toList(),
      });
    }

    setState(() {
      _isSaving = true;
    });

    try {
      if (widget.template != null) {
        await WorkoutTemplateService.updateTemplate(
          templateId: widget.template!.id,
          name: name,
          description: _descriptionController.text.trim(),
          days: days,
        );
      } else {
        await WorkoutTemplateService.createTemplate(
          name: name,
          description: _descriptionController.text.trim(),
          days: days,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.template != null
                ? 'Workout template updated successfully.'
                : 'Workout template created successfully.',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _cardColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Main UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.template != null
              ? 'Edit Workout Template'
              : 'Create Workout Template',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBasicDetails(),
            const SizedBox(height: 24),
            _buildScheduleSection(),
            const SizedBox(height: 24),
            _buildExerciseSection(),
            const SizedBox(height: 24),
            _buildContinueButton(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Workout Details
  // ---------------------------------------------------------------------------

  Widget _buildBasicDetails() {
    return _sectionCard(
      title: 'Workout Details',
      icon: Icons.edit_note_rounded,
      child: Column(
        children: [
          _buildTextField(
            controller: _nameController,
            label: 'Workout Name',
            hint: 'e.g. Beginner Muscle Building',
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _descriptionController,
            label: 'Description',
            hint: 'Describe this workout plan...',
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Weekly Schedule UI
  // ---------------------------------------------------------------------------

  Widget _buildScheduleSection() {
    return _sectionCard(
      title: 'Weekly Schedule',
      icon: Icons.calendar_month_rounded,
      child: Column(
        children: [
          const Text(
            'Select a day to configure its exercises.',
            style: TextStyle(color: _mutedColor, fontSize: 12),
          ),
          const SizedBox(height: 14),
          for (int index = 0; index < 7; index++)
            _buildDayTile(index + 1),
        ],
      ),
    );
  }

  Widget _buildDayTile(int day) {
    final selected = _selectedDay == day;
    final rest = _isRestDay[day - 1];
    final count = _selectedExercises[day]?.length ?? 0;

    return InkWell(
      onTap: () => _changeDay(day),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected
              ? _accentColor.withValues(alpha: 0.12)
              : const Color(0xFF1A3045),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? _accentColor : _borderColor,
          ),
        ),
        child: Row(
          children: [
            Icon(
              rest
                  ? Icons.hotel_rounded
                  : Icons.fitness_center_rounded,
              color: selected ? _accentColor : _mutedColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _dayNames[day - 1],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    rest ? 'Rest Day' : '$count exercises selected',
                    style: const TextStyle(
                      color: _mutedColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Checkbox(
              value: rest,
              activeColor: _accentColor,
              onChanged: (_) => _toggleRestDay(day),
            ),
            const Text(
              'Rest',
              style: TextStyle(color: _mutedColor, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Exercise Section
  // ---------------------------------------------------------------------------

  Widget _buildExerciseSection() {
    final selected = _selectedExercises[_selectedDay] ?? [];

    return _sectionCard(
      title: '${_dayNames[_selectedDay - 1]} Exercises',
      icon: Icons.fitness_center_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isRestDay[_selectedDay - 1])
            const Text(
              'This is a rest day. Select another day to add exercises.',
              style: TextStyle(color: _mutedColor),
            )
          else ...[
            _buildSelectedExercises(selected),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _openExercisePicker,
                icon: const Icon(Icons.add),
                label: const Text('Add Exercises from Library'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _accentColor,
                  side: const BorderSide(color: _accentColor),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectedExercises(
    List<ConfiguredExercise> exercises,
  ) {
    if (exercises.isEmpty) {
      return const Text(
        'No exercises selected for this day.',
        style: TextStyle(color: _mutedColor, fontSize: 13),
      );
    }

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: exercises.length,
      onReorderItem: _reorderExercises,
      itemBuilder: (context, index) {
        final item = exercises[index];
        final exercise = item.exercise;

        return Container(
          key: ValueKey('$_selectedDay-${exercise.id}'),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A3045),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: _borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: const Icon(
                      Icons.drag_indicator,
                      color: _mutedColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.fitness_center,
                    color: _accentColor,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${exercise.category} · ${exercise.muscleGroup.join(', ')}',
                          style: const TextStyle(
                            color: _mutedColor,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _removeExercise(
                      _selectedDay,
                      exercise.id,
                    ),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
              const Divider(color: _borderColor, height: 22),
              Row(
                children: [
                  Expanded(
                    child: _buildConfigField(
                      label: 'Sets',
                      initialValue: item.sets,
                      minValue: 1,
                      onChanged: (value) {
                        item.sets = value;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildConfigField(
                      label: 'Reps',
                      initialValue: item.reps,
                      minValue: 1,
                      onChanged: (value) {
                        item.reps = value;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildConfigField(
                      label: 'Rest (sec)',
                      initialValue: item.restSeconds,
                      minValue: 0,
                      onChanged: (value) {
                        item.restSeconds = value;
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConfigField({
    required String label,
    required int initialValue,
    required int minValue,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _mutedColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          key: ValueKey('$label-$initialValue-$_selectedDay'),
          initialValue: initialValue.toString(),
          keyboardType: TextInputType.number,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: _cardColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: _borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: _borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(color: _accentColor),
            ),
          ),
          onChanged: (text) {
            final parsed = int.tryParse(text);

            if (parsed != null && parsed >= minValue) {
              onChanged(parsed);
            } else {
              onChanged(-1);
            }
          },
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Exercise Picker
  // ---------------------------------------------------------------------------

  Future<void> _openExercisePicker() async {
    if (_isRestDay[_selectedDay - 1]) return;

    _exerciseSearchController.clear();

    setState(() {
      _selectedCategory = 'All';
      _applyExerciseFilters();
    });

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void refreshFilters() {
              _applyExerciseFilters();
              setSheetState(() {});
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.78,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Exercise Library',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                Navigator.pop(sheetContext),
                            icon: const Icon(
                              Icons.close,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Select exercises for ${_dayNames[_selectedDay - 1]}',
                        style: const TextStyle(
                          color: _mutedColor,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _exerciseSearchController,
                        onChanged: (_) => refreshFilters(),
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration(
                          'Search exercises...',
                          prefixIcon: const Icon(
                            Icons.search,
                            color: _mutedColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 40,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: _categories.map((category) {
                            final isSelected =
                                _selectedCategory == category;

                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(category),
                                selected: isSelected,
                                selectedColor: _accentColor,
                                backgroundColor:
                                    const Color(0xFF1A3045),
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : _mutedColor,
                                ),
                                onSelected: (_) {
                                  _selectedCategory = category;
                                  refreshFilters();
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: _buildExercisePickerList(setSheetState),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(sheetContext),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _accentColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                          child: Text(
                            'Done (${_selectedExercises[_selectedDay]!.length} selected)',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (mounted) setState(() {});
  }

  Widget _buildExercisePickerList(StateSetter setSheetState) {
    if (_isLibraryLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _accentColor),
      );
    }

    if (_libraryError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _libraryError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _mutedColor),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () async {
                await _loadExercises();
                setSheetState(() {});
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_filteredExercises.isEmpty) {
      return const Center(
        child: Text(
          'No exercises found.',
          style: TextStyle(color: _mutedColor),
        ),
      );
    }

    return ListView.builder(
      itemCount: _filteredExercises.length,
      itemBuilder: (context, index) {
        final exercise = _filteredExercises[index];

        final isSelected = _isExerciseSelected(
          _selectedDay,
          exercise.id,
        );

        return CheckboxListTile(
          value: isSelected,
          activeColor: _accentColor,
          checkColor: Colors.white,
          onChanged: (_) {
            _toggleExercise(exercise);
            setSheetState(() {});
          },
          title: Text(
            exercise.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            '${exercise.category} · ${exercise.muscleGroup.join(', ')}',
            style: const TextStyle(
              color: _mutedColor,
              fontSize: 11,
            ),
          ),
          secondary: const Icon(
            Icons.fitness_center,
            color: _accentColor,
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Continue / Save Button
  // ---------------------------------------------------------------------------

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _validateAndContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: _accentColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              _accentColor.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: _isSaving
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                widget.template != null
                    ? 'Save Changes'
                    : 'Continue to Member Assignment',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Reusable UI Components
  // ---------------------------------------------------------------------------

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: _accentColor, size: 22),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _mutedColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: _inputDecoration(hint),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(
    String hint, {
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _mutedColor),
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: const Color(0xFF1A3045),
      contentPadding: const EdgeInsets.all(14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: _accentColor),
      ),
    );
  }
}