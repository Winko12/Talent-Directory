import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:talent_directory/features/people/domain/attribute_model.dart';

class ManageAttributeScreen extends StatefulWidget {
  final Isar isar;
  final String type; // 'ethnicity', 'nationality', or 'body_type'
  final String title;

  const ManageAttributeScreen({
    super.key,
    required this.isar,
    required this.type,
    required this.title,
  });

  @override
  State<ManageAttributeScreen> createState() => _ManageAttributeScreenState();
}

class _ManageAttributeScreenState extends State<ManageAttributeScreen> {
  final List<Attribute> _attributes = [];
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  int _offset = 0;
  final int _limit = 20;
  bool _hasMore = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMore(); // Initial load
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    final results = await widget.isar.attributes
        .filter()
        .typeEqualTo(widget.type, caseSensitive: false)
        .and()
        .nameContains(_searchQuery, caseSensitive: false)
        .sortByIndex()
        .offset(_offset)
        .limit(_limit)
        .findAll();

    setState(() {
      _isLoading = false;
      _attributes.addAll(results);
      _offset += _limit;
      if (results.length < _limit) _hasMore = false;
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _attributes.clear();
      _offset = 0;
      _hasMore = true;
    });
    await _loadMore();
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
            _attributes.clear();
            _offset = 0;
            _hasMore = true;
          });
          _loadMore();
        },
        decoration: InputDecoration(
          hintText: "Search ${widget.title}...",
          prefixIcon: const Icon(LucideIcons.search, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(LucideIcons.x, size: 16),
                  onPressed: () {
                    _searchController.clear();
                    _refresh();
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  void _showAddDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Add ${widget.title}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: "Enter name",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              final attr = Attribute()
                ..name = text
                ..type = widget.type;
              await widget.isar.writeTxn(
                () => widget.isar.attributes.put(attr),
              );
              if (!mounted) return;
              Navigator.pop(ctx);
              _refresh();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDelete(String name) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text("Delete Item?"),
            content: Text(
              "Are you sure you want to remove '$name'? This action cannot be undone.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  "Delete",
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          "Manage ${widget.title}",
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.black,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(), // 1. Added Search Bar here
          Expanded(
            child: _attributes.isEmpty && !_isLoading
                ? _buildEmptyState()
                : ReorderableListView.builder(
                    scrollController: _scrollController,
                    onReorderStart: (index) {
                      HapticFeedback.lightImpact(); // Small vibration when grabbing
                    },
                    padding: const EdgeInsets.all(16),
                    itemCount: _attributes.length + (_hasMore ? 1 : 0),
                    onReorder: _onReorder,
                    itemBuilder: (context, index) {
                      if (index == _attributes.length) {
                        return Center(
                          key: const ValueKey('loading_indicator'),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }
                      final item = _attributes[index];
                      return Padding(
                        key: ValueKey(item.id),
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Dismissible(
                          key: Key(item.id.toString()),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (dir) => _confirmDelete(item.name),
                          onDismissed: (dir) => _deleteItem(item.id),
                          background: _buildDeleteBackground(),
                          child: _buildAttributeCard(item),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        icon: const Icon(LucideIcons.plus),
        label: const Text("Add New"),
      ),
    );
  }

  void _onReorder(int oldIndex, int newIndex) async {
    HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click);
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final Attribute item = _attributes.removeAt(oldIndex);
      _attributes.insert(newIndex, item);
    });

    // Persist the new order to Isar
    await widget.isar.writeTxn(() async {
      for (int i = 0; i < _attributes.length; i++) {
        _attributes[i].index =
            i; // Assumes you added an 'index' field to your model
        await widget.isar.attributes.putAll(_attributes);
      }
    });
  }

  Future<void> _deleteItem(Id id) async {
    await widget.isar.writeTxn(() => widget.isar.attributes.delete(id));
    _refresh();
  }

  Widget _buildAttributeCard(Attribute item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(
          LucideIcons.gripVertical,
          color: Colors.grey.shade300,
          size: 20,
        ),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        trailing: CircleAvatar(
          radius: 14,
          backgroundColor: Colors.grey.shade50,
          child: Icon(
            LucideIcons.tag,
            size: 14,
            color: Colors.grey.shade400,
          ), // Hint for swipe
        ),
      ),
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      decoration: BoxDecoration(
        color: Colors.red.shade400,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(LucideIcons.trash2, color: Colors.white),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.packageOpen, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "No ${widget.title.toLowerCase()} added yet",
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
