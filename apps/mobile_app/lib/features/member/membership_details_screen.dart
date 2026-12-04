
import 'package:material_ui/material_ui.dart';

import 'membership_model.dart';
import 'membership_service.dart';
import 'member_profile_model.dart';
import 'member_profile_service.dart';
import 'digital_membership_card.dart';

class MembershipDetailsScreen extends StatefulWidget {
  const MembershipDetailsScreen({super.key});

  @override
  State<MembershipDetailsScreen> createState() =>
      _MembershipDetailsScreenState();
}

class _MembershipDetailsScreenState
    extends State<MembershipDetailsScreen> {
  static const Color _navy = Color(0xFF07111D);
  static const Color _navyLight = Color(0xFF102438);
  static const Color _orange = Color(0xFFF4510B);
  static const Color _orangeLight = Color(0xFFFF762D);
  static const Color _muted = Color(0xFFADB9C8);
  static const Color _border = Color(0xFF26394B);

  List<MembershipModel> _memberships = [];
  MemberProfileModel? _profile;

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMemberships();
  }

  // Load membership and profile independently.
  Future<void> _loadMemberships() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        MembershipService.getMyMemberships(),
        MemberProfileService().getMyProfile(),
      ]);

      if (!mounted) return;

      setState(() {
        _memberships =
            results[0] as List<MembershipModel>;

        _profile =
            results[1] as MemberProfileModel;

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

  MembershipModel? get _currentMembership {
    if (_memberships.isEmpty) return null;

    // Prefer the currently active membership.
    for (final item in _memberships) {
      if (item.isActive) return item;
    }

    // Otherwise show the latest membership.
    return _memberships.first;
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return const Color(0xFF39D353);
      case 'PENDING':
        return Colors.orangeAccent;
      case 'FROZEN':
        return Colors.lightBlueAccent;
      case 'EXPIRED':
        return Colors.redAccent;
      default:
        return _muted;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatAmount(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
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
          'Membership Details',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadMemberships,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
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
              : _currentMembership == null
                  ? _buildEmpty()
                  : _buildDetails(_currentMembership!),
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
              Icons.wifi_off_rounded,
              size: 48,
              color: _orange,
            ),
            const SizedBox(height: 14),
            const Text(
              'Unable to load membership',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _loadMemberships,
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

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.workspace_premium_outlined,
              size: 64,
              color: _orangeLight,
            ),
            const SizedBox(height: 18),
            const Text(
              'No Membership Found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your membership details will appear here once a membership is assigned.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: _loadMemberships,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh'),
              style: TextButton.styleFrom(
                foregroundColor: _orangeLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(MembershipModel membership) {
    final statusColor = _statusColor(membership.status);
    final remainingDays = membership.remainingDays;

    return RefreshIndicator(
      onRefresh: _loadMemberships,
      color: _orange,
      backgroundColor: _navyLight,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Existing membership summary card.
            _buildMembershipCard(membership, statusColor),

            const SizedBox(height: 20),

            // Digital membership card with QR.
            if (_profile != null)
              DigitalMembershipCard(
                key: ValueKey(_profile!.memberCode),
                membership: membership,
                profile: _profile!,
              ),

            const SizedBox(height: 24),

            _sectionTitle('Membership Information'),

            const SizedBox(height: 12),

            _buildInfoCard([
              _infoRow(
                Icons.workspace_premium_outlined,
                'Plan Name',
                membership.planName,
              ),
              _infoRow(
                Icons.category_outlined,
                'Plan Type',
                membership.planType.isEmpty
                    ? 'Not available'
                    : membership.planType,
              ),
              _infoRow(
                Icons.timelapse_rounded,
                'Plan Duration',
                '${membership.duration} days',
              ),
              _infoRow(
                Icons.calendar_today_outlined,
                'Start Date',
                _formatDate(membership.startDate),
              ),
              _infoRow(
                Icons.event_available_outlined,
                'End Date',
                _formatDate(membership.endDate),
              ),
              _infoRow(
                Icons.account_balance_wallet_outlined,
                'Plan Price',
                _formatAmount(membership.price),
              ),
              _infoRow(
                Icons.payments_outlined,
                'Agreed Amount',
                _formatAmount(membership.agreedAmount),
              ),
            ]),

            const SizedBox(height: 24),

            _sectionTitle('Membership Validity'),

            const SizedBox(height: 12),

            _buildValidityCard(
              membership,
              remainingDays,
              statusColor,
            ),

            const SizedBox(height: 24),

            _sectionTitle('Gym Information'),

            const SizedBox(height: 12),

            _buildInfoCard([
              _infoRow(
                Icons.business_outlined,
                'Assigned Branch',
                membership.branchName,
              ),
              _infoRow(
                Icons.ac_unit_rounded,
                'Freeze Days',
                '${membership.freezeDays} days',
              ),
            ]),

            if (_memberships.length > 1) ...[
              const SizedBox(height: 24),
              _sectionTitle('Membership History'),
              const SizedBox(height: 12),
              ..._memberships.map(
                (item) => _buildHistoryItem(item),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipCard(
    MembershipModel membership,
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
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                color: _orangeLight,
                size: 27,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'MY MEMBERSHIP',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          Text(
            membership.planName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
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
              membership.status,
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _cardDate(
                  'START DATE',
                  _formatDate(membership.startDate),
                ),
              ),
              Expanded(
                child: _cardDate(
                  'EXPIRY DATE',
                  _formatDate(membership.endDate),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cardDate(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _muted,
            fontSize: 9,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildValidityCard(
    MembershipModel membership,
    int? remainingDays,
    Color statusColor,
  ) {
    final daysText = remainingDays == null
        ? 'Not available'
        : remainingDays < 0
            ? '${remainingDays.abs()} days past expiry'
            : remainingDays == 0
                ? 'Expires today'
                : '$remainingDays days remaining';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _navyLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Membership Validity',
            style: TextStyle(
              color: _muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            daysText,
            style: TextStyle(
              color: statusColor,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: _orangeLight,
                size: 19,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Valid until ${_formatDate(membership.endDate)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(MembershipModel membership) {
    final color = _statusColor(membership.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _navyLight,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.workspace_premium_outlined,
            color: _orangeLight,
            size: 25,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  membership.planName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${_formatDate(membership.startDate)} - ${_formatDate(membership.endDate)}',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            membership.status,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 10,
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
        color: _navyLight.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: _border),
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(
    IconData icon,
    String label,
    String value,
  ) {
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
                    color: _muted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.trim().isEmpty ? 'Not available' : value,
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
}
