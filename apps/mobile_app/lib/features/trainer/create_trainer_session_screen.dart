
import 'package:material_ui/material_ui.dart';

import 'trainer_member_model.dart';
import 'trainer_members_service.dart';
import 'trainer_session_service.dart';

class CreateTrainerSessionScreen extends StatefulWidget {
  const CreateTrainerSessionScreen({super.key});

  @override
  State<CreateTrainerSessionScreen> createState() =>
      _CreateTrainerSessionScreenState();
}

class _CreateTrainerSessionScreenState
    extends State<CreateTrainerSessionScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  final TrainerMembersService _membersService =
      TrainerMembersService();

  List<TrainerMemberModel> _members = [];
  TrainerMemberModel? _selectedMember;

  bool _isLoadingMembers = true;
  bool _isSaving = false;
  String? _memberError;

  DateTime? _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  String _sessionType = 'GENERAL';

  static const Color _background = Color(0xFF07111D);
  static const Color _cardColor = Color(0xFF102438);
  static const Color _borderColor = Color(0xFF26394B);
  static const Color _mutedColor = Color(0xFFADB9C8);
  static const Color _accentColor = Color(0xFFFF762D);

  static const Map<String, String> _sessionTypes = {
    'GENERAL': 'General Training',
    'PERSONAL_TRAINING': 'Personal Training',
    'STRENGTH_TRAINING': 'Strength Training',
    'CARDIO': 'Cardio',
    'FLEXIBILITY': 'Flexibility',
  };

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    _selectedDate = DateTime(now.year, now.month, now.day);
    _startTime = TimeOfDay.fromDateTime(
      now.add(const Duration(hours: 1)),
    );
    _endTime = TimeOfDay.fromDateTime(
      now.add(const Duration(hours: 2)),
    );

    _loadMembers();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadMembers() async {
    setState(() {
      _isLoadingMembers = true;
      _memberError = null;
    });

    try {
      final members = await _membersService.getMyMembers(
        page: 1,
        limit: 100,
        status: 'ACTIVE',
      );

      if (!mounted) return;

      setState(() {
        _members = members
            .where((member) => member.id.isNotEmpty)
            .toList();

        _isLoadingMembers = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _memberError = error.toString();
        _isLoadingMembers = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: _accentColor,
              surface: _cardColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedDate = selected;
      });
    }
  }

  Future<void> _pickTime({required bool isStart}) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: isStart
          ? (_startTime ?? TimeOfDay.now())
          : (_endTime ?? TimeOfDay.now()),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: _accentColor,
              surface: _cardColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isStart) {
        _startTime = selected;
      } else {
        _endTime = selected;
      }
    });
  }

  DateTime _combineDateAndTime(
    DateTime date,
    TimeOfDay time,
  ) {
    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return 'Select time';

    return time.format(context);
  }

  Future<void> _saveSession() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedMember == null) {
      _showMessage('Please select a member.');
      return;
    }

    if (_selectedDate == null ||
        _startTime == null ||
        _endTime == null) {
      _showMessage('Please select date and session timings.');
      return;
    }

    final startAt = _combineDateAndTime(
      _selectedDate!,
      _startTime!,
    );

    final endAt = _combineDateAndTime(
      _selectedDate!,
      _endTime!,
    );

    if (!endAt.isAfter(startAt)) {
      _showMessage('End time must be later than start time.');
      return;
    }

    if (!startAt.isAfter(DateTime.now())) {
      _showMessage('Please select a future session time.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await TrainerSessionService.createSession(
        memberId: _selectedMember!.id,
        title: _titleController.text.trim(),
        sessionType: _sessionType,
        startAt: startAt,
        endAt: endAt,
        notes: _notesController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Training session scheduled successfully.'),
          backgroundColor: Colors.green,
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

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _mutedColor),
      prefixIcon: Icon(icon, color: _accentColor),
      filled: true,
      fillColor: _cardColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _accentColor),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: _decoration(
          'Session Date',
          Icons.calendar_month,
        ),
        child: Text(
          _formatDate(_selectedDate),
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildTimeField({
    required String label,
    required TimeOfDay? time,
    required bool isStart,
  }) {
    return InkWell(
      onTap: () => _pickTime(isStart: isStart),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: _decoration(
          label,
          Icons.access_time,
        ),
        child: Text(
          _formatTime(time),
          style: const TextStyle(color: Colors.white),
        ),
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
          'Schedule Session',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoadingMembers
          ? const Center(
              child: CircularProgressIndicator(
                color: _accentColor,
              ),
            )
          : _memberError != null
              ? _buildMemberError()
              : _members.isEmpty
                  ? _buildNoMembers()
                  : _buildForm(),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('Member Information'),
          DropdownButtonFormField<TrainerMemberModel>(
            value: _selectedMember,
            dropdownColor: _cardColor,
            isExpanded: true,
            style: const TextStyle(color: Colors.white),
            decoration: _decoration(
              'Select Member',
              Icons.person_outline,
            ),
            hint: const Text(
              'Choose a member',
              style: TextStyle(color: _mutedColor),
            ),
            items: _members.map((member) {
              return DropdownMenuItem<TrainerMemberModel>(
                value: member,
                child: Text(
                  '${member.fullName} (${member.memberCode})',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (member) {
              setState(() {
                _selectedMember = member;
              });
            },
            validator: (value) {
              if (value == null) {
                return 'Please select a member.';
              }
              return null;
            },
          ),

          const SizedBox(height: 24),
          _buildSectionTitle('Session Details'),

          TextFormField(
            controller: _titleController,
            style: const TextStyle(color: Colors.white),
            maxLength: 120,
            decoration: _decoration(
              'Session Title',
              Icons.fitness_center,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Session title is required.';
              }
              return null;
            },
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: _sessionType,
            dropdownColor: _cardColor,
            style: const TextStyle(color: Colors.white),
            decoration: _decoration(
              'Session Type',
              Icons.category_outlined,
            ),
            items: _sessionTypes.entries.map((entry) {
              return DropdownMenuItem<String>(
                value: entry.key,
                child: Text(entry.value),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _sessionType = value;
                });
              }
            },
          ),

          const SizedBox(height: 24),
          _buildSectionTitle('Date & Time'),

          _buildDateField(),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildTimeField(
                  label: 'Start Time',
                  time: _startTime,
                  isStart: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTimeField(
                  label: 'End Time',
                  time: _endTime,
                  isStart: false,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          _buildSectionTitle('Additional Notes'),

          TextFormField(
            controller: _notesController,
            style: const TextStyle(color: Colors.white),
            maxLines: 4,
            maxLength: 1000,
            decoration: _decoration(
              'Session instructions (optional)',
              Icons.notes,
            ),
          ),

          const SizedBox(height: 28),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveSession,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.event_available),
              label: Text(
                _isSaving
                    ? 'Scheduling...'
                    : 'Schedule Session',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberError() {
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
              _memberError ?? 'Unable to load members.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _mutedColor),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadMembers,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoMembers() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.groups_outlined,
              color: _mutedColor,
              size: 55,
            ),
            const SizedBox(height: 16),
            const Text(
              'No active members available',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Assign active members to your trainer account first.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _mutedColor),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _loadMembers,
              child: const Text('Refresh Members'),
            ),
          ],
        ),
      ),
    );
  }
}
