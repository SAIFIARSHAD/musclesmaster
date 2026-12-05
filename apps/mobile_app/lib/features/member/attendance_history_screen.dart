
import 'package:material_ui/material_ui.dart';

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

  // Temporary UI data.
  // Actual attendance API will be connected on Day 4.
  final List<Map<String, dynamic>> demoAttendance = [
    {
      'date': '05 Dec 2026',
      'day': 'Saturday',
      'checkIn': '07:15 AM',
      'checkOut': '08:45 AM',
      'duration': '1h 30m',
      'status': 'Completed',
    },
    {
      'date': '04 Dec 2026',
      'day': 'Friday',
      'checkIn': '06:50 AM',
      'checkOut': '08:30 AM',
      'duration': '1h 40m',
      'status': 'Completed',
    },
    {
      'date': '03 Dec 2026',
      'day': 'Thursday',
      'checkIn': '07:05 AM',
      'checkOut': '09:00 AM',
      'duration': '1h 55m',
      'status': 'Completed',
    },
    {
      'date': '02 Dec 2026',
      'day': 'Wednesday',
      'checkIn': '06:45 AM',
      'checkOut': '--',
      'duration': 'In progress',
      'status': 'Checked In',
    },
    {
      'date': '01 Dec 2026',
      'day': 'Tuesday',
      'checkIn': '07:20 AM',
      'checkOut': '08:50 AM',
      'duration': '1h 30m',
      'status': 'Completed',
    },
  ];

  List<Map<String, dynamic>> get filteredAttendance {
    return demoAttendance.where((item) {
      if (selectedFilter == 'All') return true;
      return item['status'] == selectedFilter;
    }).toList();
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
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            icon: Icons.event_available_rounded,
            label: 'Total Visits',
            value: '18',
            color: orangeLight,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            icon: Icons.schedule_rounded,
            label: 'Total Hours',
            value: '27h',
            color: Colors.lightBlueAccent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            icon: Icons.local_fire_department_rounded,
            label: 'Streak',
            value: '5 Days',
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
    final records = filteredAttendance;

    if (records.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: navyLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cardBorder),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.event_busy_rounded,
              color: textMuted,
              size: 42,
            ),
            SizedBox(height: 12),
            Text(
              'No Attendance Records',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'No records found for this filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textMuted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: records.map((record) {
        return _attendanceItem(record);
      }).toList(),
    );
  }

  Widget _attendanceItem(Map<String, dynamic> record) {
    final isCheckedIn = record['status'] == 'Checked In';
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
                      record['date'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      record['day'],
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
                  record['status'],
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
                  value: record['checkIn'],
                  color: green,
                ),
              ),
              Expanded(
                child: _timeInfo(
                  icon: Icons.logout_rounded,
                  label: 'CHECK-OUT',
                  value: record['checkOut'],
                  color: orangeLight,
                ),
              ),
              Expanded(
                child: _timeInfo(
                  icon: Icons.timer_outlined,
                  label: 'DURATION',
                  value: record['duration'],
                  color: Colors.lightBlueAccent,
                ),
              ),
            ],
          ),
        ],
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
