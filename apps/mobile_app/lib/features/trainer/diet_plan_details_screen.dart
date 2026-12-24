
import 'package:material_ui/material_ui.dart';

import 'diet_plan_model.dart';
import 'diet_plan_service.dart';
import 'create_diet_plan_screen.dart';

class DietPlanDetailsScreen extends StatefulWidget {
  final String dietPlanId;

  const DietPlanDetailsScreen({
    super.key,
    required this.dietPlanId,
  });

  @override
  State<DietPlanDetailsScreen> createState() =>
      _DietPlanDetailsScreenState();
}

class _DietPlanDetailsScreenState
    extends State<DietPlanDetailsScreen> {
  DietPlan? _plan;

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
    _loadDetails();
  }

  Future<void> _openEditScreen() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateDietPlanScreen(
          dietPlanId: widget.dietPlanId,
        ),
      ),
    );

    if (updated == true && mounted) {
      await _loadDetails();
    }
  }

  Future<void> _loadDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result =
          await DietPlanService.getDietPlanById(
        widget.dietPlanId,
      );

      if (!mounted) return;

      setState(() {
        _plan = result;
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

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not specified';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Diet Plan Details'),
        actions: [
          if (_plan != null)
            IconButton(
              tooltip: 'Edit Diet Plan',
              icon: const Icon(Icons.edit_outlined),
              onPressed: _openEditScreen,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: _accentColor,
              ),
            )
          : _errorMessage != null
              ? _buildError()
              : _buildDetails(),
    );
  }

  Widget _buildDetails() {
    final plan = _plan!;

    return RefreshIndicator(
      onRefresh: _loadDetails,
      color: _accentColor,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeader(plan),
          const SizedBox(height: 18),
          _buildNutritionCard(plan.targetNutrition),
          const SizedBox(height: 20),
          const Text(
            'Weekly Meal Schedule',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (plan.days.isEmpty)
            _emptyMessage('No meal schedule available.')
          else
            for (final day in plan.days) ...[
              _buildDayCard(day),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }

  Widget _buildHeader(DietPlan plan) {
    final statusColor = _statusColor(plan.status);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Member: ${plan.memberName}',
            style: const TextStyle(
              color: _mutedColor,
              fontSize: 13,
            ),
          ),
          if (plan.description != null &&
              plan.description!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              plan.description!,
              style: const TextStyle(
                color: _mutedColor,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Start: ${_formatDate(plan.startDate)}',
                  style: const TextStyle(
                    color: _mutedColor,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                plan.status.toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'End: ${_formatDate(plan.endDate)}',
            style: const TextStyle(
              color: _mutedColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionCard(DietNutrition nutrition) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Target Daily Nutrition',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: [
              _nutritionItem(
                'Calories',
                '${nutrition.calories.toStringAsFixed(0)} kcal',
              ),
              _nutritionItem(
                'Protein',
                '${nutrition.protein.toStringAsFixed(1)} g',
              ),
              _nutritionItem(
                'Carbs',
                '${nutrition.carbs.toStringAsFixed(1)} g',
              ),
              _nutritionItem(
                'Fat',
                '${nutrition.fat.toStringAsFixed(1)} g',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _nutritionItem(String label, String value) {
    return Container(
      width: 135,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3045),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _mutedColor,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: _accentColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(DietDay day) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            day.title?.isNotEmpty == true
                ? day.title!
                : day.dayName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (day.trainerNotes != null &&
              day.trainerNotes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              day.trainerNotes!,
              style: const TextStyle(
                color: _mutedColor,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (day.meals.isEmpty)
            _emptyMessage('No meals added for this day.')
          else
            for (final meal in day.meals) ...[
              _buildMeal(meal),
              const SizedBox(height: 10),
            ],
          const Divider(color: _borderColor),
          Text(
            'Daily Nutrition: '
            '${day.nutritionSummary.calories.toStringAsFixed(0)} kcal  •  '
            'Protein ${day.nutritionSummary.protein.toStringAsFixed(1)} g',
            style: const TextStyle(
              color: _accentColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeal(DietMeal meal) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3045),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  meal.mealType,
                  style: const TextStyle(
                    color: _accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (meal.time != null && meal.time!.isNotEmpty)
                Text(
                  meal.time!,
                  style: const TextStyle(
                    color: _mutedColor,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          if (meal.notes != null && meal.notes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              meal.notes!,
              style: const TextStyle(
                color: _mutedColor,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 10),
          if (meal.foodItems.isEmpty)
            _emptyMessage('No food items added.')
          else
            for (int i = 0; i < meal.foodItems.length; i++)
              _buildFoodItem(meal.foodItems[i], i + 1),
        ],
      ),
    );
  }

  Widget _buildFoodItem(DietFoodItem item, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index. ${item.name}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Quantity: ${item.quantity}',
            style: const TextStyle(
              color: _mutedColor,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 12,
            runSpacing: 5,
            children: [
              _foodNutrition(
                '${item.nutrition.calories.toStringAsFixed(0)} kcal',
              ),
              _foodNutrition(
                'P: ${item.nutrition.protein.toStringAsFixed(1)} g',
              ),
              _foodNutrition(
                'C: ${item.nutrition.carbs.toStringAsFixed(1)} g',
              ),
              _foodNutrition(
                'F: ${item.nutrition.fat.toStringAsFixed(1)} g',
              ),
            ],
          ),
          if (item.instructions != null &&
              item.instructions!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Instructions: ${item.instructions}',
              style: const TextStyle(
                color: _mutedColor,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _foodNutrition(String value) {
    return Text(
      value,
      style: const TextStyle(
        color: _accentColor,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _emptyMessage(String message) {
    return Text(
      message,
      style: const TextStyle(
        color: _mutedColor,
        fontSize: 12,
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
            Text(
              _errorMessage ?? 'Unable to load diet plan.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _mutedColor),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDetails,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
