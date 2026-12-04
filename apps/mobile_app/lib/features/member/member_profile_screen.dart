
import 'package:material_ui/material_ui.dart';
import 'edit_member_profile_screen.dart';

import 'member_profile_model.dart';
import 'member_profile_service.dart';

class MemberProfileScreen extends StatefulWidget {
  const MemberProfileScreen({super.key});

  @override
  State<MemberProfileScreen> createState() =>
      _MemberProfileScreenState();
}

class _MemberProfileScreenState extends State<MemberProfileScreen> {
  static const Color _navy = Color(0xFF07111D);
  static const Color _navyLight = Color(0xFF102438);
  static const Color _orange = Color(0xFFF4510B);
  static const Color _orangeLight = Color(0xFFFF762D);
  static const Color _textMuted = Color(0xFFADB9C8);
  static const Color _cardBorder = Color(0xFF26394B);

  final MemberProfileService _service = MemberProfileService();

  MemberProfileModel? _profile;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _service.getMyProfile();

      if (!mounted) return;

      setState(() {
        _profile = result;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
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
    'My Profile',
    style: TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: 19,
    ),
  ),
  actions: [
    if (_profile != null)
      IconButton(
        tooltip: 'Edit Profile',
        icon: const Icon(
          Icons.edit_rounded,
          color: _orange,
        ),
        onPressed: () async {
          final updated = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => EditMemberProfileScreen(
                profile: _profile!,
              ),
            ),
          );

          if (updated == true) {
            await _loadProfile();
          }
        },
      ),
  ],
),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: _orangeLight,
              ),
            )
          : _error != null
              ? _buildError()
              : _profile == null
                  ? _buildError(
                      message: 'Profile information not available.',
                    )
                  : _buildProfile(_profile!),
    );
  }

  Widget _buildError({String? message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.orangeAccent,
              size: 48,
            ),
            const SizedBox(height: 14),
            const Text(
              'Unable to load profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message ?? _error ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _textMuted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _loadProfile,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _orange,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfile(MemberProfileModel profile) {
    final statusColor = profile.status == 'ACTIVE'
        ? const Color(0xFF39D353)
        : Colors.redAccent;

    return RefreshIndicator(
      color: _orange,
      backgroundColor: _navyLight,
      onRefresh: _loadProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIdentityCard(profile, statusColor),
            const SizedBox(height: 22),

            _sectionTitle('Personal Information'),
            const SizedBox(height: 12),
            _buildInfoCard([
              _infoRow(Icons.badge_outlined, 'Member ID',
                  profile.memberCode),
              _infoRow(Icons.person_outline, 'Full Name',
                  profile.fullName),
              _infoRow(Icons.wc_rounded, 'Gender',
                  profile.gender),
              _infoRow(Icons.cake_outlined, 'Date of Birth',
                  _formatDate(profile.dob)),
              _infoRow(Icons.phone_outlined, 'Mobile',
                  profile.mobile),
              _infoRow(Icons.email_outlined, 'Email',
                  profile.email),
              _infoRow(Icons.home_outlined, 'Address',
                  profile.address),
            ]),

            const SizedBox(height: 22),

            _sectionTitle('Fitness Information'),
            const SizedBox(height: 12),
            _buildInfoCard([
              _infoRow(Icons.height_rounded, 'Height',
                  profile.height == null
                      ? 'Not added'
                      : '${profile.height!.toStringAsFixed(0)} cm'),
              _infoRow(Icons.monitor_weight_outlined, 'Weight',
                  profile.weight == null
                      ? 'Not added'
                      : '${profile.weight!.toStringAsFixed(1)} kg'),
              _infoRow(Icons.calculate_outlined, 'BMI',
                  profile.bmi?.toStringAsFixed(2) ?? 'Not available'),
              _infoRow(Icons.flag_outlined, 'Fitness Goal',
                  profile.fitnessGoal),
            ]),

            if (profile.medicalConditions.isNotEmpty) ...[
              const SizedBox(height: 22),
              _sectionTitle('Medical Conditions'),
              const SizedBox(height: 12),
              _buildInfoCard([
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: profile.medicalConditions.map((item) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _orange.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _orange.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          item,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ]),
            ],

            const SizedBox(height: 22),

            _sectionTitle('My Gym Branch'),
            const SizedBox(height: 12),
            _buildInfoCard([
              _infoRow(Icons.business_outlined, 'Branch',
                  profile.branchName),
              _infoRow(Icons.qr_code_rounded, 'Branch Code',
                  profile.branchCode),
              _infoRow(Icons.location_on_outlined, 'Address',
                  profile.fullBranchAddress),
              _infoRow(Icons.phone_outlined, 'Contact',
                  profile.branchPhone),
              _infoRow(Icons.email_outlined, 'Email',
                  profile.branchEmail),
            ]),

            const SizedBox(height: 22),

            _sectionTitle('Personal Trainer'),
            const SizedBox(height: 12),
            _buildTrainerCard(profile),

            const SizedBox(height: 20),
            Center(
              child: Text(
                'Member since ${_formatDate(profile.createdAt)}',
                style: const TextStyle(
                  color: _textMuted,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentityCard(
    MemberProfileModel profile,
    Color statusColor,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1A3045),
            Color(0xFF102438),
            Color(0xFF51240F),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        children: [
          Container(
            height: 82,
            width: 82,
            decoration: BoxDecoration(
              color: _orange.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: _orange,
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: _orangeLight,
              size: 48,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            profile.fullName.isEmpty
                ? 'Member'
                : profile.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            profile.memberCode,
            style: const TextStyle(
              color: _textMuted,
              fontSize: 13,
              letterSpacing: 1,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: statusColor.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              profile.status.isEmpty
                  ? 'UNKNOWN'
                  : profile.status,
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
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

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _navyLight.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value,
  ) {
    final displayValue =
        value.trim().isEmpty ? 'Not available' : value;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: _orangeLight,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _textMuted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayValue,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrainerCard(MemberProfileModel profile) {
    if (profile.trainerName.isEmpty) {
      return _buildInfoCard([
        const Padding(
          padding: EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(
                Icons.person_off_outlined,
                color: _textMuted,
                size: 26,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No personal trainer assigned yet.',
                  style: TextStyle(
                    color: _textMuted,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ]);
    }

    return _buildInfoCard([
      _infoRow(Icons.person_outline, 'Trainer Name',
          profile.trainerName),
      _infoRow(Icons.email_outlined, 'Trainer Email',
          profile.trainerEmail),
      _infoRow(Icons.phone_outlined, 'Trainer Mobile',
          profile.trainerMobile),
    ]);
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
