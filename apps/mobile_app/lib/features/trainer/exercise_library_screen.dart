
import 'package:material_ui/material_ui.dart';

import 'exercise_model.dart';
import 'exercise_service.dart';
import 'create_exercise_screen.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() =>
      _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();

  ExerciseLibraryResponse? _library;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  String? _selectedCategory;
  String? _selectedMuscleGroup;

  int _page = 1;
  final int _limit = 20;

  List<Exercise> get _exercises => _library?.exercises ?? [];

  List<String> get _categories {
    return _exercises
        .map((e) => e.category.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> get _muscleGroups {
    return _exercises
        .expand((e) => e.muscleGroup)
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Open Create Exercise screen and refresh after successful creation.
  Future<void> _openCreateExercise() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateExerciseScreen(),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadExercises();
    }
  }

  Future<void> _loadExercises({bool reset = true}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _error = null;
        _page = 1;
      });
    } else {
      if (_isLoadingMore || !_hasMore) return;

      setState(() {
        _isLoadingMore = true;
      });
    }

    try {
      final result = await ExerciseService.getExercises(
        search: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        category: _selectedCategory,
        muscleGroup: _selectedMuscleGroup,
        page: reset ? 1 : _page + 1,
        limit: _limit,
      );

      if (!mounted) return;

      setState(() {
        if (reset) {
          _library = result;
          _page = 1;
        } else {
          final existing = _library?.exercises ?? [];

          _library = ExerciseLibraryResponse(
            exercises: [...existing, ...result.exercises],
            pagination: result.pagination,
          );

          _page++;
        }

        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _applyFilters() async {
    await _loadExercises();
  }

  bool get _hasMore {
    final pagination = _library?.pagination;
    if (pagination == null) return false;
    return _page < pagination.totalPages;
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _selectedMuscleGroup = null;
      _searchController.clear();
    });

    _loadExercises();
  }

  void _showExerciseDetails(Exercise exercise) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF102438),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    exercise.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _detailChip(exercise.category),
                      _detailChip(
                        exercise.scope == 'COMMON'
                            ? 'Common Exercise'
                            : 'Branch Exercise',
                      ),
                    ],
                  ),
                  if (exercise.description?.isNotEmpty == true) ...[
                    const SizedBox(height: 20),
                    _detailHeading('Description'),
                    const SizedBox(height: 6),
                    _detailText(exercise.description!),
                  ],
                  if (exercise.muscleGroup.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _detailHeading('Muscle Groups'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: exercise.muscleGroup
                          .map((item) => _detailChip(item))
                          .toList(),
                    ),
                  ],
                  if (exercise.equipment.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _detailHeading('Equipment'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: exercise.equipment
                          .map((item) => _detailChip(item))
                          .toList(),
                    ),
                  ],
                  if (exercise.instructions?.isNotEmpty == true) ...[
                    const SizedBox(height: 18),
                    _detailHeading('Instructions'),
                    const SizedBox(height: 8),
                    _detailText(exercise.instructions!),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailHeading(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFFF762D),
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _detailText(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFADB9C8),
        fontSize: 14,
        height: 1.5,
      ),
    );
  }

  Widget _detailChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF26394B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      style: const TextStyle(color: Colors.white),
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _applyFilters(),
      decoration: InputDecoration(
        hintText: 'Search exercises...',
        hintStyle: const TextStyle(color: Color(0xFFADB9C8)),
        prefixIcon: const Icon(
          Icons.search,
          color: Color(0xFFFF762D),
        ),
        suffixIcon: IconButton(
          onPressed: _applyFilters,
          icon: const Icon(
            Icons.arrow_forward,
            color: Color(0xFFFF762D),
          ),
        ),
        filled: true,
        fillColor: const Color(0xFF102438),
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF26394B)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF26394B)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFFF762D)),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildDropdown(
                hint: 'Category',
                value: _selectedCategory,
                items: _categories,
                onChanged: (value) {
                  setState(() => _selectedCategory = value);
                  _applyFilters();
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildDropdown(
                hint: 'Muscle Group',
                value: _selectedMuscleGroup,
                items: _muscleGroups,
                onChanged: (value) {
                  setState(() => _selectedMuscleGroup = value);
                  _applyFilters();
                },
              ),
            ),
          ],
        ),
        if (_selectedCategory != null ||
            _selectedMuscleGroup != null ||
            _searchController.text.isNotEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _clearFilters,
              child: const Text(
                'Clear filters',
                style: TextStyle(color: Color(0xFFFF762D)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      dropdownColor: const Color(0xFF102438),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF102438),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF26394B)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF26394B)),
        ),
      ),
      hint: Text(
        hint,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Color(0xFFADB9C8),
          fontSize: 12,
        ),
      ),
      items: [
        DropdownMenuItem<String>(
          value: null,
          child: Text('All $hint'),
        ),
        ...items.map(
          (item) => DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }

  Widget _buildExerciseCard(Exercise exercise) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF102438),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF26394B)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showExerciseDetails(exercise),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 76,
                  height: 76,
                  color: const Color(0xFF26394B),
                  child: exercise.imageUrl != null &&
                          exercise.imageUrl!.isNotEmpty
                      ? Image.network(
                          exercise.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _exercisePlaceholder(),
                        )
                      : _exercisePlaceholder(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      exercise.category,
                      style: const TextStyle(
                        color: Color(0xFFFF762D),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      exercise.muscleGroup.isEmpty
                          ? 'No muscle group specified'
                          : exercise.muscleGroup.join(', '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFADB9C8),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      exercise.scope == 'COMMON'
                          ? 'Common Library'
                          : 'Branch Library',
                      style: const TextStyle(
                        color: Color(0xFFADB9C8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFFADB9C8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _exercisePlaceholder() {
    return const Center(
      child: Icon(
        Icons.fitness_center,
        color: Color(0xFFFF762D),
        size: 30,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.fitness_center,
              color: Color(0xFFADB9C8),
              size: 55,
            ),
            const SizedBox(height: 14),
            const Text(
              'No exercises found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try changing your search or filters.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFADB9C8)),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _clearFilters,
              child: const Text(
                'Clear filters',
                style: TextStyle(color: Color(0xFFFF762D)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07111D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF07111D),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Exercise Library',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                _buildSearchBar(),
                const SizedBox(height: 12),
                _buildFilters(),
                if (!_isLoading && _library != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 10),
                      child: Text(
                        '${_library!.pagination.total} exercises available',
                        style: const TextStyle(
                          color: Color(0xFFADB9C8),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFFF762D),
                    ),
                  )
                : _error != null && _library == null
                    ? _buildErrorState()
                    : _exercises.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            color: const Color(0xFFFF762D),
                            onRefresh: () => _loadExercises(),
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                16, 4, 16, 90,
                              ),
                              itemCount:
                                  _exercises.length + (_hasMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == _exercises.length) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    child: Center(
                                      child: _isLoadingMore
                                          ? const CircularProgressIndicator(
                                              color: Color(0xFFFF762D),
                                            )
                                          : OutlinedButton(
                                              onPressed: () =>
                                                  _loadExercises(reset: false),
                                              child: const Text(
                                                'Load More',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                    ),
                                  );
                                }

                                return _buildExerciseCard(
                                  _exercises[index],
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),

      // Create Exercise button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateExercise,
        backgroundColor: const Color(0xFFFF762D),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Create Exercise',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.redAccent,
              size: 42,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load exercises',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFADB9C8),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadExercises(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
