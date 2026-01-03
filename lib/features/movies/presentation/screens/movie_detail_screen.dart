import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:talent_directory/features/people/presentation/screens/person_detail_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../people/domain/person_model.dart';
import '../../domain/movie_model.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;
  final Isar isar;

  const MovieDetailScreen({super.key, required this.movie, required this.isar});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  List<Person> _cast = [];
  final List<Person> _availablePeople = [];
  bool _pickerIsLoading = false;
  bool _pickerHasMore = true;
  String _pickerSearch = '';
  int _pickerOffset = 0;
  final int _pickerLimit = 20;

  @override
  void initState() {
    super.initState();
    _loadCast();
  }

  Future<List<Person>> _loadCast() async {
    await widget.movie.cast.load();
    final list = widget.movie.cast.toList();
    setState(() {
      _cast = list;
    });
    return list; // Return the list to satisfy the Future<List<Person>> type
  }

  void _triggerSuccessFeedback() {
    HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);
  }

  void _triggerWarningFeedback() {
    HapticFeedback.heavyImpact();
  }

  // --- ADD LINK LOGIC ---
  void _showAddLinkDialog() {
    final linkController = TextEditingController();
    _triggerSuccessFeedback();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "Streaming Link",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: linkController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: "www.",
            prefixIcon: const Icon(LucideIcons.link),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
          keyboardType: TextInputType.url,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              if (linkController.text.trim().isEmpty) return;
              _triggerSuccessFeedback();
              await widget.isar.writeTxn(() async {
                final updatedLinks = List<String>.from(widget.movie.links)
                  ..add(linkController.text.trim());
                widget.movie.links = updatedLinks;
                await widget.isar.movies.put(widget.movie);
              });
              setState(() {});
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Add", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- EDIT MOVIE LOGIC ---
  // void _editMovieDetails() {
  //   HapticFeedback.mediumImpact();
  //   final titleController = TextEditingController(text: widget.movie.title);
  //   String selectedCat = widget.movie.category ?? 'Star';
  //   final List<String> categories = ['Star', 'Model', 'JAV'];

  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     builder: (context) => StatefulBuilder(
  //       builder: (context, setModalState) => AlertDialog(
  //         title: const Text("Edit Movie"),
  //         content: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             TextField(
  //               controller: titleController,
  //               decoration: const InputDecoration(labelText: "Movie Title"),
  //             ),
  //             const SizedBox(height: 16),
  //             DropdownButtonFormField<String>(
  //               initialValue: selectedCat,
  //               items: ['Star', 'Model', 'JAV']
  //                   .map((c) => DropdownMenuItem(value: c, child: Text(c)))
  //                   .toList(),
  //               onChanged: (v) => setModalState(() => selectedCat = v!),
  //               decoration: const InputDecoration(labelText: "Category"),
  //             ),
  //           ],
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: const Text("Cancel"),
  //           ),
  //           ElevatedButton(
  //             onPressed: () async {
  //               HapticFeedback.mediumImpact();
  //               await widget.isar.writeTxn(() async {
  //                 widget.movie.title = titleController.text;
  //                 widget.movie.category = selectedCat;
  //                 await widget.isar.movies.put(widget.movie);
  //               });
  //               setState(() {});
  //               if (mounted) Navigator.pop(context);
  //             },
  //             child: const Text("Update"),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  void _editMovieDetails() {
    HapticFeedback.mediumImpact(); // Initial trigger when opening
    final titleController = TextEditingController(text: widget.movie.title);
    String selectedCat = widget.movie.category ?? 'Star';
    final List<String> categories = ['Star', 'Model', 'JAV'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 32,
            top: 12,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Edit Details",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 24),

              // Title Input
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: "Movie Title",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Premium Category Selector
              const Text(
                "Category",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: categories.map((cat) {
                  bool isSelected = selectedCat == cat;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          SystemSound.play(SystemSoundType.click);
                          setModalState(() => selectedCat = cat);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.deepPurple
                                : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              cat,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black54,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    HapticFeedback.heavyImpact(); // Confirm save
                    await widget.isar.writeTxn(() async {
                      widget.movie.title = titleController.text;
                      widget.movie.category = selectedCat;
                      await widget.isar.movies.put(widget.movie);
                    });
                    if (mounted) {
                      setState(() {});
                      Navigator.pop(context);
                    }
                  },
                  child: const Text(
                    "Save Changes",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UNLINK CAST LOGIC ---
  Future<void> _unlinkPerson(Person person) async {
    _triggerWarningFeedback();
    await widget.isar.writeTxn(() async {
      widget.movie.cast.remove(person);
      await widget.movie.cast.save();
    });
    _loadCast();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(),
          _buildInfoSection(),
          _buildLinkList(),
          _buildCastHeader(),
          _buildCastList(),
          const SliverToBoxAdapter(child: SizedBox(height: 50)),
        ],
      ),
    );
  }

  // Widget _buildCategoryChip() {
  //   final category = widget.movie.category ?? "Star";

  //   return Container(
  //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(20),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.deepPurple.withOpacity(0.05),
  //           blurRadius: 20,
  //           offset: const Offset(0, 10),
  //         ),
  //       ],
  //       border: Border.all(
  //         color: Colors.deepPurple.withOpacity(0.1),
  //         width: 1.5,
  //       ),
  //     ),
  //     child: Row(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         const Icon(LucideIcons.shapes, size: 18, color: Colors.deepPurple),
  //         const SizedBox(width: 10),
  //         Text(
  //           category,
  //           style: const TextStyle(
  //             fontWeight: FontWeight.w800,
  //             color: Colors.black87,
  //             letterSpacing: 0.5,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 200.0,
      pinned: true,
      stretch: true,
      backgroundColor: Colors.deepPurple,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        title: Text(
          widget.movie.title,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.deepPurple.shade400, Colors.black87],
                ),
              ),
            ),
            const Center(
              child: Icon(LucideIcons.film, size: 80, color: Colors.white24),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(LucideIcons.edit3, color: Colors.white),
          onPressed: _editMovieDetails,
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(LucideIcons.tag, "Category", null),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.deepPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.movie.category ?? "General",
                style: const TextStyle(
                  color: Colors.deepPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader(
              LucideIcons.link,
              "Streaming Links",
              IconButton(
                onPressed: _showAddLinkDialog,
                icon: const Icon(
                  LucideIcons.plusCircle,
                  color: Colors.deepPurple,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final link = widget.movie.links[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Dismissible(
            key: Key("link-$link-$index"),
            direction: DismissDirection.endToStart,
            background: _buildDeleteBackground(),
            confirmDismiss: (_) => _confirmAction(
              "Remove Link",
              "Delete this streaming link?",
              Colors.red,
            ),
            onDismissed: (_) {
              _triggerWarningFeedback();
              _deleteLink(link);
            },
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEDF2FF),
                  child: Icon(
                    LucideIcons.externalLink,
                    size: 16,
                    color: Colors.blue,
                  ),
                ),
                title: Text(link, style: const TextStyle(fontSize: 14)),
                onTap: () => _launchURL(link),
              ),
            ),
          ),
        );
      }, childCount: widget.movie.links.length),
    );
  }

  Widget _buildCastHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 12),
        child: _sectionHeader(
          LucideIcons.users,
          "Cast & Crew",
          TextButton.icon(
            onPressed: _showPersonPicker,
            icon: const Icon(LucideIcons.userPlus, size: 18),
            label: const Text("Add"),
          ),
        ),
      ),
    );
  }

  Widget _buildCastList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final person = _cast[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Dismissible(
            key: Key("cast-${person.id}"),
            direction: DismissDirection.endToStart,
            background: _buildUnlinkBackground(),
            confirmDismiss: (_) => _confirmAction(
              "Unlink member",
              "Remove ${person.name} from cast?",
              Colors.orange,
            ),
            onDismissed: (_) => _unlinkPerson(person),
            child: buildPersonCard(person, isCastList: true),
          ),
        );
      }, childCount: _cast.length),
    );
  }

  Widget _buildDeleteBackground() => Container(
    decoration: BoxDecoration(
      color: Colors.redAccent,
      borderRadius: BorderRadius.circular(16),
    ),
    // color: Colors.red,
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    child: const Icon(LucideIcons.trash2, color: Colors.white),
  );

  Widget _buildUnlinkBackground() => Container(
    decoration: BoxDecoration(
      color: Colors.orange,
      borderRadius: BorderRadius.circular(16),
    ),
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    child: const Icon(LucideIcons.unlink2, color: Colors.white),
  );

  Widget _sectionHeader(IconData icon, String title, Widget? trailing) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.deepPurple),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const Spacer(),
        if (trailing != null) trailing,
      ],
    );
  }

  Future<void> _deleteLink(String link) async {
    await widget.isar.writeTxn(() async {
      widget.movie.links = List<String>.from(widget.movie.links)..remove(link);
      await widget.isar.movies.put(widget.movie);
    });
    setState(() {});
  }

  Future<void> _launchURL(String url) async {
    _triggerSuccessFeedback();
    final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<bool> _confirmAction(String title, String message, Color color) async {
    HapticFeedback.heavyImpact();
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Confirm"),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _fetchPickerPage([StateSetter? setModalState]) async {
    if (_pickerIsLoading || !_pickerHasMore) return;

    // Set loading state
    if (setModalState != null) {
      setModalState(() => _pickerIsLoading = true);
    }

    try {
      await widget.movie.cast.load();
      final existingIds = widget.movie.cast.map((p) => p.id).toSet();

      // The Paginated Search Query
      final results = await widget.isar.persons
          .filter()
          .nameContains(_pickerSearch, caseSensitive: false) // Search filter
          .offset(_pickerOffset) // Pagination offset
          .limit(_pickerLimit) // Page size
          .findAll();

      // Filter out people already in the movie cast
      final filtered = results
          .where((p) => !existingIds.contains(p.id))
          .toList();

      if (mounted) {
        void updateState() {
          _availablePeople.addAll(filtered);
          _pickerOffset += _pickerLimit;
          _pickerIsLoading = false;
          // If results are less than limit, we reached the end
          if (results.length < _pickerLimit) _pickerHasMore = false;
        }

        if (setModalState != null) {
          setModalState(updateState);
        } else {
          setState(updateState);
        }
      }
    } catch (e) {
      debugPrint("Picker Error: $e");
      if (setModalState != null) setModalState(() => _pickerIsLoading = false);
    }
  }

  void _resetPicker() {
    _availablePeople.clear();
    _pickerOffset = 0;
    _pickerHasMore = true;
    _pickerIsLoading = false;
  }

  void _showPersonPicker() {
    _resetPicker();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          // Initial fetch if list is empty
          if (_availablePeople.isEmpty && _pickerHasMore && !_pickerIsLoading) {
            Future.microtask(() => _fetchPickerPage(setModalState));
          }

          return Container(
            height: MediaQuery.of(context).size.height * 0.85,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Pull Handle
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Select Cast",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(LucideIcons.x, color: Colors.grey),
                      ),
                    ],
                  ),
                ),

                // SEARCH FIELD: Resets pagination on every change
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    onChanged: (v) {
                      _pickerSearch = v;
                      _resetPicker(); // Reset offset and clear list
                      _fetchPickerPage(setModalState); // Fetch fresh results
                    },
                    decoration: InputDecoration(
                      hintText: "Search actors, directors...",
                      prefixIcon: const Icon(LucideIcons.search, size: 20),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // LIST VIEW: Implements Lazy Loading
                Expanded(
                  child: _availablePeople.isEmpty && _pickerIsLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          itemCount:
                              _availablePeople.length +
                              (_pickerHasMore ? 1 : 0),
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            // Trigger for Lazy Loading
                            if (index == _availablePeople.length) {
                              if (!_pickerIsLoading) {
                                Future.microtask(
                                  () => _fetchPickerPage(setModalState),
                                );
                              }
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            }

                            return buildPersonCard(_availablePeople[index]);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _linkPerson(Person person) async {
    await widget.movie.cast.load(); //Forces Isar to fetch the linked people
    try {
      await widget.isar.writeTxn(() async {
        widget.movie.cast.add(person);
        await widget.movie.cast.save();
      });

      if (mounted) {
        setState(() {
          _loadCast();
        });
      }
    } catch (e) {
      debugPrint("Isar Error: $e");
    }
  }

  Widget buildPersonCard(Person p, {bool isCastList = false}) {
    return InkWell(
      onTap: () {
        if (!isCastList) {
          _linkPerson(p);
          Navigator.pop(context);
        } else {
          _triggerSuccessFeedback();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PersonDetailScreen(person: p, isar: widget.isar),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Hero(
              tag: 'avatar-${p.id}',
              child: Container(
                height: 54,
                width: 54,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.indigo.shade300, Colors.indigo.shade600],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  p.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // // Elegant Initials Avatar
            // Container(
            //   height: 50,
            //   width: 50,
            //   decoration: BoxDecoration(
            //     gradient: LinearGradient(
            //       colors: [Colors.blue.shade400, Colors.blue.shade700],
            //     ),
            //     borderRadius: BorderRadius.circular(12),
            //   ),
            //   alignment: Alignment.center,
            //   child: Text(
            //     p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
            //     style: const TextStyle(
            //       color: Colors.white,
            //       fontWeight: FontWeight.bold,
            //       fontSize: 18,
            //     ),
            //   ),
            // ),
            // const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF1A1C1E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      badge(p.category, Colors.orange),
                      const SizedBox(width: 8),
                      badge("${p.age} Years", Colors.blueGrey),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
