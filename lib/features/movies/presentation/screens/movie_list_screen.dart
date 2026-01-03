import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:talent_directory/features/movies/domain/movie_model.dart';

import 'movie_detail_screen.dart';

class MovieListScreen extends StatefulWidget {
  final Isar isar;
  const MovieListScreen({super.key, required this.isar});

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final List<String> _categories = ['All', 'Star', 'Model', 'JAV'];
  final ScrollController _scrollController = ScrollController();
  List<Movie> _movies = [];
  int _currentPage = 0;
  static const int _pageSize = 20;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetchPage(0); // Initial load
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        _fetchPage(_currentPage + 1);
      }
    }
  }

  Future<void> _fetchPage(int page) async {
    setState(() => _isLoadingMore = true);

    final query = widget.isar.movies.filter().titleContains(
      _searchQuery,
      caseSensitive: false,
    );

    if (_selectedCategory != 'All') {
      query.categoryEqualTo(_selectedCategory);
    }

    final newMovies = await query
        .offset(page * _pageSize)
        .limit(_pageSize)
        .findAll();

    setState(() {
      if (page == 0)
        _movies = newMovies;
      else
        _movies.addAll(newMovies);

      _currentPage = page;
      _isLoadingMore = false;
      _hasMore = newMovies.length == _pageSize;
    });
  }

  // Stream<List<Movie>> _watchMovies() {
  //   // Start with the base query + search filter
  //   var query = widget.isar.movies.filter().titleContains(
  //     _searchQuery,
  //     caseSensitive: false,
  //   );

  //   // Apply category filter only if "All" is NOT selected
  //   if (_selectedCategory != 'All') {
  //     query = query.categoryEqualTo(_selectedCategory);
  //   }

  //   return query.watch(fireImmediately: true);
  // }

  void _triggerInteraction() {
    HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);
  }

  // Future<void> _deleteMovie(Movie movie) async {
  //   HapticFeedback.heavyImpact();
  //   final bool confirm =
  //       await showDialog<bool>(
  //         context: context,
  //         builder: (ctx) => AlertDialog(
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(24),
  //           ),
  //           title: const Text("Delete Movie?"),
  //           content: Text("Are you sure you want to delete '${movie.title}'?"),
  //           actions: [
  //             TextButton(
  //               onPressed: () => Navigator.pop(ctx, false),
  //               child: const Text("Cancel"),
  //             ),
  //             ElevatedButton(
  //               style: ElevatedButton.styleFrom(
  //                 backgroundColor: Colors.red,
  //                 foregroundColor: Colors.white,
  //               ),
  //               onPressed: () => Navigator.pop(ctx, true),
  //               child: const Text("Delete"),
  //             ),
  //           ],
  //         ),
  //       ) ??
  //       false;

  //   if (confirm) {
  //     _triggerInteraction();
  //     await widget.isar.writeTxn(() => widget.isar.movies.delete(movie.id));
  //   }
  // }

  // void _showCreateMovieDialog() {
  //   _triggerInteraction();
  //   final titleController = TextEditingController();
  //   String tempSelectedCat = 'Star';

  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     builder: (context) => StatefulBuilder(
  //       builder: (context, setModalState) => AlertDialog(
  //         title: const Text("Add New Movie"),
  //         content: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             TextField(
  //               controller: titleController,
  //               autofocus: true,
  //               decoration: const InputDecoration(labelText: "Movie Title"),
  //             ),
  //             const SizedBox(height: 16),
  //             DropdownButtonFormField<String>(
  //               initialValue: tempSelectedCat,
  //               decoration: const InputDecoration(labelText: "Category"),
  //               items: ['Star', 'Model', 'JAV'].map((cat) {
  //                 return DropdownMenuItem(value: cat, child: Text(cat));
  //               }).toList(),
  //               onChanged: (v) => setModalState(() => tempSelectedCat = v!),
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
  //               if (titleController.text.trim().isEmpty) return;

  //               final movie = Movie()
  //                 ..title = titleController.text.trim()
  //                 ..category = tempSelectedCat;

  //               await widget.isar.writeTxn(() => widget.isar.movies.put(movie));
  //               if (mounted) Navigator.pop(context);
  //             },
  //             child: const Text("Save"),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  void _showCreateMovieDialog() {
    _triggerInteraction();
    final titleController = TextEditingController();
    String tempSelectedCat = 'Star';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "New Movie Entry",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: "Movie Title",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: ['Star', 'Model', 'JAV'].map((cat) {
                  final isSel = tempSelectedCat == cat;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setModalState(() => tempSelectedCat = cat);
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSel ? Colors.deepPurple : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: isSel ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty) return;
                    _triggerInteraction();
                    final movie = Movie()
                      ..title = titleController.text.trim()
                      ..category = tempSelectedCat;
                    await widget.isar.writeTxn(
                      () => widget.isar.movies.put(movie),
                    );
                    if (mounted) Navigator.pop(context);
                  },
                  child: const Text(
                    "Create Movie",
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: TextField(
      //     decoration: const InputDecoration(
      //       hintText: 'Search movies...',
      //       border: InputBorder.none,
      //       icon: Icon(LucideIcons.search, size: 20),
      //     ),
      //     onChanged: (v) => setState(() => _searchQuery = v),
      //   ),
      // ),
      // body: Column(
      //   children: [
      //     // Category Chips
      //     SingleChildScrollView(
      //       scrollDirection: Axis.horizontal,
      //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      //       child: Row(
      //         children: _categories.map((cat) {
      //           final isSelected = _selectedCategory == cat;
      //           return Padding(
      //             padding: const EdgeInsets.only(right: 8),
      //             child: FilterChip(
      //               label: Text(cat),
      //               selected: isSelected,
      //               onSelected: (val) =>
      //                   setState(() => _selectedCategory = cat),
      //             ),
      //           );
      //         }).toList(),
      //       ),
      //     ),

      //     // Movie List
      //     Expanded(
      //       child: StreamBuilder<List<Movie>>(
      //         stream: _watchMovies(),
      //         builder: (context, snapshot) {
      //           if (snapshot.hasError) {
      //             return Center(child: Text("Error: ${snapshot.error}"));
      //           }
      //           if (!snapshot.hasData) {
      //             return const Center(child: CircularProgressIndicator());
      //           }

      //           final movies = snapshot.data!;
      //           if (movies.isEmpty) {
      //             return const Center(child: Text("No movies found"));
      //           }

      //           return ListView.builder(
      //             itemCount: movies.length,
      //             itemBuilder: (context, index) {
      //               final movie = movies[index];
      //               return ListTile(
      //                 leading: const CircleAvatar(
      //                   child: Icon(LucideIcons.film, size: 20),
      //                 ),
      //                 title: Text(
      //                   movie.title,
      //                   style: const TextStyle(fontWeight: FontWeight.bold),
      //                 ),
      //                 subtitle: Text(
      //                   "${movie.category} • ${movie.links.length} links",
      //                 ),
      //                 trailing: IconButton(
      //                   icon: const Icon(
      //                     LucideIcons.trash2,
      //                     color: Colors.redAccent,
      //                     size: 20,
      //                   ),
      //                   onPressed: () => _deleteMovie(movie),
      //                 ),
      //                 onTap: () => Navigator.push(
      //                   context,
      //                   MaterialPageRoute(
      //                     builder: (_) => MovieDetailScreen(
      //                       movie: movie,
      //                       isar: widget.isar,
      //                     ),
      //                   ),
      //                 ),
      //               );
      //             },
      //           );
      //         },
      //       ),
      //     ),
      //   ],
      // ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: _showCreateMovieDialog,
      //   child: const Icon(LucideIcons.plus),
      // ),backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: Column(
          children: [_buildHeader(), _buildCategoryBar(), _buildMovieList()],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateMovieDialog,
        backgroundColor: Colors.deepPurple,
        label: const Text(
          "Add Movie",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        icon: const Icon(LucideIcons.plus, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Directory",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: const InputDecoration(
                hintText: 'Search movies...',
                border: InputBorder.none,
                icon: Icon(
                  LucideIcons.search,
                  size: 20,
                  color: Colors.deepPurple,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBar() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (val) {
                _triggerInteraction();
                setState(() {
                  _selectedCategory = cat;
                  _currentPage = 0;
                  _movies.clear(); // Clear old results
                });
                _fetchPage(0);
              },
              selectedColor: Colors.deepPurple,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide.none,
            ),
          );
        },
      ),
    );
  }

  // Widget _buildMovieList() {
  //   return Expanded(
  //     child: StreamBuilder<List<Movie>>(
  //       stream: _watchMovies(),
  //       builder: (context, snapshot) {
  //         if (!snapshot.hasData) {
  //           return const Center(child: CircularProgressIndicator());
  //         }
  //         final movies = snapshot.data!;
  //         if (movies.isEmpty) {
  //           return const Center(child: Text("Empty collection"));
  //         }

  //         return ListView.builder(
  //           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
  //           itemCount: movies.length,
  //           itemBuilder: (context, index) {
  //             final movie = movies[index];
  //             return Container(
  //               margin: const EdgeInsets.only(bottom: 12),
  //               decoration: BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.circular(20),
  //                 boxShadow: [
  //                   BoxShadow(
  //                     color: Colors.black.withOpacity(0.02),
  //                     blurRadius: 10,
  //                   ),
  //                 ],
  //               ),
  //               child: ListTile(
  //                 contentPadding: const EdgeInsets.all(12),
  //                 leading: Container(
  //                   padding: const EdgeInsets.all(10),
  //                   decoration: BoxDecoration(
  //                     color: Colors.deepPurple.withOpacity(0.1),
  //                     borderRadius: BorderRadius.circular(12),
  //                   ),
  //                   child: const Icon(
  //                     LucideIcons.film,
  //                     color: Colors.deepPurple,
  //                   ),
  //                 ),
  //                 title: Text(
  //                   movie.title,
  //                   style: const TextStyle(
  //                     fontWeight: FontWeight.bold,
  //                     fontSize: 16,
  //                   ),
  //                 ),
  //                 subtitle: Text(
  //                   "${movie.category} • ${movie.links.length} Links",
  //                   style: TextStyle(color: Colors.grey.shade600),
  //                 ),
  //                 trailing: IconButton(
  //                   icon: const Icon(
  //                     LucideIcons.trash2,
  //                     color: Colors.redAccent,
  //                     size: 20,
  //                   ),
  //                   onPressed: () => _deleteMovie(movie),
  //                 ),
  //                 onTap: () {
  //                   _triggerInteraction();
  //                   Navigator.push(
  //                     context,
  //                     MaterialPageRoute(
  //                       builder: (_) =>
  //                           MovieDetailScreen(movie: movie, isar: widget.isar),
  //                     ),
  //                   );
  //                 },
  //               ),
  //             );
  //           },
  //         );
  //       },
  //     ),
  //   );
  // }
  Widget _buildMovieList() {
    if (_movies.isEmpty && !_isLoadingMore)
      return const Center(child: Text("Empty collection"));

    return Expanded(
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        itemCount: _movies.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _movies.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final movie = _movies[index];
          return Dismissible(
            key: Key(movie.id.toString()),
            direction: DismissDirection.endToStart,
            // 1. Add confirmDismiss logic
            confirmDismiss: (direction) async {
              HapticFeedback.vibrate(); // Warning haptic
              return await _showDeleteConfirmation(movie);
            },
            // 2. This only runs if confirmDismiss returns true
            onDismissed: (direction) {
              _deleteMovieLogic(movie);
            },
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "Delete",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(LucideIcons.trash2, color: Colors.white),
                ],
              ),
            ),
            child: _buildMovieCard(movie), // Your existing UI container
          );
          // return Dismissible(
          //   key: Key(movie.id.toString()),
          //   direction: DismissDirection.endToStart,
          //   background: Container(
          //     alignment: Alignment.centerRight,
          //     padding: const EdgeInsets.only(right: 20),
          //     margin: const EdgeInsets.only(bottom: 12),
          //     decoration: BoxDecoration(
          //       color: Colors.redAccent,
          //       borderRadius: BorderRadius.circular(20),
          //     ),
          //     child: const Icon(LucideIcons.trash2, color: Colors.white),
          //   ),
          //   onDismissed: (direction) => _deleteMovie(movie),
          //   child: Container(
          //     margin: const EdgeInsets.only(bottom: 12),
          //     decoration: BoxDecoration(
          //       color: Colors.white,
          //       borderRadius: BorderRadius.circular(20),
          //       boxShadow: [
          //         BoxShadow(
          //           color: Colors.black.withOpacity(0.02),
          //           blurRadius: 10,
          //         ),
          //       ],
          //     ),
          //     child: ListTile(
          //       contentPadding: const EdgeInsets.all(12),
          //       leading: Container(
          //         padding: const EdgeInsets.all(10),
          //         decoration: BoxDecoration(
          //           color: Colors.deepPurple.withOpacity(0.1),
          //           borderRadius: BorderRadius.circular(12),
          //         ),
          //         child: const Icon(LucideIcons.film, color: Colors.deepPurple),
          //       ),
          //       title: Text(
          //         movie.title,
          //         style: const TextStyle(
          //           fontWeight: FontWeight.bold,
          //           fontSize: 16,
          //         ),
          //       ),
          //       subtitle: Text(
          //         "${movie.category} • ${movie.links.length} Links",
          //       ),
          //       onTap: () => Navigator.push(
          //         context,
          //         MaterialPageRoute(
          //           builder: (_) =>
          //               MovieDetailScreen(movie: movie, isar: widget.isar),
          //         ),
          //       ),
          //     ),
          //   ),
          // );
        },
      ),
    );
  }

  Widget _buildMovieCard(Movie movie) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.deepPurple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(LucideIcons.film, color: Colors.deepPurple),
        ),
        title: Text(
          movie.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          "${movie.category}",
          style: TextStyle(color: Colors.grey.shade600),
        ),
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  MovieDetailScreen(movie: movie, isar: widget.isar),
            ),
          );
        },
      ),
    );
  }

  Future<bool?> _showDeleteConfirmation(Movie movie) async {
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Confirm Delete"),
        content: Text("Are you sure you want to delete '${movie.title}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false), // Swipes back
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true), // Deletes
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  // Separate the Isar logic from the UI confirm
  void _deleteMovieLogic(Movie movie) async {
    await widget.isar.writeTxn(() => widget.isar.movies.delete(movie.id));
    setState(() {
      _movies.removeWhere((m) => m.id == movie.id);
    });
    HapticFeedback.heavyImpact();
  }
}
