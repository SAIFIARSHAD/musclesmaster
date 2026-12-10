
import 'package:material_ui/material_ui.dart';

import 'diet_model.dart';
import 'diet_service.dart';

class DietPlanScreen extends StatefulWidget {
  const DietPlanScreen({super.key});

  @override
  State<DietPlanScreen> createState() => _DietPlanScreenState();
}

class _DietPlanScreenState extends State<DietPlanScreen> {
  late Future<DietPlan?> _dietFuture;

  static const Color navy = Color(0xFF101C35);
  static const Color orange = Color(0xFFFF8A35);
  static const Color background = Color(0xFFF5F6FA);

  @override
  void initState() {
    super.initState();
    _loadDietPlan();
  }

  void _loadDietPlan() {
    _dietFuture = DietService.getMyDietPlan();
  }

  Future<void> _refresh() async {
    setState(_loadDietPlan);
    await _dietFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'My Diet Plan',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: navy,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<DietPlan?>(
        future: _dietFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: orange),
            );
          }

          if (snapshot.hasError) {
            return _buildError(snapshot.error.toString());
          }

          final plan = snapshot.data;

          if (plan == null) {
            return _buildEmpty();
          }

          return RefreshIndicator(
            color: orange,
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _buildPlanHeader(plan),
                const SizedBox(height: 18),
                _buildNutritionCard(
                  'Daily Nutrition Target',
                  plan.targetNutrition,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Weekly Diet Schedule',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 12),
                if (plan.days.isEmpty)
                  _buildInfoCard('No daily meals have been added yet.')
                else
                  ...plan.days.map(_buildDayCard),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlanHeader(DietPlan plan) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.restaurant_menu, color: orange, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  plan.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (plan.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              plan.description,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
          const SizedBox(height: 14),
          _headerDetail('Status', plan.status),
          _headerDetail('Start Date', _formatDate(plan.startDate)),
          _headerDetail('End Date', _formatDate(plan.endDate)),
          _headerDetail('Trainer', plan.trainer.name),
        ],
      ),
    );
  }

  Widget _headerDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          SizedBox(
            width: 95,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white60),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionCard(String title, DietNutrition nutrition) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _nutritionValue('Calories', nutrition.calories, 'kcal'),
              _nutritionValue('Protein', nutrition.protein, 'g'),
              _nutritionValue('Carbs', nutrition.carbs, 'g'),
              _nutritionValue('Fat', nutrition.fat, 'g'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _nutritionValue(String label, num value, String unit) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: orange,
            ),
          ),
          Text(
            unit,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(DietDay day) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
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
              const Icon(Icons.calendar_today, color: orange, size: 19),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  day.title.isNotEmpty ? day.title : day.dayName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ),
            ],
          ),
          if (day.trainerNotes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              day.trainerNotes,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ],
          const SizedBox(height: 12),
          if (day.meals.isEmpty)
            const Text(
              'No meals added for this day.',
              style: TextStyle(color: Colors.grey),
            )
          else
            ...day.meals.map(_buildMealCard),
          const Divider(height: 24),
          _buildNutritionCard(
            'Day Nutrition Summary',
            day.nutritionSummary,
          ),
        ],
      ),
    );
  }

  Widget _buildMealCard(DietMeal meal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.restaurant, color: orange, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  meal.displayName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: navy,
                    fontSize: 15,
                  ),
                ),
              ),
              if (meal.time.isNotEmpty)
                Text(
                  meal.time,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ...meal.foodItems.map(_buildFoodItem),
          if (meal.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Note: ${meal.notes}',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFoodItem(DietFoodItem food) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.fiber_manual_record, size: 8, color: orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  food.name,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                food.quantity,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          if (food.instructions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 4),
              child: Text(
                food.instructions,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 5),
            child: Text(
              'Calories: ${food.nutrition.calories}  |  '
              'Protein: ${food.nutrition.protein}g  |  '
              'Carbs: ${food.nutrition.carbs}g  |  '
              'Fat: ${food.nutrition.fat}g',
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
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
              'Unable to load diet plan',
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
                setState(_loadDietPlan);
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

  Widget _buildEmpty() {
    return RefreshIndicator(
      color: orange,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 150),
          Icon(Icons.no_food, size: 60, color: Colors.grey),
          SizedBox(height: 16),
          Center(
            child: Text(
              'No diet plan assigned yet',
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
              'Your trainer will assign a diet plan soon.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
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

  String _formatDate(DateTime? date) {
    if (date == null) return '—';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
