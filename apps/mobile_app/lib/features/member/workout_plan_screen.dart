
import 'package:material_ui/material_ui.dart';

import 'workout_model.dart';
import 'workout_service.dart';


class WorkoutPlanScreen extends StatefulWidget {
  const WorkoutPlanScreen({super.key});

  @override
  State<WorkoutPlanScreen> createState() => _WorkoutPlanScreenState();
}

class _WorkoutPlanScreenState extends State<WorkoutPlanScreen> {
  late Future<WorkoutPlan?> _workoutFuture;
  bool _initialProgressLoaded = false;



  DateTime _selectedDate = DateTime.now();
  bool _progressLoading = false;
  final Set<String> _completedExercises = {};
  final Set<String> _savingExercises = {};

  static const Color navy = Color(0xFF101C35);
  static const Color orange = Color(0xFFFF8A35);
  static const Color background = Color(0xFFF5F6FA);

  static const List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _loadWorkout();
  }

  void _loadWorkout() {
    _workoutFuture = WorkoutService.getMyWorkoutPlan();
  }

  String _dateKey(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }

  String _exerciseKey(int day, String exerciseId) {
    return '${day}_$exerciseId';
  }

  Future<void> _loadProgress() async {
    if (!mounted) return;

    setState(() {
      _progressLoading = true;
    });

    try {
      final response = await WorkoutService.getMyWorkoutProgress(
        _dateKey(_selectedDate),
      );

      if (!mounted) return;

      setState(() {
        _completedExercises.clear();

        for (final item in response.exerciseProgress) {
          if (item.isCompleted) {
            _completedExercises.add(
              _exerciseKey(item.dayOfWeek, item.exerciseId),
            );
          }
        }
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load saved workout progress.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _progressLoading = false;
        });
      }
    }
  }

  Future<void> _refresh() async {
    setState(_loadWorkout);

    try {
      final plan = await _workoutFuture;

      if (plan != null && mounted) {
        await _loadProgress();
      }
    } catch (_) {
      // FutureBuilder displays the error.
    }
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: navy,
              secondary: orange,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() {
      _selectedDate = selected;
      _completedExercises.clear();
    });

    await _loadProgress();
  }


void _selectWorkoutDay(int dayOfWeek) {
  final currentDate = DateTime(
    _selectedDate.year,
    _selectedDate.month,
    _selectedDate.day,
  );

  final monday = currentDate.subtract(
    Duration(days: currentDate.weekday - 1),
  );

  final selectedDay = monday.add(
    Duration(days: dayOfWeek - 1),
  );

  if (selectedDay.isAfter(DateTime.now())) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Future workout dates are not available yet.'),
      ),
    );
    return;
  }

  setState(() {
    _selectedDate = selectedDay;
    _completedExercises.clear();
  });

  _loadProgress();
}


  Future<void> _toggleExercise(
    int dayOfWeek,
    WorkoutExercise exercise,
    bool isCompleted,
  ) async {
    if (exercise.id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exercise ID is missing. Please refresh the plan.'),
        ),
      );
      return;
    }

    final key = _exerciseKey(dayOfWeek, exercise.id);

    if (_savingExercises.contains(key)) return;

    final wasCompleted = _completedExercises.contains(key);

    setState(() {
      if (isCompleted) {
        _completedExercises.add(key);
      } else {
        _completedExercises.remove(key);
      }

      _savingExercises.add(key);
    });

    try {
      await WorkoutService.updateExerciseProgress(
        dayOfWeek: dayOfWeek,
        exerciseId: exercise.id,
        sessionDate: _dateKey(_selectedDate),
        isCompleted: isCompleted,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        if (wasCompleted) {
          _completedExercises.add(key);
        } else {
          _completedExercises.remove(key);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Progress could not be saved. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingExercises.remove(key);
        });
      }
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not specified';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _dayName(int day) {
    if (day < 1 || day > 7) return 'Day $day';
    return weekdays[day - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Workout Plan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),
      body: FutureBuilder<WorkoutPlan?>(
        future: _workoutFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: orange),
            );
          }

          if (snapshot.hasError) {
            return _buildError();
          }

final plan = snapshot.data;

if (plan == null) {
  return _buildEmpty();
}

if (!_initialProgressLoaded) {
  _initialProgressLoaded = true;

  WidgetsBinding.instance.addPostFrameCallback((_) {
    _loadProgress();
  });
}

          return RefreshIndicator(
            color: orange,
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _buildPlanHeader(plan),
                const SizedBox(height: 18),
                _buildTrainerCard(plan.trainer),
                const SizedBox(height: 22),
                _buildDateSelector(),
                const SizedBox(height: 12),
                _buildWeekdaySelector(plan),
                const SizedBox(height: 14),
                _buildProgressSummary(plan),
                const SizedBox(height: 24),
                _buildSectionTitle(
                  'Weekly Workout Schedule',
                  '${plan.days.length} days assigned',
                ),
                const SizedBox(height: 12),
                if (plan.days.isEmpty)
                  _buildInfoCard(
                    'No workout days have been added yet.',
                    Icons.calendar_today_outlined,
                  ),
                ...plan.days.map(_buildWorkoutDay),
                const SizedBox(height: 20),
                _buildInfoCard(
                  'Follow your trainer’s instructions and maintain '
                  'proper form during every exercise.',
                  Icons.tips_and_updates_outlined,
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDateSelector() {
    return InkWell(
      onTap: _selectDate,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_month, color: orange),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'WORKOUT DATE',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _dateKey(_selectedDate),
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: navy),
          ],
        ),
      ),
    );
  }



Widget _buildWeekdaySelector(WorkoutPlan plan) {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: plan.days.map((day) {
        final selected = day.dayOfWeek == _selectedDate.weekday;

        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(_dayName(day.dayOfWeek)),
            selected: selected,
            selectedColor: navy,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected ? Colors.white : navy,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            onSelected: (_) {
              _selectWorkoutDay(day.dayOfWeek);
            },
          ),
        );
      }).toList(),
    ),
  );
}


  Widget _buildProgressSummary(WorkoutPlan plan) {
    final exercises = plan.days
        .where((day) => !day.isRestDay)
        .expand((day) => day.exercises)
        .toList();

    final total = exercises.length;

    final completed = exercises.where((exercise) {
      final day = plan.days.firstWhere(
        (day) => day.exercises.any((item) => item.id == exercise.id),
      );

      return _completedExercises.contains(
        _exerciseKey(day.dayOfWeek, exercise.id),
      );
    }).length;

    final percentage = total == 0 ? 0.0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daily Progress',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              if (_progressLoading)
                const SizedBox(
                  height: 17,
                  width: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: orange,
                  ),
                )
              else
                Text(
                  '$completed / $total Completed',
                  style: const TextStyle(
                    color: orange,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 9,
              backgroundColor: background,
              valueColor: const AlwaysStoppedAnimation<Color>(orange),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            total == 0
                ? 'No exercises assigned'
                : '${(percentage * 100).round()}% workout completed',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanHeader(WorkoutPlan plan) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.15),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.fitness_center, color: orange, size: 26),
              const Spacer(),
              _statusChip(plan.status, Colors.green),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            plan.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (plan.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              plan.description,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _dateInfo('START DATE', _formatDate(plan.startDate)),
              ),
              Expanded(
                child: _dateInfo('END DATE', _formatDate(plan.endDate)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dateInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildTrainerCard(WorkoutTrainer trainer) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: orange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.person, color: orange, size: 27),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR TRAINER',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  trainer.name.isNotEmpty
                      ? trainer.name
                      : 'Trainer details unavailable',
                  style: const TextStyle(
                    color: navy,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (trainer.mobile.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    trainer.mobile,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.verified_user_outlined, color: Colors.green),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildWorkoutDay(WorkoutDay day) {
    final isRest = day.isRestDay;
    final isSelectedDay = day.dayOfWeek == _selectedDate.weekday;
    final completed = day.exercises.where((exercise) {
      return _completedExercises.contains(
        _exerciseKey(day.dayOfWeek, exercise.id),
      );
    }).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
color: isSelectedDay
    ? const Color(0xFFFFF5EC)
    : Colors.white,
borderRadius: BorderRadius.circular(16),
border: Border.all(
  color: isSelectedDay ? orange : Colors.grey.shade200,
  width: isSelectedDay ? 1.5 : 1,
),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: isRest
                      ? Colors.green.withValues(alpha: 0.12)
                      : orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  isRest ? Icons.self_improvement : Icons.fitness_center,
                  color: isRest ? Colors.green : orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dayName(day.dayOfWeek),
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      day.title,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
             Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    if (isSelectedDay)
      _statusChip('SELECTED', navy),
    if (isSelectedDay)
      const SizedBox(width: 5),
    if (isRest)
      _statusChip('REST DAY', Colors.green)
    else
      _statusChip(
        '$completed/${day.exercises.length} DONE',
        orange,
      ),
  ],
),
            ],
          ),
          if (isRest) ...[
            const SizedBox(height: 15),
            _buildInfoCard(
              'Recovery day. Let your muscles rest and recover.',
              Icons.spa_outlined,
            ),
          ] else ...[
            const SizedBox(height: 15),
            if (day.exercises.isEmpty)
              const Text(
                'No exercises added for this day.',
                style: TextStyle(color: Colors.black54),
              ),
            ...day.exercises.asMap().entries.map(
              (entry) => _buildExercise(
                entry.key + 1,
                day,
                entry.value,
              ),
            ),
          ],
          if (day.trainerNotes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5EC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.sticky_note_2_outlined,
                    color: orange,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Trainer note: ${day.trainerNotes}',
                      style: const TextStyle(
                        color: navy,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExercise(
    int number,
    WorkoutDay day,
    WorkoutExercise exercise,
  ) {
    final key = _exerciseKey(day.dayOfWeek, exercise.id);
    final isCompleted = _completedExercises.contains(key);
    final isSaving = _savingExercises.contains(key);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCompleted
            ? Colors.green.withValues(alpha: 0.06)
            : background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCompleted
              ? Colors.green.withValues(alpha: 0.3)
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 27,
                width: 27,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: navy,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  exercise.name,
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    decoration: isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
              ),
              if (isSaving)
                const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: orange,
                  ),
                )
              else
                Checkbox(
                  value: isCompleted,
                  activeColor: Colors.green,
                  onChanged: (value) {
                    if (value != null) {
                      _toggleExercise(day.dayOfWeek, exercise, value);
                    }
                  },
                ),
            ],
          ),
          if (exercise.description.isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(
              exercise.description,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _exerciseTag('${exercise.sets} Sets', Icons.repeat),
              _exerciseTag('${exercise.reps} Reps', Icons.fitness_center),
              _exerciseTag(
                '${exercise.restSeconds}s Rest',
                Icons.timer_outlined,
              ),
            ],
          ),
          if (exercise.instructions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Instructions: ${exercise.instructions}',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _exerciseTag(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: orange),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoCard(String message, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 65,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 18),
            const Text(
              'No Workout Plan Yet',
              style: TextStyle(
                color: navy,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Your trainer has not assigned a workout plan yet. '
              'Please contact your gym trainer.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: orange,
              size: 55,
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to Load Workout Plan',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your internet connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
