
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_client.dart';
import 'create_workout_template_screen.dart';
import 'workout_template_model.dart';
import 'workout_template_service.dart';

class WorkoutTemplateListScreen extends StatefulWidget {
  const WorkoutTemplateListScreen({super.key});

  @override
  State<WorkoutTemplateListScreen> createState() =>
      _WorkoutTemplateListScreenState();
}

class _WorkoutTemplateListScreenState
    extends State<WorkoutTemplateListScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  WorkoutTemplateListResponse? _result;
  String? _currentUserId;

  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;

  int _currentPage = 1;
  final int _limit = 20;

  static const Color _background = Color(0xFF07111D);
  static const Color _cardColor = Color(0xFF102438);
  static const Color _borderColor = Color(0xFF26394B);
  static const Color _mutedColor = Color(0xFFADB9C8);
  static const Color _accentColor = Color(0xFFFF762D);

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplates({bool refresh = false}) async {
    if (_isLoadingMore) return;

    if (refresh) {
      _currentPage = 1;
    }

    setState(() {
      _isLoading = _result == null;
      _isLoadingMore = _result != null && !refresh;
      _errorMessage = null;
    });

    try {
      final userId = await ApiClient.getUserId();

      final response = await WorkoutTemplateService.getTemplates(
        search: _searchController.text.trim(),
        page: _currentPage,
        limit: _limit,
      );

      if (!mounted) return;

      setState(() {
        _currentUserId = userId;

        if (_currentPage == 1) {
          _result = response;
        } else {
          final existing = _result?.templates ?? [];

          _result = WorkoutTemplateListResponse(
            templates: [...existing, ...response.templates],
            pagination: response.pagination,
          );
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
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

  Future<void> _searchTemplates(String value) async {
    _currentPage = 1;
    await _loadTemplates(refresh: true);
  }

  Future<void> _loadMore() async {
    final pagination = _result?.pagination;

    if (pagination == null ||
        _currentPage >= pagination.totalPages ||
        _isLoadingMore) {
      return;
    }

    _currentPage++;
    await _loadTemplates();
  }

  bool _canEditTemplate(WorkoutTemplate template) {
    final currentUserId = _currentUserId;

    if (currentUserId == null || currentUserId.isEmpty) {
      return false;
    }

    return template.createdBy == currentUserId;
  }

  Future<void> _openDetails(WorkoutTemplate template) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutTemplateDetailsScreen(
          templateId: template.id,
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      _currentPage = 1;
      await _loadTemplates(refresh: true);
    }
  }

  Future<void> _openCreateTemplate() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateWorkoutTemplateScreen(),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      _currentPage = 1;
      await _loadTemplates(refresh: true);
    }
  }

  Future<void> _openEditTemplate(
    WorkoutTemplate template,
  ) async {
    if (!_canEditTemplate(template)) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateWorkoutTemplateScreen(
          template: template,
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      _currentPage = 1;
      await _loadTemplates(refresh: true);
    }
  }

  String _creatorLabel(WorkoutTemplate template) {
    if (template.isCreatedByBranchAdmin) {
      return 'Branch Admin Template';
    }

    if (template.isCreatedByTrainer) {
      return 'Trainer Template';
    }

    return 'Workout Template';
  }

  @override
  Widget build(BuildContext context) {
    final templates = _result?.templates ?? [];

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Workout Templates',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              onSubmitted: _searchTemplates,
              decoration: InputDecoration(
                hintText: 'Search workout templates...',
                hintStyle: const TextStyle(color: _mutedColor),
                prefixIcon: const Icon(
                  Icons.search,
                  color: _mutedColor,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.arrow_forward,
                    color: _accentColor,
                  ),
                  onPressed: () =>
                      _searchTemplates(_searchController.text),
                ),
                filled: true,
                fillColor: _cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: _borderColor,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: _borderColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: _accentColor,
                  ),
                ),
              ),
              onChanged: (value) {
                if (value.isEmpty) {
                  _searchTemplates('');
                }
              },
            ),
          ),
          Expanded(
            child: _buildContent(templates),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'createWorkoutTemplateFab',
        onPressed: _openCreateTemplate,
        backgroundColor: _accentColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Create Template',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButtonLocation:
          FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildContent(List<WorkoutTemplate> templates) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: _accentColor,
        ),
      );
    }

    if (_errorMessage != null && _result == null) {
      return _buildError();
    }

    if (templates.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadTemplates(refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Icon(
              Icons.fitness_center,
              size: 55,
              color: _mutedColor,
            ),
            SizedBox(height: 16),
            Center(
              child: Text(
                'No workout templates available',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
            SizedBox(height: 8),
            Center(
              child: Text(
                'Workout templates will appear here.',
                style: TextStyle(color: _mutedColor),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadTemplates(refresh: true),
      color: _accentColor,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        itemCount: templates.length + 1,
        itemBuilder: (context, index) {
          if (index == templates.length) {
            final pagination = _result?.pagination;

            final hasMore = pagination != null &&
                _currentPage < pagination.totalPages;

            if (!hasMore) {
              return const SizedBox(height: 20);
            }

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: _isLoadingMore
                    ? const CircularProgressIndicator(
                        color: _accentColor,
                      )
                    : OutlinedButton(
                        onPressed: _loadMore,
                        child: const Text('Load More'),
                      ),
              ),
            );
          }

          return _buildTemplateCard(templates[index]);
        },
      ),
    );
  }

  Widget _buildTemplateCard(WorkoutTemplate template) {
    return Card(
      color: _cardColor,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openDetails(template),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.fitness_center,
                    color: _accentColor,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      template.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (_canEditTemplate(template))
                    IconButton(
                      tooltip: 'Edit Template',
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: _accentColor,
                      ),
                      onPressed: () =>
                          _openEditTemplate(template),
                    ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: _mutedColor,
                    size: 16,
                  ),
                ],
              ),
              if (template.description != null &&
                  template.description!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  template.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _mutedColor,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _infoChip(
                    Icons.calendar_today,
                    '${template.totalWorkoutDays} Days',
                  ),
                  _infoChip(
                    Icons.list_alt,
                    '${template.totalExercises} Exercises',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: _borderColor),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 16,
                    color: _mutedColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      template.createdByName,
                      style: const TextStyle(
                        color: _mutedColor,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _creatorLabel(template),
                      style: const TextStyle(
                        color: _accentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3045),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: _accentColor,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.redAccent,
              size: 45,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _mutedColor),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadTemplates(refresh: true),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// Workout Template Details Screen
// ------------------------------------------------------------

class WorkoutTemplateDetailsScreen extends StatefulWidget {
  final String templateId;

  const WorkoutTemplateDetailsScreen({
    super.key,
    required this.templateId,
  });

  @override
  State<WorkoutTemplateDetailsScreen> createState() =>
      _WorkoutTemplateDetailsScreenState();
}

class _WorkoutTemplateDetailsScreenState
    extends State<WorkoutTemplateDetailsScreen> {
  WorkoutTemplate? _template;
  String? _currentUserId;

  bool _isLoading = true;
  String? _errorMessage;

  static const Color _background = Color(0xFF07111D);
  static const Color _cardColor = Color(0xFF102438);
  static const Color _borderColor = Color(0xFF26394B);
  static const Color _mutedColor = Color(0xFFADB9C8);
  static const Color _accentColor = Color(0xFFFF762D);

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  bool get _canEdit {
    final userId = _currentUserId;
    final template = _template;

    if (userId == null || userId.isEmpty || template == null) {
      return false;
    }

    return template.createdBy == userId;
  }

  Future<void> _loadDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userId = await ApiClient.getUserId();

      final result =
          await WorkoutTemplateService.getTemplateById(
        widget.templateId,
      );

      if (!mounted) return;

      setState(() {
        _currentUserId = userId;
        _template = result;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _editTemplate() async {
    final template = _template;

    if (template == null || !_canEdit) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateWorkoutTemplateScreen(
          template: template,
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await _loadDetails();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Template Details'),
        actions: [
          if (_canEdit)
            IconButton(
              tooltip: 'Edit Template',
              onPressed: _editTemplate,
              icon: const Icon(
                Icons.edit_outlined,
                color: _accentColor,
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: _accentColor,
              ),
            )
          : _errorMessage != null
              ? _buildError()
              : _buildDetails(),
    );
  }

  Widget _buildDetails() {
    final template = _template!;

    return RefreshIndicator(
      onRefresh: _loadDetails,
      color: _accentColor,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (template.description != null &&
                    template.description!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    template.description!,
                    style: const TextStyle(
                      color: _mutedColor,
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Created by: ${template.createdByName}',
                  style: const TextStyle(
                    color: _mutedColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${template.totalWorkoutDays} Workout Days  •  '
                  '${template.totalExercises} Exercises',
                  style: const TextStyle(
                    color: _accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (final day in template.days) ...[
            _buildDayCard(day),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _buildDayCard(WorkoutTemplateDay day) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  day.title?.isNotEmpty == true
                      ? day.title!
                      : day.dayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (day.isRestDay)
                const Text(
                  'REST DAY',
                  style: TextStyle(
                    color: _accentColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          if (day.trainerNotes != null &&
              day.trainerNotes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              day.trainerNotes!,
              style: const TextStyle(
                color: _mutedColor,
                fontSize: 12,
              ),
            ),
          ],
          if (!day.isRestDay && day.exercises.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (int i = 0; i < day.exercises.length; i++)
              _buildExercise(day.exercises[i], i + 1),
          ],
          if (!day.isRestDay && day.exercises.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'No exercises added.',
                style: TextStyle(color: _mutedColor),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildExercise(
    WorkoutTemplateExercise exercise,
    int index,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3045),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index. ${exercise.name}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _exerciseInfo('${exercise.sets} Sets'),
              _exerciseInfo('${exercise.reps} Reps'),
              _exerciseInfo('${exercise.restSeconds}s Rest'),
            ],
          ),
          if (exercise.description != null &&
              exercise.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              exercise.description!,
              style: const TextStyle(
                color: _mutedColor,
                fontSize: 12,
              ),
            ),
          ],
          if (exercise.instructions != null &&
              exercise.instructions!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Instructions: ${exercise.instructions}',
              style: const TextStyle(
                color: _mutedColor,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _exerciseInfo(String value) {
    return Text(
      value,
      style: const TextStyle(
        color: _accentColor,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage ?? 'Unable to load template.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _mutedColor),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDetails,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
