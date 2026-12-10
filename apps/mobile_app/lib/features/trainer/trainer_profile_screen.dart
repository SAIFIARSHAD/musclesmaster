
import 'package:material_ui/material_ui.dart';

import 'trainer_profile_model.dart';
import 'trainer_profile_service.dart';

class TrainerProfileScreen extends StatefulWidget {
  const TrainerProfileScreen({super.key});

  @override
  State<TrainerProfileScreen> createState() =>
      _TrainerProfileScreenState();
}

class _TrainerProfileScreenState extends State<TrainerProfileScreen> {
  static const Color _navy = Color(0xFF07111D);
  static const Color _navyLight = Color(0xFF102438);
  static const Color _orange = Color(0xFFF4510B);
  static const Color _textMuted = Color(0xFFADB9C8);
  static const Color _cardBorder = Color(0xFF26394B);

  final TrainerProfileService _service = TrainerProfileService();

  late Future<TrainerProfileModel> _profileFuture;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    _profileFuture = _service.getMyProfile();
  }

  Future<void> _refreshProfile() async {
    setState(_loadProfile);
    await _profileFuture;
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
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<TrainerProfileModel>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _orange),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorState();
          }

          if (!snapshot.hasData) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            color: _orange,
            backgroundColor: _navyLight,
            onRefresh: _refreshProfile,
            child: _buildProfile(snapshot.data!),
          );
        },
      ),
    );
  }

  Widget _buildProfile(TrainerProfileModel profile) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _buildProfileHeader(profile),
        const SizedBox(height: 18),

        _buildSection(
          title: 'Personal Information',
          icon: Icons.person_outline_rounded,
          children: [
            _buildInfoRow('Full Name', profile.name),
            _buildInfoRow('Email Address', profile.email),
            _buildInfoRow('Mobile Number', profile.mobile),
          ],
        ),

        _buildSection(
          title: 'Professional Information',
          icon: Icons.work_outline_rounded,
          children: [
            _buildInfoRow('Role', _formatRole(profile.role)),
            _buildInfoRow('Account Status', profile.isActive ? 'Active' : 'Inactive'),
            _buildInfoRow('Joining Date', _formatDate(profile.createdAt)),
          ],
        ),

        _buildSection(
          title: 'Assigned Branch',
          icon: Icons.location_on_outlined,
          children: [
            _buildInfoRow('Branch Name', profile.branchName),
            _buildInfoRow('Branch Code', profile.branchCode),
            _buildInfoRow('Address', profile.fullBranchAddress),
            _buildInfoRow('Branch Phone', profile.branchPhone),
            _buildInfoRow('Branch Email', profile.branchEmail),
            if (profile.branchIsActive != null)
              _buildInfoRow(
                'Branch Status',
                profile.branchIsActive! ? 'Active' : 'Inactive',
              ),
          ],
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildProfileHeader(TrainerProfileModel profile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF182B46),
            Color(0xFF243D5D),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _cardBorder,
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: _orange,
            child: Text(
              _initials(profile.name),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            profile.name.isEmpty ? 'Trainer' : profile.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            profile.email.isEmpty ? 'Email unavailable' : profile.email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _textMuted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: profile.isActive
                  ? Colors.green.withValues(alpha: 0.15)
                  : Colors.red.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 8,
                  color: profile.isActive
                      ? Colors.greenAccent
                      : Colors.redAccent,
                ),
                const SizedBox(width: 7),
                Text(
                  profile.isActive ? 'ACTIVE ACCOUNT' : 'INACTIVE ACCOUNT',
                  style: TextStyle(
                    color: profile.isActive
                        ? Colors.greenAccent
                        : Colors.redAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _formatRole(profile.role),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _navyLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: _orange,
                size: 21,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 7),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final displayValue =
        value.trim().isEmpty ? 'Not provided' : value.trim();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                color: _textMuted,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Text(
              displayValue,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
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
              Icons.cloud_off_rounded,
              color: Colors.orangeAccent,
              size: 55,
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to Load Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _textMuted),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(_loadProfile);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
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

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'Profile information not found.',
        style: TextStyle(color: Colors.white70),
      ),
    );
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'T';

    return parts
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  String _formatRole(String role) {
    if (role.isEmpty) return 'Trainer';

    return role
        .toLowerCase()
        .split('_')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
