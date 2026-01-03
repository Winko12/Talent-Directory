import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:talent_directory/features/people/domain/attribute_model.dart';
import 'package:talent_directory/features/people/presentation/screens/person_detail_screen.dart';

import '../../domain/person_model.dart';
import '../widgets/person_card.dart';
import 'add_person_screen.dart';

class CategoryListPage extends StatefulWidget {
  final String category;
  final Isar isar;

  const CategoryListPage({
    super.key,
    required this.isar,
    required this.category,
  });

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  // Pagination & Scrolling
  final ScrollController _scrollController = ScrollController();
  final List<Person> _people = [];

  final int _limit = 20;
  bool _hasMore = true;
  bool _isLoading = false;
  int _currentOffset = 0;

  // Search & Filter
  String _searchQuery = '';
  Timer? _debounce;
  bool _isAlphabetical = false;

  RangeValues _ageRange = const RangeValues(18, 60);
  String? _selectedNationality;
  String? _selectedEthnicity;
  String? _selectedBodyType;

  List<String> _ethnicities = [];
  List<String> _nationalities = [];
  List<String> _bodyTypes = [];

  @override
  void initState() {
    super.initState();
    _fetchPage(isInitial: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // Detect when user reaches bottom
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoading && _hasMore) {
        _fetchPage();
      }
    }
  }

  Future<void> _loadFilterOptions() async {
    final attrs = await widget.isar.attributes.where().findAll();
    setState(() {
      _ethnicities = attrs
          .where((e) => e.type == 'ethnicity')
          .map((e) => e.name)
          .toList();
      _nationalities = attrs
          .where((e) => e.type == 'nationality')
          .map((e) => e.name)
          .toList();
      _bodyTypes = attrs
          .where((e) => e.type == 'body_type')
          .map((e) => e.name)
          .toList();
    });
  }

  // Fetch data logic
  Future<void> _fetchPage({bool isInitial = false}) async {
    if (isInitial) {
      if (mounted) {
        setState(() {
          _currentOffset = 0;
          _people.clear();
          _hasMore = true;
        });
      }
    }

    // Prevent multiple simultaneous loads
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    try {
      // 1. Get the query that includes your search + filters
      final query = _buildQuery();

      // 2. Execute with current offset and limit
      final results = await query
          .offset(_currentOffset)
          .limit(_limit)
          .findAll();

      if (mounted) {
        setState(() {
          _isLoading = false;
          _people.addAll(results);
          _currentOffset += _limit;

          // If we got fewer results than the limit, there's no more data
          if (results.length < _limit) _hasMore = false;
        });
      }
    } catch (e) {
      debugPrint("Search error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Search with Debounce
  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchQuery = value;
      _fetchPage(isInitial: true);
    });
  }

  QueryBuilder<Person, Person, QAfterSortBy> _buildQuery() {
    var query = widget.isar.persons.filter().categoryEqualTo(
      widget.category.toLowerCase(),
    );

    if (_searchQuery.isNotEmpty) {
      query = query.group(
        (q) => q
            .nameContains(_searchQuery, caseSensitive: false)
            .or()
            .altNamesElementContains(_searchQuery, caseSensitive: false),
      );
    }

    if (_selectedEthnicity != null) {
      query = query.ethnicityEqualTo(_selectedEthnicity!);
    }
    if (_selectedNationality != null) {
      query = query.nationalityEqualTo(_selectedNationality!);
    }
    if (_selectedBodyType != null) {
      query = query.bodyTypeEqualTo(_selectedBodyType!);
    }

    final now = DateTime.now();
    final minDob = DateTime(
      now.year - _ageRange.end.toInt(),
      now.month,
      now.day,
    );
    final maxDob = DateTime(
      now.year - _ageRange.start.toInt(),
      now.month,
      now.day,
    );
    query = query.dobBetween(minDob, maxDob);

    return query.sortByName();
  }

  void _pickRandom() async {
    HapticFeedback.mediumImpact();
    final query = _buildQuery();
    final filteredPeople = await query.findAll();
    if (filteredPeople.isEmpty) return;
    if (!mounted) return;
    SystemSound.play(SystemSoundType.click);
    final randomPerson = (List<Person>.from(filteredPeople)..shuffle()).first;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Filtered Random Picker"),
        content: Text(
          "Selected: ${randomPerson.name}\nAge: ${randomPerson.age}",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    prefixIcon: const Icon(LucideIcons.search),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                icon: Icon(
                  _isAlphabetical
                      ? LucideIcons.arrowUpAZ
                      : LucideIcons.calendar,
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() => _isAlphabetical = !_isAlphabetical);
                  _fetchPage(isInitial: true);
                },
              ),
              IconButton.filledTonal(
                icon: const Icon(LucideIcons.filter),
                onPressed: () async {
                  HapticFeedback.lightImpact();
                  await _loadFilterOptions(); // Load dynamic data first
                  _showFilterSheet();
                },
              ),
            ],
          ),
        ),

        // Result Header
        if (_people.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${_people.length} Loaded",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  icon: const Icon(LucideIcons.shuffle, size: 18),
                  label: const Text("Random"),
                  onPressed: _pickRandom,
                ),
              ],
            ),
          ),

        // List
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            itemCount: _people.length + (_hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _people.length) {
                return const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final person = _people[index];
              return PersonCard(
                person: person,
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PersonDetailScreen(person: person, isar: widget.isar),
                    ),
                  );
                },
                onLongPress: () {
                  HapticFeedback.mediumImpact();
                  _editPerson(person);
                },
                onDelete: () async {
                  HapticFeedback.vibrate();
                  await widget.isar.writeTxn(
                    () => widget.isar.persons.delete(person.id),
                  );
                  _fetchPage(isInitial: true);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _editPerson(Person person) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (c) => AddPersonScreen(
          category: widget.category,
          person: person,
          isar: widget.isar,
        ),
      ),
    );
    if (updated != null) {
      await widget.isar.writeTxn(() => widget.isar.persons.put(updated));
      _fetchPage(isInitial: true);
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize:
                MainAxisSize.min, // Prevents the sheet from taking full screen
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Filters",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {
                      setModalState(() {
                        _selectedEthnicity = null;
                        _selectedNationality = null;
                        _selectedBodyType = null;
                        _ageRange = const RangeValues(18, 60);
                      });
                      setState(() {}); // Sync parent state
                    },
                    child: const Text("Clear All"),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Age Slider
              Text(
                "Age Range: ${_ageRange.start.round()} - ${_ageRange.end.round()}",
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              RangeSlider(
                values: _ageRange,
                min: 18,
                max: 80,
                divisions: 62,
                labels: RangeLabels(
                  _ageRange.start.round().toString(),
                  _ageRange.end.round().toString(),
                ),
                onChanged: (val) {
                  setModalState(() => _ageRange = val);
                  setState(() => _ageRange = val);
                },
              ),

              // Dropdowns
              _buildFilterDropdown(
                "Ethnicity",
                _selectedEthnicity,
                _ethnicities,
                (val) {
                  setModalState(() => _selectedEthnicity = val);
                  setState(() => _selectedEthnicity = val);
                },
              ),
              _buildFilterDropdown(
                "Nationality",
                _selectedNationality,
                _nationalities,
                (val) {
                  setModalState(() => _selectedNationality = val);
                  setState(() => _selectedNationality = val);
                },
              ),
              _buildFilterDropdown("Body Type", _selectedBodyType, _bodyTypes, (
                val,
              ) {
                setModalState(() => _selectedBodyType = val);
                setState(() => _selectedBodyType = val);
              }),

              const SizedBox(height: 30),

              // Apply Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.mediumImpact(); // Confirm the filter application
                    SystemSound.play(SystemSoundType.click);
                    Navigator.pop(context);
                    _fetchPage(isInitial: true);
                  },
                  child: const Text("Apply Filters"),
                ),
              ),
              // Add extra padding for bottom safe area
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterDropdown(
    String label,
    String? value,
    List<String> options,
    Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String?>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: null, child: Text("All")),
        ...options.map((e) => DropdownMenuItem(value: e, child: Text(e))),
      ],
      onChanged: onChanged,
    );
  }
}
