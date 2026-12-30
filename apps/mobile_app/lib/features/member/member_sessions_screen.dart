
import 'package:material_ui/material_ui.dart';

import 'member_trainer_session_model.dart';
import 'member_trainer_session_service.dart';

class MemberSessionsScreen extends StatefulWidget {
  const MemberSessionsScreen({super.key});

  @override
  State<MemberSessionsScreen> createState() =>
      _MemberSessionsScreenState();
}

class _MemberSessionsScreenState extends State<MemberSessionsScreen> {
  late Future<List<MemberTrainerSession>> _sessionsFuture;

  static const Color navy = Color(0xFF101C35);
  static const Color orange = Color(0xFFFF8A35);
  static const Color background = Color(0xFFF5F6FA);

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  void _loadSessions() {
    _sessionsFuture = MemberTrainerSessionService.getMySessions();
  }

  Future<void> _refresh() async {
    setState(_loadSessions);
    await _sessionsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'My Sessions',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: navy,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<List<MemberTrainerSession>>(
        future: _sessionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: orange),
            );
          }

          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }

          final sessions = snapshot.data ?? [];

          if (sessions.isEmpty) {
            return _buildEmpty();
          }

          final now = DateTime.now();

          final upcoming = sessions.where((session) {
            return session.status.toUpperCase() == 'SCHEDULED' &&
                session.startAt != null &&
                !session.startAt!.isBefore(now);
          }).toList();

          final history = sessions.where((session) {
            return !upcoming.contains(session);
          }).toList();

          return RefreshIndicator(
            color: orange,
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _buildSummaryCard(sessions.length, upcoming.length),
                const SizedBox(height: 22),

                _buildSectionTitle('Upcoming Sessions'),
                const SizedBox(height: 12),

                if (upcoming.isEmpty)
                  _buildInfoCard('No upcoming sessions scheduled.')
                else
                  ...upcoming.map(_buildSessionCard),

                const SizedBox(height: 20),
                _buildSectionTitle('Session History'),
                const SizedBox(height: 12),

                if (history.isEmpty)
                  _buildInfoCard('No previous sessions available.')
                else
                  ...history.map(_buildSessionCard),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(int total, int upcoming) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: _summaryValue('Total Sessions', total),
          ),
          Container(
            height: 45,
            width: 1,
            color: Colors.white24,
          ),
          Expanded(
            child: _summaryValue('Upcoming', upcoming),
          ),
        ],
      ),
    );
  }

  Widget _summaryValue(String title, int value) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: const TextStyle(
            color: orange,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: navy,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSessionCard(MemberTrainerSession session) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.fitness_center,
                color: orange,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  session.title.isEmpty
                      ? 'Training Session'
                      : session.title,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              _statusBadge(session.status),
            ],
          ),
          const SizedBox(height: 14),
          _detailRow(
            Icons.category_outlined,
            _formatType(session.sessionType),
          ),
          _detailRow(
            Icons.calendar_today_outlined,
            _formatDate(session.startAt),
          ),
          _detailRow(
            Icons.access_time,
            '${_formatTime(session.startAt)} - '
            '${_formatTime(session.endAt)}',
          ),
          _detailRow(
            Icons.person_outline,
            session.trainer.name.isEmpty
                ? 'Trainer not available'
                : session.trainer.name,
          ),
          if (session.notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(),
            Text(
              'Notes: ${session.notes}',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 17, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    final normalized = status.toUpperCase();

    final Color badgeColor;
    switch (normalized) {
      case 'COMPLETED':
        badgeColor = Colors.green;
        break;
      case 'CANCELLED':
        badgeColor = Colors.redAccent;
        break;
      default:
        badgeColor = orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        normalized,
        style: TextStyle(
          color: badgeColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _formatType(String type) {
    if (type.isEmpty) return 'General';

    return type
        .replaceAll('_', ' ')
        .toLowerCase()
        .split(' ')
        .map((word) => word.isEmpty
            ? ''
            : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date not available';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '--:--';

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  Widget _buildInfoCard(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.grey),
      ),
    );
  }

  Widget _buildEmpty() {
    return RefreshIndicator(
      color: orange,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 150),
          Icon(
            Icons.event_busy,
            size: 60,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Center(
            child: Text(
              'No sessions available',
              style: TextStyle(
                color: navy,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              'Your trainer has not scheduled any sessions yet.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load sessions',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(_loadSessions);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
