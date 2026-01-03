import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:talent_directory/features/movies/presentation/screens/movie_detail_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../movies/domain/movie_model.dart';
import '../../domain/person_model.dart';
import 'add_person_screen.dart';

class PersonDetailScreen extends StatefulWidget {
  final Person person;
  final Isar isar;

  const PersonDetailScreen({
    super.key,
    required this.person,
    required this.isar,
  });

  @override
  State<PersonDetailScreen> createState() => _PersonDetailScreenState();
}

class _PersonDetailScreenState extends State<PersonDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<Movie> _movies = [];
  int _offset = 0;
  final int _limit = 15;
  bool _isLoading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();

    // Start the fade after a slight delay to allow the Hero to finish
    _fetchMovies(isInitial: true);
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
      if (!_isLoading && _hasMore) {
        _fetchMovies();
      }
    }
  }

  // Navigation to Edit
  Future<void> _editPerson() async {
    HapticFeedback.mediumImpact(); // Stronger feedback for main actions
    SystemSound.play(SystemSoundType.click);
    final updatedPerson = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPersonScreen(
          category: widget.person.category.toUpperCase(),
          isar: widget.isar,
          person: widget.person,
        ),
      ),
    );

    if (updatedPerson != null && updatedPerson is Person) {
      await widget.isar.writeTxn(() async {
        await widget.isar.persons.put(updatedPerson);
      });
      setState(() {}); // Refresh UI with new person data
    }
  }

  Future<void> _fetchMovies({bool isInitial = false}) async {
    if (isInitial) {
      setState(() {
        _offset = 0;
        _movies.clear();
        _hasMore = true;
      });
    }
    if (_isLoading) return; // Prevent double-fetch
    setState(() => _isLoading = true);

    try {
      if (!widget.person.movies.isLoaded) {
        await widget.person.movies.load();
      }

      final results = widget.person.movies.skip(_offset).take(_limit).toList();

      if (mounted) {
        setState(() {
          _movies.addAll(results);
          _offset += _limit;
          _isLoading = false;
          if (results.length < _limit) _hasMore = false;
        });
      }
    } catch (e) {
      // <--- This is where your error was
      debugPrint("Error loading movies: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.person.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,

        actions: [
          IconButton(
            icon: const Icon(LucideIcons.edit3, size: 20),
            onPressed: _editPerson,
            tooltip: "Edit Profile",
          ),
        ],
      ),
      body: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          _buildHeroHeader(),
          const SizedBox(height: 30),
          _buildInfoSection(),
          const SizedBox(height: 30),
          _buildMovieHeader(),
          const Divider(),
          _buildMovieList(),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Column(
      children: [
        Hero(
          tag: 'avatar-${widget.person.id}',
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.deepPurple.shade100, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(15),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 60,
              backgroundColor: Colors.deepPurple.shade50,
              child: Material(
                color: Colors.transparent,
                child: Text(
                  widget.person.name[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 48,
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          widget.person.category.toUpperCase(),
          style: TextStyle(
            letterSpacing: 2,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple.shade300,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Center(
          // child: Hero(
          //   tag:
          //       'avatar-${widget.person.id}', // MUST match the tag in PersonCard
          //   child: CircleAvatar(
          //     radius: 50,
          //     backgroundColor: Colors.deepPurple.shade50,
          //     child: Material(
          //       color: Colors.transparent,
          //       child: Text(
          //         widget.person.name[0].toUpperCase(),

          //         style: const TextStyle(
          //           fontSize: 40,
          //           color: Colors.deepPurple,
          //           fontWeight: FontWeight.bold,
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
          // ),
          const Text(
            "Biographical Info",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          // Card(
          //   elevation: 0,
          //   shape: RoundedRectangleBorder(
          //     borderRadius: BorderRadius.circular(15),
          //     side: BorderSide(color: Colors.grey.shade200),
          //   ),
          // child: Column(
          // children: [
          ...widget.person.altNames.map(
            (name) =>
                _infoTile(LucideIcons.languages, "Alternative Name", name),
          ),
          _infoTile(LucideIcons.calendar, "Age", "${widget.person.age} years"),
          _infoTile(LucideIcons.user, "Ethnicity", widget.person.ethnicity),
          _infoTile(LucideIcons.flag, "Nationality", widget.person.nationality),
          _infoTile(
            LucideIcons.accessibility,
            "Body Type",
            widget.person.bodyType,
          ),
          ...(widget.person.links).map(
            (link) => _infoTile(LucideIcons.link, "Link", link, isLink: true),
          ),
        ],
      ),
    );
    //   ],
    // )
  }

  Widget _infoTile(
    IconData icon,
    String title,
    String value, {
    bool isLink = false,
  }) {
    final bool canCopy = title == "Alt Name" || isLink;
    String displayValue = value;
    if (isLink) {
      try {
        String urlString = value.trim();
        if (!urlString.startsWith('http')) urlString = 'https://$urlString';
        final uri = Uri.parse(urlString);
        // Extracts just the domain (e.g., javgg.net)
        displayValue = uri.host.replaceFirst('www.', '');
      } catch (_) {
        displayValue = value; // Fallback to original if parsing fails
      }
    }
    return ListTile(
      leading: Icon(
        icon,
        size: 18,
        color: isLink ? Colors.blue : Colors.deepPurple.shade300,
      ),
      title: Text(
        title,
        style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min, // Keep the row tight
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.5,
            ),
            child: Text(
              displayValue,

              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis, // Adds '...' if too long
              maxLines: 1, // Keeps everything on one line
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Colors.black,
                // decoration: isLink ? TextDecoration.underline : null,
              ),
            ),
          ),
          if (canCopy) ...[
            const SizedBox(width: 8),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: Icon(
                LucideIcons.copy,
                size: 16,
                color: Colors.grey.shade400,
              ),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                _triggerInteraction();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Copied to clipboard"),
                    duration: Duration(milliseconds: 800),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ],
          // if (isLink || value.isNotEmpty) ...[
          //   const SizedBox(width: 4),
          //   IconButton(
          //     visualDensity: VisualDensity.compact,
          //     icon: Icon(
          //       LucideIcons.copy,
          //       size: 16,
          //       color: Colors.grey.shade400,
          //     ),
          //     onPressed: () {
          //       Clipboard.setData(ClipboardData(text: value));
          //       HapticFeedback.lightImpact();
          //       ScaffoldMessenger.of(context).showSnackBar(
          //         const SnackBar(
          //           content: Text("Link copied to clipboard"),
          //           duration: Duration(milliseconds: 800),
          //           behavior: SnackBarBehavior.floating,
          //         ),
          //       );
          //     },
          //   ),
          // ],
        ],
      ),
      onTap: () async {
        _triggerInteraction();
        // Check if the title is "Link" to trigger browser redirect
        if (isLink) {
          String urlString = value.trim();
          if (!urlString.startsWith('http://') &&
              !urlString.startsWith('https://')) {
            urlString = 'https://$urlString';
          }
          final Uri url = Uri.parse(urlString);
          try {
            if (await canLaunchUrl(url)) {
              await launchUrl(url, mode: LaunchMode.externalApplication);
            } else {
              throw 'Could not launch $urlString';
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Error: Check if the link is valid"),
                  duration: Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          }
        } else {
          // Standard copy to clipboard logic for other fields
          Clipboard.setData(ClipboardData(text: value));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("$title copied to clipboard"),
              duration: Duration(milliseconds: 800),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );
  }

  Widget _buildMovieHeader() {
    return Padding(
      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Filmography",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          TextButton.icon(
            onPressed: _showAddMovieDialog,
            // onPressed: _showCreateMovieDialog,
            icon: const Icon(LucideIcons.plus, size: 16),
            label: const Text("Add Movie"),
            style: TextButton.styleFrom(foregroundColor: Colors.deepPurple),
          ),
        ],
      ),
    );
  }

  void _triggerInteraction() {
    HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);
  }

  Widget _buildMovieList() {
    if (_movies.isEmpty && !_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: Text("No movies linked.")),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _movies.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _movies.length) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        final movie = _movies[index];
        return ListTile(
          leading: const Icon(LucideIcons.film, color: Colors.blueGrey),
          title: Text(movie.title),
          subtitle: Text("Cast members: ${movie.cast.length}"),
          onTap: () {
            HapticFeedback.mediumImpact();
            SystemSound.play(SystemSoundType.click);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    MovieDetailScreen(movie: movie, isar: widget.isar),
              ),
            ).then((_) => _fetchMovies(isInitial: true));
          },
        );
      },
    );
  }

  // void _showAddMovieDialog() {
  //   HapticFeedback.selectionClick();
  //   SystemSound.play(SystemSoundType.click);
  //   final TextEditingController movieController = TextEditingController();
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (context) => AlertDialog(
  //       title: const Text("Link Movie"),
  //       content: TextField(
  //         controller: movieController,
  //         decoration: const InputDecoration(
  //           hintText: "Enter movie title",
  //           prefixIcon: Icon(LucideIcons.film),
  //         ),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text("Cancel"),
  //         ),
  //         ElevatedButton(
  //           onPressed: () async {
  //             if (movieController.text.isEmpty) return;
  //             await _saveMovieLink(movieController.text);
  //             if (!context.mounted) return;
  //             Navigator.pop(context);
  //           },
  //           child: const Text("Save"),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  void _showSuccessSnackBar(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(LucideIcons.checkCircle2, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Successfully linked '$title'",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.deepPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveMovieLink(String title, {required String category}) async {
    try {
      await widget.isar.writeTxn(() async {
        var movie = await widget.isar.movies
            .filter()
            .titleEqualTo(title, caseSensitive: false)
            .findFirst();

        if (movie == null) {
          movie = Movie()
            ..title = title
            ..category = category;
          await widget.isar.movies.put(movie);
        }

        widget.person.movies.add(movie);
        await widget.person.movies.save();

        movie.cast.add(widget.person);
        await movie.cast.save();
      });

      HapticFeedback.heavyImpact();
      _fetchMovies(isInitial: true);

      // Show Success Feedback
      if (mounted) {
        _showSuccessSnackBar(title);
      }
    } catch (e) {
      debugPrint("Error linking movie: $e");
    }
  }

  //
  void _showAddMovieDialog() {
    HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click);

    final TextEditingController movieController = TextEditingController();
    String selectedCat = 'Star'; // Default selection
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
                "Link New Movie",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 24),

              // Title Input
              TextField(
                controller: movieController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: "Movie Title",
                  prefixIcon: const Icon(LucideIcons.film, size: 20),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Category Selector
              const Text(
                "Select Category",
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
                height: 58,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    if (movieController.text.trim().isEmpty) return;

                    HapticFeedback.heavyImpact();

                    // Assuming _saveMovieLink can take category,
                    // or you update the movie object here:
                    await _saveMovieLink(
                      movieController.text.trim(),
                      category: selectedCat,
                    );

                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text(
                    "Link Movie",
                    style: TextStyle(
                      color: Colors.white,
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
  }
}
