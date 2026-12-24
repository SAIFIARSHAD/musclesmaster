import 'package:material_ui/material_ui.dart';

import 'diet_plan_service.dart';
import 'trainer_member_model.dart';
import 'trainer_members_service.dart';

class CreateDietPlanScreen extends StatefulWidget {
  final String? dietPlanId;

  const CreateDietPlanScreen({
    super.key,
    this.dietPlanId,
  });

  @override
  State<CreateDietPlanScreen> createState() =>
      _CreateDietPlanScreenState();
}

class _CreateDietPlanScreenState extends State<CreateDietPlanScreen> {
  static const Color _background = Color(0xFF07111D);
  static const Color _cardColor = Color(0xFF102438);
  static const Color _borderColor = Color(0xFF26394B);
  static const Color _mutedColor = Color(0xFFADB9C8);
  static const Color _accentColor = Color(0xFFFF762D);

  static const List<String> _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _mealTypes = [
    'BREAKFAST',
    'LUNCH',
    'SNACKS',
    'DINNER',
  ];

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();

  final TrainerMembersService _membersService =
      TrainerMembersService();

  List<TrainerMemberModel> _members = [];

  // Multiple member selection.
  final Set<String> _selectedMemberIds = {};

  // Multiple day selection. Monday = 1, Sunday = 7.
  final Set<int> _selectedDays = {1};

  // Same meal template will be applied to all selected days.
  final List<_MealDraft> _templateMeals = [];

  DateTime? _startDate;
  DateTime? _endDate;

  bool _isLoadingMembers = true;
  bool _isLoadingExistingPlan = false;
  bool _isSaving = false;

  bool get _isEditMode => widget.dietPlanId != null;

  String? _membersError;

  @override
  void initState() {
    super.initState();

    _startDate = DateTime.now();
    _loadInitialData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();

    for (final meal in _templateMeals) {
      meal.dispose();
    }

    super.dispose();
  }

  Future<void> _loadMembers() async {
    setState(() {
      _isLoadingMembers = true;
      _membersError = null;
    });

    try {
      final members =
          await _membersService.getMyMembers(limit: 100);

      if (!mounted) return;

      setState(() {
        _members = members;

        // Remove IDs which are no longer in the loaded member list.
        _selectedMemberIds.removeWhere(
          (id) => !members.any((member) => member.id == id),
        );
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _membersError = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingMembers = false);
      }
    }
  }

  Future<void> _loadInitialData() async {
    await _loadMembers();

    if (!_isEditMode || !mounted) return;

    setState(() => _isLoadingExistingPlan = true);

    try {
      final plan = await DietPlanService.getDietPlanById(
        widget.dietPlanId!,
      );

      if (!mounted) return;

      setState(() {
        _nameController.text = plan.name;
        _descriptionController.text = plan.description ?? '';
        _startDate = plan.startDate ?? DateTime.now();
        _endDate = plan.endDate;

        _caloriesController.text = plan.targetNutrition.calories.toString();
        _proteinController.text = plan.targetNutrition.protein.toString();
        _carbsController.text = plan.targetNutrition.carbs.toString();
        _fatController.text = plan.targetNutrition.fat.toString();

        _selectedMemberIds
          ..clear()
          ..addAll(
            plan.assignedMembers
                .map((member) => member.id)
                .where((id) => id.isNotEmpty),
          );

        if (_selectedMemberIds.isEmpty && plan.memberId.isNotEmpty) {
          _selectedMemberIds.add(plan.memberId);
        }

        for (final meal in _templateMeals) {
          meal.dispose();
        }
        _templateMeals.clear();
        _selectedDays.clear();

        final sortedDays = [...plan.days]
          ..sort((a, b) => a.dayOfWeek.compareTo(b.dayOfWeek));

        for (final day in sortedDays) {
          _selectedDays.add(day.dayOfWeek);
        }
        if (_selectedDays.isEmpty) _selectedDays.add(1);

        // The form uses one common meal template for all selected days.
        if (sortedDays.isNotEmpty) {
          for (final meal in sortedDays.first.meals) {
            final mealDraft = _MealDraft(meal.mealType);
            mealDraft.time.text = meal.time ?? '';
            mealDraft.notes.text = meal.notes ?? '';

            for (final food in meal.foodItems) {
              final foodDraft = _FoodDraft();
              foodDraft.name.text = food.name;
              foodDraft.quantity.text = food.quantity;
              foodDraft.instructions.text = food.instructions ?? '';
              foodDraft.calories.text = food.nutrition.calories.toString();
              foodDraft.protein.text = food.nutrition.protein.toString();
              foodDraft.carbs.text = food.nutrition.carbs.toString();
              foodDraft.fat.text = food.nutrition.fat.toString();
              mealDraft.foodItems.add(foodDraft);
            }
            _templateMeals.add(mealDraft);
          }
        }
      });
    } catch (error) {
      if (mounted) {
        _showMessage('Unable to load diet plan: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingExistingPlan = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _cardColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // --------------------------------------------------
  // MEMBER SELECTION
  // --------------------------------------------------

  void _toggleMember(String id, bool selected) {
    if (!selected &&
        _selectedMemberIds.contains(id) &&
        _selectedMemberIds.length == 1) {
      _showMessage('At least one member must remain selected.');
      return;
    }

    setState(() {
      if (selected) {
        _selectedMemberIds.add(id);
      } else {
        _selectedMemberIds.remove(id);
      }
    });
  }

  // --------------------------------------------------
  // DATE SELECTION
  // --------------------------------------------------

  Future<void> _pickDate({
    required bool isStart,
  }) async {
    final initial = isStart
        ? (_startDate ?? DateTime.now())
        : (_endDate ?? _startDate ?? DateTime.now());

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: _accentColor,
              surface: _cardColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) return;

    setState(() {
      if (isStart) {
        _startDate = picked;

        if (_endDate != null &&
            _endDate!.isBefore(picked)) {
          _endDate = null;
        }
      } else {
        _endDate = picked;
      }
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // --------------------------------------------------
  // MEAL MANAGEMENT
  // --------------------------------------------------

  void _addMeal(String mealType) {
    if (_templateMeals.any(
      (meal) => meal.mealType == mealType,
    )) {
      _showMessage('$mealType is already added.');
      return;
    }

    setState(() {
      _templateMeals.add(_MealDraft(mealType));
    });
  }

  void _removeMeal(_MealDraft meal) {
    setState(() {
      _templateMeals.remove(meal);
      meal.dispose();
    });
  }

  void _addFood(_MealDraft meal) {
    setState(() {
      meal.foodItems.add(_FoodDraft());
    });
  }

  void _removeFood(
    _MealDraft meal,
    _FoodDraft food,
  ) {
    setState(() {
      meal.foodItems.remove(food);
      food.dispose();
    });
  }

  double _number(TextEditingController controller) {
    return double.tryParse(controller.text.trim()) ?? 0;
  }

  // --------------------------------------------------
  // VALIDATION
  // --------------------------------------------------

  bool _validate() {
    if (_selectedMemberIds.isEmpty) {
      _showMessage('Please select at least one member.');
      return false;
    }

    if (_nameController.text.trim().isEmpty) {
      _showMessage('Please enter diet plan name.');
      return false;
    }

    if (_startDate == null) {
      _showMessage('Please select a start date.');
      return false;
    }

    if (_endDate != null &&
        _endDate!.isBefore(_startDate!)) {
      _showMessage(
        'End date cannot be before start date.',
      );
      return false;
    }

    if (_selectedDays.isEmpty) {
      _showMessage('Please select at least one day.');
      return false;
    }

    if (_templateMeals.isEmpty) {
      _showMessage('Please add at least one meal.');
      return false;
    }

    for (final meal in _templateMeals) {
      if (meal.foodItems.isEmpty) {
        _showMessage(
          'Add at least one food item to every meal.',
        );
        return false;
      }

      for (final food in meal.foodItems) {
        if (food.name.text.trim().isEmpty ||
            food.quantity.text.trim().isEmpty) {
          _showMessage(
            'Every food item needs a name and quantity.',
          );
          return false;
        }
      }
    }

    return true;
  }

  // --------------------------------------------------
  // BUILD API PAYLOAD
  // --------------------------------------------------

  List<Map<String, dynamic>> _buildDaysPayload() {
    final days = <Map<String, dynamic>>[];

    final sortedDays = _selectedDays.toList()..sort();

    for (final day in sortedDays) {
      days.add({
        'dayOfWeek': day,
        'title': _dayNames[day - 1],
        'meals': _templateMeals.map((meal) {
          return {
            'mealType': meal.mealType,

            if (meal.time.text.trim().isNotEmpty)
              'time': meal.time.text.trim(),

            if (meal.notes.text.trim().isNotEmpty)
              'notes': meal.notes.text.trim(),

            'foodItems': meal.foodItems.map((food) {
              return {
                'name': food.name.text.trim(),
                'quantity': food.quantity.text.trim(),

                if (food.instructions.text.trim().isNotEmpty)
                  'instructions':
                      food.instructions.text.trim(),

                'calories': _number(food.calories),
                'protein': _number(food.protein),
                'carbs': _number(food.carbs),
                'fat': _number(food.fat),
              };
            }).toList(),
          };
        }).toList(),

        // Backend calculates nutrition summary.
        'nutritionSummary': {
          'calories': 0,
          'protein': 0,
          'carbs': 0,
          'fat': 0,
        },
      });
    }

    return days;
  }

  // --------------------------------------------------
  // SAVE DIET PLAN FOR MULTIPLE MEMBERS
  // --------------------------------------------------


Future<void> _saveDietPlan() async {
    if (_isSaving || !_validate()) return;

    final selectedMemberIds = _members
        .where((member) => _selectedMemberIds.contains(member.id))
        .map((member) => member.id)
        .toList();

    if (selectedMemberIds.isEmpty) {
      _showMessage('Please keep at least one member selected.');
      return;
    }

    final daysPayload = _buildDaysPayload();
    final targetNutrition = {
      'calories': _number(_caloriesController),
      'protein': _number(_proteinController),
      'carbs': _number(_carbsController),
      'fat': _number(_fatController),
    };

    setState(() => _isSaving = true);

    try {
      if (_isEditMode) {
        await DietPlanService.updateDietPlan(
          dietPlanId: widget.dietPlanId!,
          memberIds: selectedMemberIds,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          startDate: _startDate!,
          endDate: _endDate,
          targetNutrition: targetNutrition,
          days: daysPayload,
        );
      } else {
        await DietPlanService.createDietPlan(
          memberIds: selectedMemberIds,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          startDate: _startDate!,
          endDate: _endDate,
          targetNutrition: targetNutrition,
          days: daysPayload,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Diet plan updated for ${selectedMemberIds.length} members.'
                : 'Diet plan assigned successfully to ${selectedMemberIds.length} members.',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }


  // MAIN UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _isEditMode ? 'Edit Diet Plan' : 'Create Diet Plan',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoadingExistingPlan
          ? const Center(
              child: CircularProgressIndicator(
                color: _accentColor,
              ),
            )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMemberSection(),
            const SizedBox(height: 20),

            _buildPlanDetails(),
            const SizedBox(height: 20),

            _buildNutritionSection(),
            const SizedBox(height: 20),

            _buildWeeklySchedule(),
            const SizedBox(height: 20),

            _buildMealsSection(),
            const SizedBox(height: 20),

            _buildSaveButton(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // MEMBER SECTION
  // --------------------------------------------------


Widget _buildMemberSection() {
  final selectedMembers = _members
      .where((member) =>
          _selectedMemberIds.contains(member.id))
      .toList();

  return _sectionCard(
    title: _isEditMode ? 'Manage Assigned Members' : 'Select Members',
    icon: Icons.people_outline_rounded,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_isLoadingMembers)
          const Center(
            child: CircularProgressIndicator(
              color: _accentColor,
            ),
          )
        else if (_membersError != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _membersError!,
                style: const TextStyle(
                  color: Colors.redAccent,
                ),
              ),
              TextButton(
                onPressed: _loadMembers,
                child: const Text('Retry'),
              ),
            ],
          )
        else if (_members.isEmpty)
          const Text(
            'No assigned members found.',
            style: TextStyle(color: _mutedColor),
          )
        else ...[
          InkWell(
            onTap: _showMemberPicker,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 16,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF1A3045),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _borderColor),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.person_search_rounded,
                    color: _accentColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedMemberIds.isEmpty
                              ? 'Choose members'
                              : '${_selectedMemberIds.length} '
                                  'members selected',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedMemberIds.isEmpty
                              ? 'Tap to select multiple members'
                              : 'Tap to change selection',
                          style: const TextStyle(
                            color: _mutedColor,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: _mutedColor,
                    size: 26,
                  ),
                ],
              ),
            ),
          ),

          if (selectedMembers.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: selectedMembers.map((member) {
                final name = member.fullName.isEmpty
                    ? member.memberCode
                    : member.fullName;

                return Chip(
                  label: Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                  ),
                  backgroundColor: const Color(0xFF263E53),
                  deleteIcon: const Icon(
                    Icons.close,
                    color: _mutedColor,
                    size: 16,
                  ),
                  onDeleted: () {
                    _toggleMember(member.id, false);
                  },
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],
        ],
      ],
    ),
  );
}

// --------------------------------------------------
// SEARCHABLE MULTI-SELECT MEMBER BOTTOM SHEET
// --------------------------------------------------

Future<void> _showMemberPicker() async {
  final searchController = TextEditingController();

  // Temporary selection. Changes are applied after Done.
  final tempSelectedIds = <String>{
    ..._selectedMemberIds,
  };

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: _cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(22),
      ),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final query = searchController.text
              .trim()
              .toLowerCase();

          final filteredMembers = _members.where((member) {
            final name = member.fullName.toLowerCase();
            final code = member.memberCode.toLowerCase();

            return name.contains(query) ||
                code.contains(query);
          }).toList();

          final allSelected =
              _members.isNotEmpty &&
              _members.every(
                (member) => tempSelectedIds.contains(member.id),
              );

          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.78,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  12,
                  18,
                  12,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: _mutedColor.withValues(
                            alpha: 0.5,
                          ),
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Select Members',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '${tempSelectedIds.length}/${_members.length}',
                          style: const TextStyle(
                            color: _accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Search field
                    TextField(
                      controller: searchController,
                      onChanged: (_) {
                        setModalState(() {});
                      },
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search name or member ID',
                        hintStyle: const TextStyle(
                          color: _mutedColor,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: _accentColor,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF1A3045),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Select all
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A3045),
                        borderRadius:
                            BorderRadius.circular(10),
                      ),
                      child: CheckboxListTile(
                        value: allSelected,
                        activeColor: _accentColor,
                        checkColor: Colors.white,
                        title: const Text(
                          'Select All Members',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        controlAffinity:
                            ListTileControlAffinity.leading,
                        onChanged: (_) {
                          setModalState(() {
                            if (allSelected) {
                              tempSelectedIds.clear();
                            } else {
                              tempSelectedIds
                                ..clear()
                                ..addAll(
                                  _members.map(
                                    (member) => member.id,
                                  ),
                                );
                            }
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Member list
                    Expanded(
                      child: filteredMembers.isEmpty
                          ? const Center(
                              child: Text(
                                'No members found.',
                                style: TextStyle(
                                  color: _mutedColor,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount:
                                  filteredMembers.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(
                                color: _borderColor,
                                height: 1,
                              ),
                              itemBuilder: (context, index) {
                                final member =
                                    filteredMembers[index];

                                final selected =
                                    tempSelectedIds.contains(
                                  member.id,
                                );

                                final name =
                                    member.fullName.isEmpty
                                        ? member.memberCode
                                        : member.fullName;

                                final subtitle =
                                    member.memberCode.isEmpty
                                        ? member.email
                                        : member.memberCode;

                                return CheckboxListTile(
                                  value: selected,
                                  activeColor: _accentColor,
                                  checkColor: Colors.white,
                                  controlAffinity:
                                      ListTileControlAffinity
                                          .leading,
                                  contentPadding:
                                      EdgeInsets.zero,
                                  title: Text(
                                    name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                    ),
                                  ),
                                  subtitle: Text(
                                    subtitle,
                                    style: const TextStyle(
                                      color: _mutedColor,
                                      fontSize: 11,
                                    ),
                                  ),
                                  onChanged: (value) {
                                    setModalState(() {
                                      if (value == true) {
                                        tempSelectedIds.add(
                                          member.id,
                                        );
                                      } else {
                                        tempSelectedIds.remove(
                                          member.id,
                                        );
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                    ),

                    const SizedBox(height: 12),

                    // Done button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (tempSelectedIds.isEmpty) {
                            _showMessage('Please select at least one member.');
                            return;
                          }

                          setState(() {
                            _selectedMemberIds
                              ..clear()
                              ..addAll(tempSelectedIds);
                          });

                          Navigator.pop(sheetContext);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accentColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Done (${tempSelectedIds.length} Selected)',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );

  searchController.dispose();
}


  // --------------------------------------------------
  // PLAN DETAILS
  // --------------------------------------------------

  Widget _buildPlanDetails() {
    return _sectionCard(
      title: 'Diet Plan Details',
      icon: Icons.edit_note_rounded,
      child: Column(
        children: [
          _textField(
            controller: _nameController,
            label: 'Plan Name',
            hint: 'e.g. Weight Loss Diet Plan',
          ),

          const SizedBox(height: 14),

          _textField(
            controller: _descriptionController,
            label: 'Description',
            hint: 'Describe the diet plan...',
            maxLines: 3,
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _dateField(
                  label: 'Start Date',
                  date: _startDate,
                  onTap: () => _pickDate(isStart: true),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _dateField(
                  label: 'End Date (optional)',
                  date: _endDate,
                  onTap: () => _pickDate(isStart: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // NUTRITION SECTION
  // --------------------------------------------------

  Widget _buildNutritionSection() {
    return _sectionCard(
      title: 'Target Daily Nutrition',
      icon: Icons.monitor_heart_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _numberField(
                  controller: _caloriesController,
                  label: 'Calories (kcal)',
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _numberField(
                  controller: _proteinController,
                  label: 'Protein (g)',
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _numberField(
                  controller: _carbsController,
                  label: 'Carbs (g)',
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _numberField(
                  controller: _fatController,
                  label: 'Fat (g)',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // WEEKLY SCHEDULE - MULTIPLE DAYS
  // --------------------------------------------------

  Widget _buildWeeklySchedule() {
    return _sectionCard(
      title: 'Weekly Schedule',
      icon: Icons.calendar_month_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select multiple days for the same diet schedule.',
            style: TextStyle(
              color: _mutedColor,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(7, (index) {
              final day = index + 1;
              final selected = _selectedDays.contains(day);

              return FilterChip(
                label: Text(
                  _dayNames[index].substring(0, 3),
                ),
                selected: selected,
                selectedColor: _accentColor,
                backgroundColor: const Color(0xFF1A3045),
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  color: selected
                      ? Colors.white
                      : _mutedColor,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      _selectedDays.add(day);
                    } else {
                      _selectedDays.remove(day);
                    }
                  });
                },
              );
            }),
          ),

          const SizedBox(height: 12),

          Text(
            '${_selectedDays.length} days selected',
            style: const TextStyle(
              color: _accentColor,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          if (_selectedDays.isNotEmpty)
            Text(
              'Same meals will be applied to: '
              '${(_selectedDays.toList()..sort()).map(
                (day) => _dayNames[day - 1].substring(0, 3),
              ).join(', ')}',
              style: const TextStyle(
                color: _mutedColor,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // COMMON MEALS SECTION
  // --------------------------------------------------

  Widget _buildMealsSection() {
    final availableTypes = _mealTypes
        .where(
          (type) => !_templateMeals.any(
            (meal) => meal.mealType == type,
          ),
        )
        .toList();

    return _sectionCard(
      title: 'Meals for Selected Days',
      icon: Icons.restaurant_menu_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Same meals will be applied to '
            '${_selectedDays.length} selected days.',
            style: const TextStyle(
              color: _mutedColor,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 12),

          if (_templateMeals.isEmpty)
            const Text(
              'No meals added yet.',
              style: TextStyle(color: _mutedColor),
            ),

          for (final meal in _templateMeals)
            _buildMealCard(meal),

          const SizedBox(height: 8),

          if (availableTypes.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availableTypes.map((type) {
                return OutlinedButton.icon(
                  onPressed: () => _addMeal(type),
                  icon: const Icon(
                    Icons.add,
                    size: 16,
                  ),
                  label: Text(_mealLabel(type)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _accentColor,
                    side: const BorderSide(
                      color: _accentColor,
                    ),
                  ),
                );
              }).toList(),
            )
          else
            const Text(
              'All four meal types have been added.',
              style: TextStyle(
                color: _mutedColor,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // MEAL CARD
  // --------------------------------------------------

  Widget _buildMealCard(_MealDraft meal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3045),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _mealLabel(meal.mealType),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              IconButton(
                onPressed: () => _removeMeal(meal),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),

          _textField(
            controller: meal.time,
            label: 'Meal Time (optional)',
            hint: 'e.g. 08:00 AM',
          ),

          const SizedBox(height: 10),

          _textField(
            controller: meal.notes,
            label: 'Meal Notes (optional)',
            hint: 'Any notes for this meal...',
            maxLines: 2,
          ),

          const SizedBox(height: 12),

          for (int i = 0; i < meal.foodItems.length; i++)
            _buildFoodCard(
              meal,
              meal.foodItems[i],
              i,
            ),

          OutlinedButton.icon(
            onPressed: () => _addFood(meal),
            icon: const Icon(Icons.add),
            label: const Text('Add Food Item'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _accentColor,
              side: const BorderSide(
                color: _accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // FOOD CARD
  // --------------------------------------------------

  Widget _buildFoodCard(
    _MealDraft meal,
    _FoodDraft food,
    int index,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Food Item ${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              IconButton(
                onPressed: () => _removeFood(meal, food),
                icon: const Icon(
                  Icons.close,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),

          _textField(
            controller: food.name,
            label: 'Food Name',
            hint: 'e.g. Oats',
          ),

          const SizedBox(height: 10),

          _textField(
            controller: food.quantity,
            label: 'Quantity',
            hint: 'e.g. 50 grams',
          ),

          const SizedBox(height: 10),

          _textField(
            controller: food.instructions,
            label: 'Instructions (optional)',
            hint: 'e.g. With low-fat milk',
            maxLines: 2,
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _numberField(
                  controller: food.calories,
                  label: 'Calories',
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _numberField(
                  controller: food.protein,
                  label: 'Protein (g)',
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _numberField(
                  controller: food.carbs,
                  label: 'Carbs (g)',
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _numberField(
                  controller: food.fat,
                  label: 'Fat (g)',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SAVE BUTTON
  // --------------------------------------------------

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveDietPlan,
        style: ElevatedButton.styleFrom(
          backgroundColor: _accentColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              _accentColor.withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: _isSaving
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                _isEditMode ? 'Update Diet Plan' : 'Create Diet Plan',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  // --------------------------------------------------
  // REUSABLE UI HELPERS
  // --------------------------------------------------

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: _accentColor,
                size: 22,
              ),

              const SizedBox(width: 9),

              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          child,
        ],
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _mutedColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 7),

        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(
            color: Colors.white,
          ),
          decoration: _inputDecoration(hint),
        ),
      ],
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
  }) {
    return _textField(
      controller: controller,
      label: label,
      hint: '0',
    );
  }

  Widget _dateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _mutedColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 7),

        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1A3045),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: _borderColor),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month,
                  color: _accentColor,
                  size: 18,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    _formatDate(date),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: _mutedColor,
      ),
      filled: true,
      fillColor: const Color(0xFF1A3045),
      contentPadding: const EdgeInsets.all(14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: _borderColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: _borderColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: _accentColor,
        ),
      ),
    );
  }

  String _mealLabel(String type) {
    switch (type) {
      case 'BREAKFAST':
        return 'Breakfast';
      case 'LUNCH':
        return 'Lunch';
      case 'SNACKS':
        return 'Snacks';
      case 'DINNER':
        return 'Dinner';
      default:
        return type;
    }
  }
}

// --------------------------------------------------
// MEAL DRAFT MODEL
// --------------------------------------------------

class _MealDraft {
  final String mealType;

  final TextEditingController time =
      TextEditingController();

  final TextEditingController notes =
      TextEditingController();

  final List<_FoodDraft> foodItems = [];

  _MealDraft(this.mealType);

  void dispose() {
    time.dispose();
    notes.dispose();

    for (final food in foodItems) {
      food.dispose();
    }
  }
}

// --------------------------------------------------
// FOOD DRAFT MODEL
// --------------------------------------------------

class _FoodDraft {
  final TextEditingController name =
      TextEditingController();

  final TextEditingController quantity =
      TextEditingController();

  final TextEditingController instructions =
      TextEditingController();

  final TextEditingController calories =
      TextEditingController();

  final TextEditingController protein =
      TextEditingController();

  final TextEditingController carbs =
      TextEditingController();

  final TextEditingController fat =
      TextEditingController();

  void dispose() {
    name.dispose();
    quantity.dispose();
    instructions.dispose();
    calories.dispose();
    protein.dispose();
    carbs.dispose();
    fat.dispose();
  }
}
