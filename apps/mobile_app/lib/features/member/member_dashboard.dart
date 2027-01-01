import 'package:material_ui/material_ui.dart';
import 'member_profile_screen.dart';
import 'membership_details_screen.dart';
import 'attendance_history_screen.dart';
import 'workout_plan_screen.dart';
import 'diet_plan_screen.dart';
import 'member_fitness_progress_screen.dart';
import 'member_sessions_screen.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/theme/theme_toggle_button.dart';

import 'membership_model.dart';
import 'membership_service.dart';
import 'member_profile_model.dart';
import 'member_profile_service.dart';

class MemberDashboard extends StatefulWidget {
  final String userName;
  final String branchName;
  final String branchId;
  final VoidCallback onLogout;

  const MemberDashboard({
    super.key,
    required this.userName,
    required this.onLogout,
    this.branchName = 'Branch not assigned',
    this.branchId = 'N/A',
  });

  @override
  State<MemberDashboard> createState() => _MemberDashboardState();
}

class _MemberDashboardState extends State<MemberDashboard> {
  String get userName => widget.userName;
  String get branchName => widget.branchName;
  String get branchId => widget.branchId;
  VoidCallback get onLogout => widget.onLogout;

  List<MembershipModel> _memberships = [];
  bool _isMembershipLoading = true;
  String? _membershipError;

  final MemberProfileService _profileService = MemberProfileService();
  MemberProfileModel? _memberProfile;
  bool _isProfileLoading = true;
  String? _profileError;

  @override
  void initState() {
    super.initState();
    _fetchMembership();
    _fetchMemberProfile();
  }

  Future<void> _fetchMemberProfile() async {
    if (mounted) {
      setState(() {
        _isProfileLoading = true;
        _profileError = null;
      });
    }

    try {
      final profile = await _profileService.getMyProfile();
      if (!mounted) return;

      setState(() {
        _memberProfile = profile;
        _isProfileLoading = false;
        _profileError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _profileError = error.toString();
        _isProfileLoading = false;
      });
    }
  }

  Future<void> _fetchMembership() async {
    setState(() {
      _isMembershipLoading = true;
      _membershipError = null;
    });

    try {
      final memberships = await MembershipService.getMyMemberships();
      if (!mounted) return;

      setState(() {
        _memberships = memberships;
        _isMembershipLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _membershipError = error.toString();
        _isMembershipLoading = false;
      });
    }
  }

void _openWorkoutPlan(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const WorkoutPlanScreen(),
    ),
  );
}

void _openDietPlan(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const DietPlanScreen(),
    ),
  );
}

void _openFitnessProgress(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const MemberFitnessProgressScreen(),
    ),
  );
}

  static const Color _navy = Color(0xFF07111D);
  static const Color _navyLight = Color(0xFF102438);
  static const Color _orange = Color(0xFFF4510B);
  static const Color _orangeLight = Color(0xFFFF762D);
  static const Color _textMuted = Color(0xFFADB9C8);
  static const Color _cardBorder = Color(0xFF26394B);

  String get _firstName {
    final name = userName.trim();
    if (name.isEmpty) return 'Member';
    return name.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _navy,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(context),
              _buildHero(),
              _buildBranchCard(),
              const SizedBox(height: 16),
              _buildMembershipCard(),
              const SizedBox(height: 16),
              _buildAttendanceCard(context),
              const SizedBox(height: 16),
              _buildPlansSection(context),
              const SizedBox(height: 22),
              _buildQuickActions(context),
              const SizedBox(height: 18),
              _buildTrainerCard(context),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(context),
    );
  }

  // ---------------------------------------------------------
  // TOP BAR
  // ---------------------------------------------------------

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: _orange,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.fitness_center_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'MusclesMaster AI',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          ThemeToggleButton(
  controller: ThemeController.instance,
),
          IconButton(
            onPressed: () => _showMessage(context, 'Notifications'),
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onLogout,
            borderRadius: BorderRadius.circular(30),
            child: Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: _navyLight,
                shape: BoxShape.circle,
                border: Border.all(color: _orange, width: 1.5),
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // HERO
  // ---------------------------------------------------------

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: 0,
            bottom: 0,
            child: Container(
              width: 190,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _navy.withValues(alpha: 0),
                    _orange.withValues(alpha: 0.20),
                    _orange.withValues(alpha: 0.05),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          Positioned(
            right: 5,
            top: 5,
            child: Icon(
              Icons.fitness_center_rounded,
              size: 135,
              color: Colors.white.withValues(alpha: 0.055),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back,',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.90),
                  fontSize: 23,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$_firstName!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _orangeLight,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 245,
                child: Text(
                  'Keep pushing. Your stronger self is closer than you think.',
                  style: TextStyle(
                    color: _textMuted,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Container(
                height: 4,
                width: 105,
                decoration: BoxDecoration(
                  color: _orange,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // BRANCH CARD
  // ---------------------------------------------------------

  Widget _buildBranchCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _navyLight.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: _orange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: _orangeLight,
              size: 29,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  branchName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Branch ID: $branchId',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: _orangeLight,
            size: 16,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // MEMBERSHIP
  // ---------------------------------------------------------

  Widget _buildMembershipCard() {
    if (_isMembershipLoading) {
      return _membershipContainer(
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(color: _orangeLight),
          ),
        ),
      );
    }

    if (_membershipError != null) {
      return _membershipContainer(
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.orangeAccent,
              size: 30,
            ),
            const SizedBox(height: 8),
            const Text(
              'Unable to load membership',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _membershipError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _textMuted, fontSize: 11),
            ),
            TextButton(
              onPressed: _fetchMembership,
              child: const Text(
                'Retry',
                style: TextStyle(color: _orangeLight),
              ),
            ),
          ],
        ),
      );
    }

    if (_memberships.isEmpty) {
      return _membershipContainer(
        child: const Column(
          children: [
            Icon(
              Icons.workspace_premium_rounded,
              color: Color(0xFFFFB52E),
              size: 38,
            ),
            SizedBox(height: 10),
            Text(
              'No Membership Found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Contact your gym reception to get started.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _textMuted, fontSize: 11),
            ),
          ],
        ),
      );
    }

    final membership = _memberships.firstWhere(
      (item) => item.isActive,
      orElse: () => _memberships.first,
    );

    final remainingDays = membership.remainingDays;

    final statusColor = membership.isActive
        ? const Color(0xFF39D353)
        : membership.isPending
            ? Colors.orangeAccent
            : membership.isFrozen
                ? Colors.lightBlueAccent
                : Colors.redAccent;

    return _membershipContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: _orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Color(0xFFFFB52E),
                  size: 31,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'My Membership',
                      style: TextStyle(color: _textMuted, fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      membership.planName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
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
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _membershipDateInfo(
                  'START DATE',
                  _formatMembershipDate(membership.startDate),
                ),
              ),
              Expanded(
                child: _membershipDateInfo(
                  'EXPIRY DATE',
                  _formatMembershipDate(membership.endDate),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.hourglass_bottom_rounded,
                  color: _orangeLight,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    membership.isPending
                        ? 'Awaiting payment confirmation'
                        : membership.isFrozen
                            ? 'Your membership is currently frozen'
                            : membership.isExpired
                                ? 'Your membership has expired'
                                : remainingDays == null
                                    ? 'Expiry information unavailable'
                                    : remainingDays < 0
                                        ? 'Membership expired'
                                        : remainingDays == 0
                                            ? 'Expires today'
                                            : '$remainingDays days remaining',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '₹${membership.agreedAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: _orangeLight,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          if (membership.branchName.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: _textMuted,
                  size: 16,
                ),
                const SizedBox(width: 5),
                Text(
                  membership.branchName,
                  style: const TextStyle(color: _textMuted, fontSize: 11),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _membershipContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF182A3B), Color(0xFF132438), Color(0xFF5A260F)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _cardBorder),
      ),
      child: child,
    );
  }

  Widget _membershipDateInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _textMuted,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  String _formatMembershipDate(DateTime? date) {
    if (date == null) return 'N/A';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // ---------------------------------------------------------
  // ATTENDANCE
  // ---------------------------------------------------------

  Widget _buildAttendanceCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _navyLight.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: _orangeLight,
                size: 25,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Attendance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _showMessage(context, 'Attendance history'),
                child: const Text(
                  'View History',
                  style: TextStyle(
                    color: _orangeLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  children: [
                    Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _orange, width: 8),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.qr_code_2_rounded,
                            color: _orangeLight,
                            size: 30,
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Check-in',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Scan at your gym',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 115, color: _cardBorder),
              const SizedBox(width: 15),
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _attendanceInfo(
                      icon: Icons.check_circle_rounded,
                      iconColor: const Color(0xFF39D353),
                      title: 'Last Visit',
                      subtitle: 'View your recent attendance',
                    ),
                    const SizedBox(height: 18),
                    _attendanceInfo(
                      icon: Icons.access_time_filled_rounded,
                      iconColor: _orangeLight,
                      title: 'Next Check-in',
                      subtitle: 'Ready for your next session',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () =>
                  _showMessage(context, 'QR check-in will open here'),
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 19),
              label: const Text('Scan In'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _orangeLight,
                side: const BorderSide(color: _orange),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _attendanceInfo({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: _textMuted,
                  fontSize: 10,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // WORKOUT AND DIET PLAN
  // ---------------------------------------------------------

Widget _buildPlansSection(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildPlanCard(
                context,
                icon: Icons.fitness_center_rounded,
                title: 'Your Workout Plan',
                subtitle: 'View your assigned workout',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPlanCard(
                context,
                icon: Icons.restaurant_rounded,
                title: 'Your Diet Plan',
                subtitle: 'View your nutrition plan',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildPlanCard(
                context,
                icon: Icons.monitor_weight_rounded,
                title: 'Fitness Progress',
                subtitle: 'Track your fitness journey',
              ),
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    ),
  );
}

  Widget _buildPlanCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      height: 172,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A2C3E), Color(0xFF0B1927)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _orangeLight, size: 27),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Expanded(
            child: Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _textMuted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 34,
            child: ElevatedButton(
onPressed: () {
  if (title == 'Your Workout Plan') {
    _openWorkoutPlan(context);
  } else if (title == 'Your Diet Plan') {
    _openDietPlan(context);
  } else if (title == 'Fitness Progress') {
    _openFitnessProgress(context);
  } else {
    _showMessage(context, title);
  }
},
              style: ElevatedButton.styleFrom(
                backgroundColor: _orange,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'View Plan  →',
                maxLines: 1,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // QUICK ACTIONS
  // ---------------------------------------------------------

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      (icon: Icons.event_available_rounded, title: 'My Sessions'),
      (icon: Icons.person_rounded, title: 'Consult PT'),
      (icon: Icons.trending_up_rounded, title: 'Track Progress'),
      (icon: Icons.local_drink_rounded, title: 'Supplements'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bolt_rounded, color: _orangeLight, size: 25),
              SizedBox(width: 8),
              Text(
                'Quick Actions',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: actions.map((action) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () {
                      if (action.title == 'My Sessions') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MemberSessionsScreen(),
                          ),
                        );
                      } else {
                        _showMessage(context, action.title);
                      }
                    },
                    borderRadius: BorderRadius.circular(17),
                    child: Container(
                      height: 100,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _navyLight,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: _cardBorder),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(action.icon, color: _orangeLight, size: 27),
                          const SizedBox(height: 9),
                          Text(
                            action.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // TRAINER CARD
  // ---------------------------------------------------------

  Widget _buildTrainerCard(BuildContext context) {
    final profile = _memberProfile;
    final trainerName = profile?.trainerName.trim() ?? '';
    final trainerEmail = profile?.trainerEmail.trim() ?? '';
    final trainerMobile = profile?.trainerMobile.trim() ?? '';
    final hasTrainer = trainerName.isNotEmpty;

    Widget trainerAction({
      required String label,
      required VoidCallback? onPressed,
    }) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: _orangeLight,
          side: const BorderSide(color: _orange),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _navyLight.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 62,
            width: 62,
            decoration: BoxDecoration(
              color: const Color(0xFF26384A),
              shape: BoxShape.circle,
              border: Border.all(color: _orange.withValues(alpha: 0.5)),
            ),
            child: Icon(
              hasTrainer ? Icons.person_rounded : Icons.person_off_outlined,
              color: Colors.white,
              size: 38,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Personal Trainer',
                  style: TextStyle(color: _textMuted, fontSize: 11),
                ),
                const SizedBox(height: 5),
                if (_isProfileLoading)
                  const Text(
                    'Loading trainer details...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else if (_profileError != null)
                  const Text(
                    'Unable to load trainer details',
                    style: TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Text(
                    hasTrainer ? trainerName : 'No Trainer Assigned',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                const SizedBox(height: 5),
                Text(
                  _isProfileLoading
                      ? 'Please wait'
                      : _profileError != null
                          ? 'Check your connection and retry'
                          : hasTrainer
                              ? (trainerMobile.isNotEmpty
                                  ? trainerMobile
                                  : trainerEmail.isNotEmpty
                                      ? trainerEmail
                                      : 'Trainer assigned')
                              : 'Contact reception to get a trainer assigned',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _textMuted,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (_profileError != null)
            trainerAction(
              label: 'Retry',
              onPressed: _fetchMemberProfile,
            )
          else
            trainerAction(
              label: hasTrainer ? 'View' : 'Profile',
              onPressed: _isProfileLoading
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MemberProfileScreen(),
                        ),
                      );
                    },
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // BOTTOM NAVIGATION
  // ---------------------------------------------------------



Widget _buildBottomNavigation(BuildContext context) {
  final items = [
    (icon: Icons.home_rounded, title: 'Home'),
    (icon: Icons.fitness_center_rounded, title: 'Workouts'),
    (icon: Icons.calendar_month_rounded, title: 'Attendance'),
    (icon: Icons.workspace_premium_rounded, title: 'Membership'),
    (icon: Icons.person_outline_rounded, title: 'Profile'),
  ];

  return Container(
    decoration: BoxDecoration(
      color: const Color(0xFF0B1B2A),
      border: Border(
        top: BorderSide(
          color: _cardBorder.withValues(alpha: 0.8),
        ),
      ),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
        child: Row(
          children: items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final selected = index == 0;

            return Expanded(
              child: InkWell(
                onTap: selected
                    ? null
                    : () {
                        if (item.title == 'Profile') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const MemberProfileScreen(),
                            ),
                          );
                        } else if (item.title == 'Membership') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const MembershipDetailsScreen(),
                            ),
                          );
                        } else if (item.title == 'Attendance') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const AttendanceHistoryScreen(),
                            ),
                          );
                        } else if (item.title == 'Workouts') {
                          _openWorkoutPlan(context);
                        } else {
                          _showMessage(context, item.title);
                        }
                      },
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        color: selected ? _orangeLight : _textMuted,
                        size: 23,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? _orangeLight : _textMuted,
                          fontSize: 9,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        height: 3,
                        width: selected ? 32 : 0,
                        decoration: BoxDecoration(
                          color: _orange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ),
  );
}



  // ---------------------------------------------------------
  // MESSAGE HELPER
  // ---------------------------------------------------------

  void _showMessage(BuildContext context, String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$section section will be connected here.'),
        backgroundColor: _navyLight,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
