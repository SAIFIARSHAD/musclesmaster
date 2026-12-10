
import 'package:material_ui/material_ui.dart';

import '../member/member_profile_model.dart';
import 'trainer_member_details_service.dart';

class TrainerMemberDetailsScreen extends StatefulWidget {
  final String memberId;

  const TrainerMemberDetailsScreen({
    super.key,
    required this.memberId,
  });

  @override
  State<TrainerMemberDetailsScreen> createState() =>
      _TrainerMemberDetailsScreenState();
}

class _TrainerMemberDetailsScreenState
    extends State<TrainerMemberDetailsScreen> {
  final TrainerMemberDetailsService _service =
      TrainerMemberDetailsService();

  late Future<MemberProfileModel> _detailsFuture;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  void _loadDetails() {
    _detailsFuture = _service.getMemberDetails(widget.memberId);
  }

  Future<void> _retry() async {
    setState(_loadDetails);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111C2E),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Member Details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: FutureBuilder<MemberProfileModel>(
        future: _detailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF8A00),
              ),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorState();
          }

          if (!snapshot.hasData) {
            return _buildEmptyState();
          }

          return _buildDetails(snapshot.data!);
        },
      ),
    );
  }

  Widget _buildDetails(MemberProfileModel member) {
    return RefreshIndicator(
      color: const Color(0xFFFF8A00),
      onRefresh: _retry,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMemberHeader(member),
          const SizedBox(height: 18),

          _buildSection(
            title: 'Personal Information',
            icon: Icons.person_outline,
            children: [
              _buildInfoRow('Member ID', member.memberCode),
              _buildInfoRow('First Name', member.firstName),
              _buildInfoRow('Last Name', member.lastName),
              _buildInfoRow('Gender', member.gender),
              _buildInfoRow('Date of Birth', _formatDate(member.dob)),
              _buildInfoRow('Mobile', member.mobile),
              _buildInfoRow('Email', member.email),
              _buildInfoRow('Address', member.address),
            ],
          ),

          _buildSection(
            title: 'Fitness Profile',
            icon: Icons.fitness_center,
            children: [
              _buildInfoRow('Height', _withUnit(member.height, 'cm')),
              _buildInfoRow('Weight', _withUnit(member.weight, 'kg')),
              _buildInfoRow('BMI', member.bmi?.toStringAsFixed(1) ?? ''),
              _buildInfoRow('Fitness Goal', member.fitnessGoal),
              _buildInfoRow(
                'Medical Conditions',
                member.medicalConditions.isEmpty
                    ? 'None provided'
                    : member.medicalConditions.join(', '),
              ),
            ],
          ),

          _buildSection(
            title: 'Membership Information',
            icon: Icons.card_membership,
            children: [
              _buildInfoRow('Member ID', member.memberCode),
              _buildInfoRow('Status', member.status),
              _buildInfoRow('Joined On', _formatDate(member.createdAt)),
            ],
          ),

          _buildSection(
            title: 'Branch Information',
            icon: Icons.location_on_outlined,
            children: [
              _buildInfoRow('Branch Name', member.branchName),
              _buildInfoRow('Branch Code', member.branchCode),
              _buildInfoRow('Address', member.fullBranchAddress),
              _buildInfoRow('Phone', member.branchPhone),
              _buildInfoRow('Email', member.branchEmail),
            ],
          ),

          _buildSection(
            title: 'Assigned Trainer',
            icon: Icons.sports_gymnastics,
            children: [
              _buildInfoRow('Trainer Name', member.trainerName),
              _buildInfoRow('Email', member.trainerEmail),
              _buildInfoRow('Mobile', member.trainerMobile),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMemberHeader(MemberProfileModel member) {
    final fullName = member.fullName.isEmpty
        ? 'Member'
        : member.fullName;

    return Container(
      padding: const EdgeInsets.all(20),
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
          color: Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: const Color(0xFFFF8A00),
            child: Text(
              _initials(fullName),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            member.memberCode.isEmpty
                ? 'Member ID unavailable'
                : member.memberCode,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: _statusColor(member.status).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              member.status.isEmpty ? 'Unknown' : member.status,
              style: TextStyle(
                color: _statusColor(member.status),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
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
        color: const Color(0xFF111C2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFFFF8A00),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 6),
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
                color: Colors.white60,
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
              Icons.error_outline,
              color: Colors.redAccent,
              size: 48,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load member details',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8A00),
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
        'Member details not found.',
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

    if (parts.isEmpty) return 'M';

    return parts
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.greenAccent;
      case 'inactive':
        return Colors.orangeAccent;
      case 'suspended':
        return Colors.redAccent;
      default:
        return Colors.white70;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _withUnit(double? value, String unit) {
    if (value == null) return '';
    return '${value.toStringAsFixed(1)} $unit';
  }
}
