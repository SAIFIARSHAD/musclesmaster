
import 'dart:async';

import 'package:material_ui/material_ui.dart';


import 'trainer_member_details_screen.dart';
import 'trainer_member_model.dart';
import 'trainer_members_service.dart';

class TrainerMembersScreen extends StatefulWidget {
  const TrainerMembersScreen({super.key});

  @override
  State<TrainerMembersScreen> createState() =>
      _TrainerMembersScreenState();
}

class _TrainerMembersScreenState extends State<TrainerMembersScreen> {
  static const Color _navy = Color(0xFF07111D);
  static const Color _navyLight = Color(0xFF102438);
  static const Color _orange = Color(0xFFF4510B);
  static const Color _textMuted = Color(0xFFADB9C8);
  static const Color _cardBorder = Color(0xFF26394B);

  final TrainerMembersService _service = TrainerMembersService();
  final TextEditingController _searchController = TextEditingController();

  List<TrainerMemberModel> _members = [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _selectedStatus;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _openMemberDetails(String memberId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TrainerMemberDetailsScreen(
          memberId: memberId,
        ),
      ),
    );
  }

  void _onSearchChanged(String value) {
    setState(() {});

    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 450),
      _loadMembers,
    );
  }

  void _onStatusChanged(String? status) {
    if (_selectedStatus == status) return;

    setState(() {
      _selectedStatus = status;
    });

    _searchDebounce?.cancel();
    _loadMembers();
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {});
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final members = await _service.getMyMembers(
        search: _searchController.text.trim(),
        status: _selectedStatus,
      );

      if (!mounted) return;

      setState(() {
        _members = members;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage =
            error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _refreshMembers() async {
    _searchDebounce?.cancel();
    await _loadMembers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _navy,
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Members',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: _orange,
          backgroundColor: _navyLight,
          onRefresh: _refreshMembers,
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _buildSearchAndFilters(),
        const SizedBox(height: 20),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 70),
            child: Center(
              child: CircularProgressIndicator(color: _orange),
            ),
          )
        else if (_errorMessage != null)
          _buildErrorContent()
        else if (_members.isEmpty)
          _buildEmptyContent()
        else ...[
          _buildSummaryCard(),
          const SizedBox(height: 20),
          const Text(
            'Assigned Members',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ..._members.map(_buildMemberCard),
        ],
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          textInputAction: TextInputAction.search,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: 'Search name, member ID or mobile',
            hintStyle: const TextStyle(
              color: _textMuted,
              fontSize: 12,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: _textMuted,
            ),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    onPressed: _clearSearch,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: _textMuted,
                    ),
                  )
                : null,
            filled: true,
            fillColor: _navyLight,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 14,
              horizontal: 15,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: _orange,
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Filter by Status',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            _buildFilterButton('All', null),
            _buildFilterButton('Active', 'ACTIVE'),
            _buildFilterButton('Inactive', 'INACTIVE'),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterButton(String label, String? status) {
    final isSelected = _selectedStatus == status;

    return InkWell(
      onTap: () => _onStatusChanged(status),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: isSelected ? _orange : _navyLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _orange : _cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_navyLight, Color(0xFF19334A)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: _orange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.groups_rounded,
              color: _orange,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Matching Members',
                  style: TextStyle(
                    color: _textMuted,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Based on your search and filter',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${_members.length}',
            style: const TextStyle(
              color: _orange,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard(TrainerMemberModel member) {
    final initials = [
      member.firstName,
      member.lastName,
    ]
        .where((name) => name.isNotEmpty)
        .map((name) => name[0].toUpperCase())
        .take(2)
        .join();

    final isActive = member.status.toUpperCase() == 'ACTIVE';

    return InkWell(
      onTap: () => _openMemberDetails(member.id),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: _navyLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _cardBorder),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: _orange.withValues(alpha: 0.15),
              child: Text(
                initials.isEmpty ? 'M' : initials,
                style: const TextStyle(
                  color: _orange,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.fullName.isEmpty
                        ? 'Unnamed Member'
                        : member.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    member.memberCode.isEmpty
                        ? 'Member ID unavailable'
                        : 'ID: ${member.memberCode}',
                    style: const TextStyle(
                      color: _textMuted,
                      fontSize: 12,
                    ),
                  ),
                  if (member.mobile.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          color: _textMuted,
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            member.mobile,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.green.withValues(alpha: 0.13)
                    : Colors.orange.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                member.status.isEmpty ? 'UNKNOWN' : member.status,
                style: TextStyle(
                  color: isActive
                      ? Colors.greenAccent
                      : Colors.orangeAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.chevron_right_rounded,
              color: _textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyContent() {
    final hasFilters =
        _searchController.text.trim().isNotEmpty ||
        _selectedStatus != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 65),
      child: Column(
        children: [
          const Icon(
            Icons.group_off_rounded,
            color: _textMuted,
            size: 58,
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? 'No Matching Members' : 'No Members Assigned',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Try changing your search or filter.'
                : 'Members assigned to you will appear here.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 65),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: Colors.orangeAccent,
            size: 55,
          ),
          const SizedBox(height: 16),
          const Text(
            'Unable to Load Members',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _errorMessage ?? 'Something went wrong.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _textMuted),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadMembers,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _orange,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
