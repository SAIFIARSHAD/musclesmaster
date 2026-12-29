
import 'package:material_ui/material_ui.dart';

import '../trainer/fitness_progress_model.dart';
import '../trainer/fitness_progress_service.dart';

class MemberFitnessProgressScreen extends StatefulWidget {
  const MemberFitnessProgressScreen({super.key});

  @override
  State<MemberFitnessProgressScreen> createState() =>
      _MemberFitnessProgressScreenState();
}

class _MemberFitnessProgressScreenState
    extends State<MemberFitnessProgressScreen> {
  bool _isLoading = true;
  String? _error;
  List<FitnessProgress> _progressList = [];

  static const Color _navy = Color(0xFF07111D);
  static const Color _card = Color(0xFF102438);
  static const Color _orange = Color(0xFFFF762D);
  static const Color _muted = Color(0xFFADB9C8);

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final records = await FitnessProgressService.getMyProgress();

      if (!mounted) return;

      setState(() {
        _progressList = records;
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

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();
    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year}';
  }

  Widget _metric(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _navy,
          borderRadius: BorderRadius.circular(12),
        ),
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
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecord(FitnessProgress record, int index) {
    final measurements = record.measurements;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF26394B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: _orange,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                _formatDate(record.recordedAt),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (index == 0)
                const Text(
                  'LATEST',
                  style: TextStyle(
                    color: _orange,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _metric(
                'Weight',
                '${record.weight} kg',
              ),
              const SizedBox(width: 10),
              _metric(
                'Height',
                record.height == null
                    ? '--'
                    : '${record.height} cm',
              ),
              const SizedBox(width: 10),
              _metric(
                'Body Fat',
                record.bodyFatPercentage == null
                    ? '--'
                    : '${record.bodyFatPercentage}%',
              ),
            ],
          ),
          if (measurements != null) ...[
            const SizedBox(height: 16),
            const Text(
              'Body Measurements',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                if (measurements.chest != null)
                  Text('Chest: ${measurements.chest} cm',
                      style: const TextStyle(color: _muted)),
                if (measurements.waist != null)
                  Text('Waist: ${measurements.waist} cm',
                      style: const TextStyle(color: _muted)),
                if (measurements.hips != null)
                  Text('Hips: ${measurements.hips} cm',
                      style: const TextStyle(color: _muted)),
                if (measurements.arms != null)
                  Text('Arms: ${measurements.arms} cm',
                      style: const TextStyle(color: _muted)),
                if (measurements.thighs != null)
                  Text('Thighs: ${measurements.thighs} cm',
                      style: const TextStyle(color: _muted)),
              ],
            ),
          ],
          if (record.fitnessGoal?.isNotEmpty == true) ...[
            const SizedBox(height: 14),
            Text(
              'Goal: ${record.fitnessGoal}',
              style: const TextStyle(color: _muted),
            ),
          ],
          if (record.targetWeight != null) ...[
            const SizedBox(height: 6),
            Text(
              'Target Weight: ${record.targetWeight} kg',
              style: const TextStyle(color: _muted),
            ),
          ],
          if (record.notes?.isNotEmpty == true) ...[
            const SizedBox(height: 10),
            Text(
              record.notes!,
              style: const TextStyle(
                color: _muted,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _navy,
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        title: const Text('Fitness Progress'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _orange),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadProgress,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _progressList.isEmpty
                  ? const Center(
                      child: Text(
                        'No fitness progress records found.',
                        style: TextStyle(color: _muted),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadProgress,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Text(
                            '${_progressList.length} Progress Records',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ..._progressList.asMap().entries.map(
                                (entry) => _buildRecord(
                                  entry.value,
                                  entry.key,
                                ),
                              ),
                        ],
                      ),
                    ),
    );
  }
}
