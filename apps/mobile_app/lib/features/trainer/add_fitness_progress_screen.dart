
import 'package:material_ui/material_ui.dart';

import 'trainer_member_model.dart';
import 'trainer_members_service.dart';
import 'fitness_progress_service.dart';

class AddFitnessProgressScreen extends StatefulWidget {
  const AddFitnessProgressScreen({super.key});

  @override
  State<AddFitnessProgressScreen> createState() =>
      _AddFitnessProgressScreenState();
}

class _AddFitnessProgressScreenState
    extends State<AddFitnessProgressScreen> {
  final _formKey = GlobalKey<FormState>();

  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _bodyFatController = TextEditingController();
  final _targetWeightController = TextEditingController();
  final _fitnessGoalController = TextEditingController();
  final _notesController = TextEditingController();

  final _chestController = TextEditingController();
  final _waistController = TextEditingController();
  final _hipsController = TextEditingController();
  final _armsController = TextEditingController();
  final _thighsController = TextEditingController();

  final TrainerMembersService _membersService =
      TrainerMembersService();

  List<TrainerMemberModel> _members = [];
  TrainerMemberModel? _selectedMember;

  bool _isLoadingMembers = true;
  bool _isSaving = false;
  String? _memberError;

  static const Color _background = Color(0xFF07111D);
  static const Color _cardColor = Color(0xFF102438);
  static const Color _borderColor = Color(0xFF26394B);
  static const Color _mutedColor = Color(0xFFADB9C8);
  static const Color _accentColor = Color(0xFFFF762D);

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _bodyFatController.dispose();
    _targetWeightController.dispose();
    _fitnessGoalController.dispose();
    _notesController.dispose();

    _chestController.dispose();
    _waistController.dispose();
    _hipsController.dispose();
    _armsController.dispose();
    _thighsController.dispose();

    super.dispose();
  }

  Future<void> _loadMembers() async {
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

  double? _optionalNumber(TextEditingController controller) {
    final value = controller.text.trim();
    if (value.isEmpty) return null;
    return double.tryParse(value);
  }



  InputDecoration _decoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _mutedColor),
      labelStyle: const TextStyle(color: _mutedColor),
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
      padding: const EdgeInsets.only(bottom: 14, top: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildNumberField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool required = false,
    String? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
        ),
        style: const TextStyle(color: Colors.white),
        decoration: _decoration(label, icon).copyWith(
          suffixText: suffix,
          suffixStyle: const TextStyle(color: _mutedColor),
        ),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return '$label is required';
          }

          if (value == null || value.trim().isEmpty) return null;

          final number = double.tryParse(value.trim());

          if (number == null || number <= 0) {
            return 'Enter a valid number greater than zero';
          }

          return null;
        },
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: _decoration(label, icon),
      ),
    );
  }

  Widget _buildMemberDropdown() {
    return DropdownButtonFormField<TrainerMemberModel>(
      initialValue: _selectedMember,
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
        if (value == null) return 'Please select a member';
        return null;
      },
    );
  }

  Future<void> _saveProgress() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedMember == null) return;

    setState(() => _isSaving = true);

    try {
      final measurements = <String, dynamic>{
        if (_optionalNumber(_chestController) != null)
          'chest': _optionalNumber(_chestController),
        if (_optionalNumber(_waistController) != null)
          'waist': _optionalNumber(_waistController),
        if (_optionalNumber(_hipsController) != null)
          'hips': _optionalNumber(_hipsController),
        if (_optionalNumber(_armsController) != null)
          'arms': _optionalNumber(_armsController),
        if (_optionalNumber(_thighsController) != null)
          'thighs': _optionalNumber(_thighsController),
      };

      await FitnessProgressService.createProgress(
        memberId: _selectedMember!.id,
        weight: double.parse(_weightController.text.trim()),
        height: _optionalNumber(_heightController),
        bodyFatPercentage: _optionalNumber(_bodyFatController),
        measurements: measurements.isEmpty ? null : measurements,
        fitnessGoal: _fitnessGoalController.text.trim().isEmpty
            ? null
            : _fitnessGoalController.text.trim(),
        targetWeight: _optionalNumber(_targetWeightController),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fitness progress saved successfully'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save progress: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        title: const Text(
          'Add Fitness Progress',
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
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _memberError!,
                          style: const TextStyle(color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadMembers,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _members.isEmpty
                  ? const Center(
                      child: Text(
                        'No active members found',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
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
          _buildMemberDropdown(),

          _buildSectionTitle('Body Measurements'),

          _buildNumberField(
            'Weight',
            _weightController,
            Icons.monitor_weight_outlined,
            required: true,
            suffix: 'kg',
          ),

          _buildNumberField(
            'Height',
            _heightController,
            Icons.height,
            suffix: 'cm',
          ),

          _buildNumberField(
            'Body Fat Percentage',
            _bodyFatController,
            Icons.percent,
            suffix: '%',
          ),

          _buildSectionTitle('Body Measurement (cm)'),

          _buildNumberField(
            'Chest',
            _chestController,
            Icons.straighten,
            suffix: 'cm',
          ),

          _buildNumberField(
            'Waist',
            _waistController,
            Icons.straighten,
            suffix: 'cm',
          ),

          _buildNumberField(
            'Hips',
            _hipsController,
            Icons.straighten,
            suffix: 'cm',
          ),

          _buildNumberField(
            'Arms',
            _armsController,
            Icons.fitness_center,
            suffix: 'cm',
          ),

          _buildNumberField(
            'Thighs',
            _thighsController,
            Icons.straighten,
            suffix: 'cm',
          ),

          _buildSectionTitle('Fitness Goals'),

          _buildTextField(
            'Fitness Goal',
            _fitnessGoalController,
            Icons.flag_outlined,
          ),

          _buildNumberField(
            'Target Weight',
            _targetWeightController,
            Icons.track_changes,
            suffix: 'kg',
          ),

          _buildSectionTitle('Additional Notes'),

          _buildTextField(
            'Notes',
            _notesController,
            Icons.notes,
            maxLines: 3,
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveProgress,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: _isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _isSaving ? 'Saving...' : 'Save Fitness Progress',
              ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
