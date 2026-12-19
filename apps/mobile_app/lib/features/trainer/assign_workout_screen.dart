
import 'package:material_ui/material_ui.dart';

import 'trainer_member_model.dart';
import 'trainer_members_service.dart';
import 'workout_template_model.dart';
import 'workout_template_service.dart';

class AssignWorkoutScreen extends StatefulWidget {
  const AssignWorkoutScreen({super.key});

  @override
  State<AssignWorkoutScreen> createState() =>
      _AssignWorkoutScreenState();
}

class _AssignWorkoutScreenState extends State<AssignWorkoutScreen> {
  static const Color _background = Color(0xFF07111D);
  static const Color _cardColor = Color(0xFF102438);
  static const Color _borderColor = Color(0xFF26394B);
  static const Color _mutedColor = Color(0xFFADB9C8);
  static const Color _accentColor = Color(0xFFFF762D);

  final TrainerMembersService _membersService =
      TrainerMembersService();

  List<TrainerMemberModel> _members = [];
  List<WorkoutTemplate> _templates = [];

  TrainerMemberModel? _selectedMember;
  WorkoutTemplate? _selectedTemplate;
  DateTime? _startDate;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAssignmentData();
  }

  Future<void> _loadAssignmentData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _membersService.getMyMembers(status: 'ACTIVE'),
        WorkoutTemplateService.getTemplates(limit: 100),
      ]);

      if (!mounted) return;

      setState(() {
        _members = results[0] as List<TrainerMemberModel>;

        final templateResponse =
            results[1] as WorkoutTemplateListResponse;

        _templates = templateResponse.templates
            .where((template) => template.isActive)
            .toList();

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _selectStartDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: _accentColor,
              surface: _cardColor,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null && mounted) {
      setState(() {
        _startDate = selected;
      });
    }
  }

  void _confirmAssignment() {
    if (_selectedMember == null) {
      _showMessage('Please select a member.');
      return;
    }

    if (_selectedTemplate == null) {
      _showMessage('Please select a workout template.');
      return;
    }

    if (_startDate == null) {
      _showMessage('Please select assignment start date.');
      return;
    }

    if (_selectedTemplate!.days.isEmpty) {
      _showMessage('Selected template has no workout schedule.');
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _cardColor,
          title: const Text(
            'Confirm Assignment',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Member: ${_selectedMember!.fullName}\n'
            'Template: ${_selectedTemplate!.name}\n'
            'Start Date: ${_formatDate(_startDate!)}\n\n'
            'Are you ready to proceed?',
            style: const TextStyle(
              color: _mutedColor,
              height: 1.6,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _showMessage(
                  'Assignment details validated. '
                  'API integration is pending in Day 6.',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Assign Workout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: _accentColor,
              ),
            )
          : _errorMessage != null
              ? _buildError()
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 22),
          _buildMemberSection(),
          const SizedBox(height: 20),
          _buildTemplateSection(),
          if (_selectedTemplate != null) ...[
            const SizedBox(height: 20),
            _buildTemplatePreview(),
          ],
          const SizedBox(height: 20),
          _buildDateSection(),
          const SizedBox(height: 28),
          _buildConfirmButton(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.assignment_rounded,
            color: _accentColor,
            size: 30,
          ),
          SizedBox(height: 12),
          Text(
            'Assign Workout Plan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Select your assigned member, choose a workout '
            'template and set its starting date.',
            style: TextStyle(
              color: _mutedColor,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberSection() {
    return _sectionCard(
      title: 'Select Member',
      icon: Icons.person_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_members.isEmpty)
            const Text(
              'No active assigned members found.',
              style: TextStyle(color: _mutedColor),
            )
          else
            DropdownButtonFormField<String>(
              value: _selectedMember?.id,
              isExpanded: true,
              dropdownColor: _cardColor,
              decoration: _inputDecoration(
                'Choose a member',
              ),
              style: const TextStyle(color: Colors.white),
              items: _members.map((member) {
                return DropdownMenuItem<String>(
                  value: member.id,
                  child: Text(
                    member.fullName.isEmpty
                        ? 'Unnamed Member'
                        : member.fullName,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (id) {
                setState(() {
                  _selectedMember = _members.firstWhere(
                    (member) => member.id == id,
                  );
                });
              },
            ),
          if (_selectedMember != null) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.badge_outlined,
              'Member ID',
              _selectedMember!.memberCode,
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.phone_outlined,
              'Mobile',
              _selectedMember!.mobile,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTemplateSection() {
    return _sectionCard(
      title: 'Select Workout Template',
      icon: Icons.fitness_center_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_templates.isEmpty)
            const Text(
              'No active workout templates available.',
              style: TextStyle(color: _mutedColor),
            )
          else
            DropdownButtonFormField<String>(
              value: _selectedTemplate?.id,
              isExpanded: true,
              dropdownColor: _cardColor,
              decoration: _inputDecoration(
                'Choose a workout template',
              ),
              style: const TextStyle(color: Colors.white),
              items: _templates.map((template) {
                return DropdownMenuItem<String>(
                  value: template.id,
                  child: Text(
                    template.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (id) {
                setState(() {
                  _selectedTemplate = _templates.firstWhere(
                    (template) => template.id == id,
                  );
                });
              },
            ),
          if (_selectedTemplate != null) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.calendar_view_week,
              'Workout Days',
              '${_selectedTemplate!.totalWorkoutDays}',
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.fitness_center,
              'Total Exercises',
              '${_selectedTemplate!.totalExercises}',
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              Icons.person_outline,
              'Created By',
              _selectedTemplate!.createdByName,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTemplatePreview() {
    final template = _selectedTemplate!;

    return _sectionCard(
      title: 'Weekly Schedule Preview',
      icon: Icons.calendar_month_rounded,
      child: Column(
        children: template.days.map((day) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A3045),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        day.dayName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      day.isRestDay
                          ? 'REST DAY'
                          : '${day.exercises.length} Exercises',
                      style: const TextStyle(
                        color: _accentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (!day.isRestDay) ...[
                  const SizedBox(height: 10),
                  ...day.exercises.map((exercise) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.fitness_center,
                            color: _mutedColor,
                            size: 15,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              exercise.name,
                              style: const TextStyle(
                                color: _mutedColor,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            '${exercise.sets} × ${exercise.reps}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDateSection() {
    return _sectionCard(
      title: 'Assignment Start Date',
      icon: Icons.event_available_rounded,
      child: InkWell(
        onTap: _selectStartDate,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFF1A3045),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: _startDate == null
                  ? _borderColor
                  : _accentColor,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month,
                color: _accentColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _startDate == null
                      ? 'Select Start Date'
                      : _formatDate(_startDate!),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: _mutedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _members.isEmpty || _templates.isEmpty
            ? null
            : _confirmAssignment,
        icon: const Icon(Icons.check_circle_outline),
        label: const Text(
          'Confirm Workout Assignment',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _accentColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _borderColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(icon, color: _mutedColor, size: 17),
        const SizedBox(width: 9),
        Text(
          '$label: ',
          style: const TextStyle(
            color: _mutedColor,
            fontSize: 12,
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? 'Not available' : value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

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
              Icon(icon, color: _accentColor, size: 21),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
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

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _mutedColor),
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

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off,
              color: Colors.orangeAccent,
              size: 48,
            ),
            const SizedBox(height: 14),
            const Text(
              'Unable to Load Assignment Data',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _mutedColor),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadAssignmentData,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
