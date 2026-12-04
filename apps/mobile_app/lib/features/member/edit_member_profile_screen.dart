
import 'package:material_ui/material_ui.dart';

import 'member_profile_model.dart';
import 'member_profile_service.dart';

class EditMemberProfileScreen extends StatefulWidget {
  final MemberProfileModel profile;

  const EditMemberProfileScreen({
    super.key,
    required this.profile,
  });

  @override
  State<EditMemberProfileScreen> createState() =>
      _EditMemberProfileScreenState();
}

class _EditMemberProfileScreenState
    extends State<EditMemberProfileScreen> {
  static const Color _navy = Color(0xFF07111D);
  static const Color _navyLight = Color(0xFF102438);
  static const Color _orange = Color(0xFFF4510B);
  static const Color _muted = Color(0xFFADB9C8);
  static const Color _border = Color(0xFF26394B);

  final _formKey = GlobalKey<FormState>();
  final MemberProfileService _service = MemberProfileService();

  late final TextEditingController _addressController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _fitnessGoalController;
  late final TextEditingController _medicalController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final profile = widget.profile;

    _addressController =
        TextEditingController(text: profile.address);

    _heightController = TextEditingController(
      text: profile.height?.toString() ?? '',
    );

    _weightController = TextEditingController(
      text: profile.weight?.toString() ?? '',
    );

    _fitnessGoalController =
        TextEditingController(text: profile.fitnessGoal);

    _medicalController = TextEditingController(
      text: profile.medicalConditions.join(', '),
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _fitnessGoalController.dispose();
    _medicalController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final heightText = _heightController.text.trim();
    final weightText = _weightController.text.trim();

    final height = heightText.isEmpty
        ? null
        : double.tryParse(heightText);

    final weight = weightText.isEmpty
        ? null
        : double.tryParse(weightText);

    final medicalConditions = _medicalController.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList();

    setState(() => _isSaving = true);

    try {
      await _service.updateMyProfile(
        address: _addressController.text,
        height: height,
        weight: weight,
        fitnessGoal: _fitnessGoalController.text,
        medicalConditions: medicalConditions,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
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
      backgroundColor: _navy,
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 24),

              _sectionTitle('Personal Information'),

              const SizedBox(height: 12),

              _readOnlyField(
                'Full Name',
                widget.profile.fullName,
                Icons.person_outline,
              ),

              _readOnlyField(
                'Email Address',
                widget.profile.email,
                Icons.email_outlined,
              ),

              _readOnlyField(
                'Mobile Number',
                widget.profile.mobile,
                Icons.phone_outlined,
              ),

              _readOnlyField(
                'Gender',
                widget.profile.gender,
                Icons.wc_rounded,
              ),

              const SizedBox(height: 24),

              _sectionTitle('Editable Information'),

              const SizedBox(height: 12),

              _editableField(
                controller: _addressController,
                label: 'Address',
                hint: 'Enter your address',
                icon: Icons.home_outlined,
                maxLines: 3,
              ),

              Row(
                children: [
                  Expanded(
                    child: _editableField(
                      controller: _heightController,
                      label: 'Height (cm)',
                      hint: 'e.g. 175',
                      icon: Icons.height_rounded,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateHeight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _editableField(
                      controller: _weightController,
                      label: 'Weight (kg)',
                      hint: 'e.g. 72',
                      icon: Icons.monitor_weight_outlined,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateWeight,
                    ),
                  ),
                ],
              ),

              _editableField(
                controller: _fitnessGoalController,
                label: 'Fitness Goal',
                hint: 'e.g. Weight Loss, Muscle Gain',
                icon: Icons.flag_outlined,
                maxLines: 2,
              ),

              _editableField(
                controller: _medicalController,
                label: 'Medical Conditions',
                hint: 'Separate multiple conditions with commas',
                icon: Icons.health_and_safety_outlined,
                maxLines: 3,
              ),

              const SizedBox(height: 8),

              const Text(
                'Example: Asthma, Back Pain, Knee Injury',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveProfile,
                  icon: _isSaving
                      ? const SizedBox(
                          height: 19,
                          width: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _isSaving ? 'Saving...' : 'Save Changes',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        _orange.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              const Center(
                child: Text(
                  'Name, email, mobile and gender cannot be changed here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1A3045),
            Color(0xFF51240F),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.manage_accounts_rounded,
            color: Color(0xFFFF762D),
            size: 38,
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update Your Profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Keep your personal and fitness information updated.',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _readOnlyField(
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          TextFormField(
            initialValue: value.isEmpty ? 'Not available' : value,
            readOnly: true,
            style: const TextStyle(
              color: _muted,
              fontSize: 13,
            ),
            decoration: _decoration(
              icon,
              '',
            ).copyWith(
              filled: true,
              fillColor: const Color(0xFF172838),
            ),
          ),
        ],
      ),
    );
  }

  Widget _editableField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
            validator: validator,
            decoration: _decoration(icon, hint),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(
    IconData icon,
    String hint,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF8492A3),
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        color: const Color(0xFFFF762D),
        size: 20,
      ),
      filled: true,
      fillColor: _navyLight,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: _orange,
          width: 1.5,
        ),
      ),
    );
  }

  String? _validateHeight(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;

    final number = double.tryParse(text);

    if (number == null || number <= 0 || number > 300) {
      return 'Enter a valid height (1–300 cm)';
    }

    return null;
  }

  String? _validateWeight(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;

    final number = double.tryParse(text);

    if (number == null || number <= 0 || number > 500) {
      return 'Enter a valid weight (1–500 kg)';
    }

    return null;
  }
}
