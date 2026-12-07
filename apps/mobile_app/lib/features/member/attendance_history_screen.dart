
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_client.dart';
import 'attendance_model.dart';
import 'attendance_service.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState
    extends State<AttendanceHistoryScreen> {
  static const Color navy = Color(0xFF07111D);
  static const Color navyLight = Color(0xFF102438);
  static const Color orange = Color(0xFFF4510B);
  static const Color orangeLight = Color(0xFFFF762D);
  static const Color textMuted = Color(0xFFADB9C8);
  static const Color cardBorder = Color(0xFF26394B);
  static const Color green = Color(0xFF39D353);

  DateTime selectedMonth = DateTime.now();

  String selectedFilter = 'All';

  List<AttendanceModel> attendanceRecords = [];

  bool isLoading = true;
  String? errorMessage;

  int totalRecords = 0;
  int currentPage = 1;
  int totalPages = 1;
  bool hasNextPage = false;

  @override
  void initState() {
    super.initState();
    _loadAttendance();
  }

  // Convert API/network errors into user-friendly messages.
  String _getFriendlyErrorMessage(Object error) {
    if (error is ApiException) {
      switch (error.statusCode) {
        case 401:
          return 'Your session has expired. Please login again.';

        case 403:
          return 'You are not authorized to view attendance history.';

        case 404:
          return 'Attendance history is currently unavailable.';

        case 500:
        case 502:
        case 503:
          return 'Server is temporarily unavailable. Please try again later.';

        default:
          return error.message;
      }
    }

    return 'Unable to load attendance history. Please check your connection and try again.';
  }

  Future<void> _loadAttendance({int page = 1}) async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result =
          await AttendanceService.getMyAttendanceHistory(
        page: page,
        limit: 100,
      );

      if (!mounted) return;

      setState(() {
        // Page 1 refreshes the list.
        // Subsequent pages append new records.
        if (page == 1) {
          attendanceRecords = result.attendance;
        } else {
          attendanceRecords = [
            ...attendanceRecords,
            ...result.attendance,
          ];
        }

        totalRecords = result.totalRecords;
        currentPage = result.currentPage;
        totalPages = result.totalPages;
        hasNextPage = result.hasNextPage;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = _getFriendlyErrorMessage(error);
        isLoading = false;
      });
    }
  }

  List<AttendanceModel> get filteredAttendance {
    return attendanceRecords.where((item) {
      final date = DateTime.parse(item.attendanceDateKey);

      final matchesMonth =
          date.year == selectedMonth.year &&
          date.month == selectedMonth.month;

      if (!matchesMonth) return false;

      if (selectedFilter == 'All') return true;

      if (selectedFilter == 'Completed') {
        return item.isCompleted;
      }

      if (selectedFilter == 'Checked In') {
        return item.isCheckedIn;
      }

      return true;
    }).toList();
  }

  int get totalMinutes {
    return attendanceRecords.fold(
      0,
      (total, item) => total + item.durationMinutes,
    );
  }

  String get totalHours {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  String get monthLabel {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December',
    ];

    return '${months[selectedMonth.month - 1]} ${selectedMonth.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      appBar: AppBar(
        backgroundColor: navy,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Colors.white,
          ),
        ),
        title: const Text(
          'Attendance History',
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: isLoading ? null : () => _loadAttendance(),
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white,
            ),
            tooltip: 'Refresh attendance',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 22),
              _buildSummary(),
              const SizedBox(height: 24),
              _buildMonthSelector(),
              const SizedBox(height: 20),
              _buildFilters(),
              const SizedBox(height: 18),
              _buildAttendanceList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF192E43),
            Color(0xFF382318),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Fitness Journey',
                  style: TextStyle(
                    color: textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Stay Consistent!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Track your gym visits and workout routine.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              color: orange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: orangeLight,
              size: 36,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final monthlyVisits = attendanceRecords.where((item) {
      final date = DateTime.parse(item.attendanceDateKey);

      return date.year == selectedMonth.year &&
          date.month == selectedMonth.month;
    }).length;

    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            icon: Icons.event_available_rounded,
            label: 'Total Visits',
            value: isLoading ? '--' : '$totalRecords',
            color: orangeLight,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            icon: Icons.schedule_rounded,
            label: 'Total Hours',
            value: isLoading ? '--' : totalHours,
            color: Colors.lightBlueAccent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            icon: Icons.calendar_month_rounded,
            label: 'This Month',
            value: isLoading ? '--' : '$monthlyVisits',
            color: green,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: navyLight,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 12),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: textMuted,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Attendance Records',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: navyLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cardBorder),
          ),
          child: Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(
                  minWidth: 28,
                  minHeight: 30,
                ),
                padding: EdgeInsets.zero,
                onPressed: () {
                  setState(() {
                    selectedMonth = DateTime(
                      selectedMonth.year,
                      selectedMonth.month - 1,
                    );
                  });
                },
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              Text(
                monthLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(
                  minWidth: 28,
                  minHeight: 30,
                ),
                padding: EdgeInsets.zero,
                onPressed: () {
                  final now = DateTime.now();
                  final next = DateTime(
                    selectedMonth.year,
                    selectedMonth.month + 1,
                  );

                  if (!next.isAfter(DateTime(now.year, now.month))) {
                    setState(() {
                      selectedMonth = next;
                    });
                  }
                },
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: orangeLight,
                  size: 21,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    final filters = ['All', 'Completed', 'Checked In'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final selected = selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: InkWell(
              onTap: () {
                setState(() {
                  selectedFilter = filter;
                });
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected ? orange : navyLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? orange : cardBorder,
                  ),
                ),
                child: Text(
                  filter,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: selected
                        ? FontWeight.w800
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAttendanceList() {
    if (isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(35),
        decoration: BoxDecoration(
          color: navyLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cardBorder),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            color: orangeLight,
          ),
        ),
      );
    }

    if (errorMessage != null) {
      return _buildMessageCard(
        icon: Icons.cloud_off_rounded,
        title: 'Unable to Load Attendance',
        message: errorMessage!,
        actionLabel: 'Try Again',
        onPressed: () => _loadAttendance(),
      );
    }

    final records = filteredAttendance;

    if (records.isEmpty) {
      return _buildMessageCard(
        icon: Icons.event_busy_rounded,
        title: 'No Attendance Records',
        message: 'No records found for this month or filter.',
      );
    }

    return Column(
      children: [
        ...records.map(_attendanceItem),
        if (hasNextPage)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: TextButton(
              onPressed: isLoading
                  ? null
                  : () => _loadAttendance(page: currentPage + 1),
              child: const Text(
                'Load More',
                style: TextStyle(
                  color: orangeLight,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMessageCard({
    required IconData icon,
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: navyLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: textMuted,
            size: 42,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textMuted,
              fontSize: 11,
            ),
          ),
          if (actionLabel != null && onPressed != null) ...[
            const SizedBox(height: 15),
            TextButton(
              onPressed: onPressed,
              child: Text(
                actionLabel,
                style: const TextStyle(
                  color: orangeLight,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _attendanceItem(AttendanceModel record) {
    final isCheckedIn = record.isCheckedIn;
    final statusColor = isCheckedIn ? orangeLight : green;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: navyLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: orange.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.calendar_today_rounded,
                  color: orangeLight,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.formattedDate,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      record.dayName,
                      style: const TextStyle(
                        color: textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  record.statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(height: 1, color: cardBorder),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _timeInfo(
                  icon: Icons.login_rounded,
                  label: 'CHECK-IN',
                  value: record.formattedCheckIn,
                  color: green,
                ),
              ),
              Expanded(
                child: _timeInfo(
                  icon: Icons.logout_rounded,
                  label: 'CHECK-OUT',
                  value: record.formattedCheckOut,
                  color: orangeLight,
                ),
              ),
              Expanded(
                child: _timeInfo(
                  icon: Icons.timer_outlined,
                  label: 'DURATION',
                  value: record.formattedDuration,
                  color: Colors.lightBlueAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _methodChip(
                'IN: ${record.checkInMethod}',
              ),
              const SizedBox(width: 8),
              if (record.checkOutMethod != null)
                _methodChip(
                  'OUT: ${record.checkOutMethod}',
                ),
              if (record.isManual) ...[
                const SizedBox(width: 8),
                _methodChip('MANUAL ENTRY'),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _methodChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: textMuted,
          fontSize: 8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _timeInfo({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textMuted,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
