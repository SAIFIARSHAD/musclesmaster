
import 'package:material_ui/material_ui.dart';

import 'create_diet_plan_screen.dart';
import 'diet_plan_details_screen.dart';
import 'diet_plan_model.dart';
import 'diet_plan_service.dart';

class DietPlanListScreen extends StatefulWidget {
  const DietPlanListScreen({super.key});

  @override
  State<DietPlanListScreen> createState() => _DietPlanListScreenState();
}

class _DietPlanListScreenState extends State<DietPlanListScreen> {
  List<DietPlan> _plans = [];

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
    _loadDietPlans();
  }

  Future<void> _loadDietPlans() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await DietPlanService.getTrainerDietPlans();

      if (!mounted) return;

      setState(() {
        _plans = result;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openCreateDietPlan() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateDietPlanScreen(),
      ),
    );

    if (created == true && mounted) {
      await _loadDietPlans();
    }
  }

  Future<void> _openDetails(DietPlan plan) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DietPlanDetailsScreen(
          dietPlanId: plan.id,
        ),
      ),
    );

    if (updated == true && mounted) {
      await _loadDietPlans();
    }
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return const Color(0xFF2ECC71);
      case 'COMPLETED':
        return const Color(0xFF5DADE2);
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
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3045),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: _accentColor,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not specified';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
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
          'Diet Plans',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Create Diet Plan',
            onPressed: _openCreateDietPlan,
            icon: const Icon(Icons.add_circle_outline),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDietPlan,
        backgroundColor: _accentColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Create Plan'),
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

    if (_plans.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadDietPlans,
        color: _accentColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Icon(
              Icons.restaurant_menu,
              size: 55,
              color: _mutedColor,
            ),
            SizedBox(height: 16),
            Center(
              child: Text(
                'No diet plans available',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
            SizedBox(height: 8),
            Center(
              child: Text(
                'Tap Create Plan to create the first diet plan.',
                style: TextStyle(color: _mutedColor),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDietPlans,
      color: _accentColor,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        itemCount: _plans.length,
        itemBuilder: (context, index) {
          return _buildPlanCard(_plans[index]);
        },
      ),
    );
  }

  Widget _buildPlanCard(DietPlan plan) {
    return Card(
      color: _cardColor,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openDetails(plan),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.restaurant_menu,
                    color: _accentColor,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      plan.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: _mutedColor,
                    size: 15,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                plan.memberName,
                style: const TextStyle(
                  color: _mutedColor,
                  fontSize: 13,
                ),
              ),
              if (plan.description != null &&
                  plan.description!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  plan.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _mutedColor,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _infoChip(
                    Icons.restaurant,
                    '${plan.totalMeals} Meals',
                  ),
                  _infoChip(
                    Icons.fastfood,
                    '${plan.totalFoodItems} Food Items',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: _borderColor),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Start: ${_formatDate(plan.startDate)}',
                      style: const TextStyle(
                        color: _mutedColor,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  _statusChip(plan.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'End: ${_formatDate(plan.endDate)}',
                style: const TextStyle(
                  color: _mutedColor,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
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
              _errorMessage ?? 'Unable to load diet plans.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _mutedColor),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDietPlans,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
