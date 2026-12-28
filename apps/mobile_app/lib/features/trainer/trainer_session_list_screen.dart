import 'package:material_ui/material_ui.dart';

import 'trainer_session_model.dart';
import 'trainer_session_service.dart';
import 'create_trainer_session_screen.dart';

class TrainerSessionListScreen extends StatefulWidget {
  const TrainerSessionListScreen({super.key});

  @override
  State<TrainerSessionListScreen> createState() =>
      _TrainerSessionListScreenState();
}

class _TrainerSessionListScreenState
    extends State<TrainerSessionListScreen> {
  List<TrainerSessionModel> _sessions = [];
  bool _isLoading = true;
  String? _errorMessage;

  static const Color _background = Color(0xFF07111D);
  static const Color _cardColor = Color(0xFF102438);
  static const Color _borderColor = Color(0xFF26394B);
  static const Color _mutedColor = Color(0xFFADB9C8);
  static const Color _accentColor = Color(0xFFFF762D);

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

Future<void> _loadSessions() async {
  if (mounted) {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
  }

  try {
    debugPrint('TRAINER SESSION: Loading started');

    final result = await TrainerSessionService.getSessions();

    debugPrint('TRAINER SESSION: Loaded ${result.length} sessions');

    if (!mounted) return;

    setState(() {
      _sessions = result;
    });
  } catch (error, stackTrace) {
    debugPrint('TRAINER SESSION ERROR: $error');
    debugPrint('TRAINER SESSION STACKTRACE: $stackTrace');

    if (!mounted) return;

    setState(() {
      _errorMessage = error.toString();
    });
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      debugPrint('TRAINER SESSION: Loading finished');
    }
  }
}

  Future<void> _openCreateSession() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateTrainerSessionScreen(),
      ),
    );

    if (created == true && mounted) {
      await _loadSessions();
    }
  }

  Future<void> _cancelSession(
    TrainerSessionModel session,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _cardColor,
        title: const Text(
          'Cancel Session?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Do you want to cancel "${session.title}"?',
          style: const TextStyle(color: _mutedColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Cancel Session',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await TrainerSessionService.cancelSession(session.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session cancelled successfully.'),
        ),
      );

      await _loadSessions();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

Future<void> _completeSession(
  TrainerSessionModel session,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: _cardColor,
      title: const Text(
        'Complete Session?',
        style: TextStyle(color: Colors.white),
      ),
      content: Text(
        'Mark "${session.title}" as completed?',
        style: const TextStyle(color: _mutedColor),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Not Yet'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text(
            'Complete',
            style: TextStyle(color: Colors.greenAccent),
          ),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  try {
    await TrainerSessionService.completeSession(session.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Session completed successfully.'),
      ),
    );

    await _loadSessions();
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString())),
    );
  }
}

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'SCHEDULED':
        return Colors.orangeAccent;
      case 'COMPLETED':
        return Colors.greenAccent;
      case 'CANCELLED':
        return Colors.redAccent;
      default:
        return _mutedColor;
    }
  }

  Widget _statusChip(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Schedule',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _loadSessions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateSession,
        backgroundColor: _accentColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Schedule Session'),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: _accentColor,
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildError();
    }

    if (_sessions.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadSessions,
        color: _accentColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Icon(
              Icons.calendar_month,
              size: 55,
              color: _mutedColor,
            ),
            SizedBox(height: 16),
            Center(
              child: Text(
                'No training sessions yet',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
            SizedBox(height: 8),
            Center(
              child: Text(
                'Schedule your first session with a member.',
                style: TextStyle(color: _mutedColor),
              ),
            ),
          ],
        ),
      );
    }

    final sortedSessions = [..._sessions]
      ..sort((a, b) => a.startAt.compareTo(b.startAt));

    return RefreshIndicator(
      onRefresh: _loadSessions,
      color: _accentColor,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        itemCount: sortedSessions.length,
        itemBuilder: (context, index) {
          return _buildSessionCard(sortedSessions[index]);
        },
      ),
    );
  }

  Widget _buildSessionCard(TrainerSessionModel session) {
    final isScheduled =
        session.status.toUpperCase() == 'SCHEDULED';

    return Card(
      color: _cardColor,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.fitness_center,
                  color: _accentColor,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    session.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _statusChip(session.status),
              ],
            ),
            const SizedBox(height: 14),
            _infoRow(
              Icons.person_outline,
              session.memberName.isEmpty
                  ? 'Member information unavailable'
                  : session.memberName,
            ),
            if (session.memberCode.isNotEmpty)
              _infoRow(
                Icons.badge_outlined,
                session.memberCode,
              ),
            _infoRow(
              Icons.category_outlined,
              session.sessionType.replaceAll('_', ' '),
            ),
            _infoRow(
              Icons.calendar_today_outlined,
              _formatDate(session.startAt),
            ),
            _infoRow(
              Icons.access_time,
              '${_formatTime(session.startAt)} - '
                  '${_formatTime(session.endAt)}',
            ),
            if (session.notes != null &&
                session.notes!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                session.notes!,
                style: const TextStyle(
                  color: _mutedColor,
                  fontSize: 12,
                ),
              ),
            ],
            if (isScheduled) ...[
              const SizedBox(height: 12),
              const Divider(color: _borderColor),
              Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _cancelSession(session),
                    icon: const Icon(
                      Icons.cancel_outlined,
                      color: Colors.redAccent,
                      size: 18,
                    ),
                    label: const Text(
                      'Cancel',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _completeSession(session),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(
                      Icons.check_circle_outline,
                      size: 18,
                    ),
                    label: const Text('Complete'),
                  ),
                ),
              ],
            ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 16, color: _mutedColor),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: _mutedColor,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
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
              Icons.error_outline,
              color: Colors.redAccent,
              size: 45,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Unable to load sessions.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _mutedColor),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSessions,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
