import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:talent_directory/core/services/backup_service.dart';
import 'package:talent_directory/features/movies/presentation/screens/movie_list_screen.dart';

import '../../domain/person_model.dart';
import 'add_person_screen.dart';
import 'category_list_page.dart';
import 'manage_attribute_screen.dart';

class MainShell extends StatefulWidget {
  final Isar isar;
  const MainShell({super.key, required this.isar});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  String _appVersion = "Loading...";
  int _selectedIndex = 0;
  final PageController _pageController = PageController();
  final List<String> _categories = ['Star', 'Model', 'JAV'];

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
  }

  Future<void> _loadAppInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _appVersion = "Version ${info.version} (${info.buildNumber})";
        });
      }
    } catch (e) {
      debugPrint("Failed to get app info: $e");
      if (mounted) {
        setState(() {
          _appVersion = "Version 1.0.2"; // Fallback if it fails
        });
      }
    }
  }

  void _onDestinationSelected(int index) {
    HapticFeedback.selectionClick();
    SystemSound.play(SystemSoundType.click);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutQuart,
    );
  }

  Future<void> _addNewPerson() async {
    HapticFeedback.lightImpact();
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPersonScreen(
          category: _categories[_selectedIndex],
          isar: widget.isar,
        ),
      ),
    );

    if (result != null && result is Person) {
      try {
        await widget.isar.writeTxn(() async {
          await widget.isar.persons.put(result);
        });
        HapticFeedback.heavyImpact();
        SystemSound.play(SystemSoundType.click);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved Successfully'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        HapticFeedback.vibrate();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Name must be unique')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Talent Directory',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: Column(
          children: [
            // PREMIUM GRADIENT HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 60,
                bottom: 20,
                left: 20,
                right: 20,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF2E1A47), // Matches your Splash begin
                    Color(0xFF4B2C82), // Middle Purple
                    Color(0xFF6A4FB1), // Soft Violet
                  ],
                  stops: [0.1, 0.6, 1.0],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Glass-effect Avatar
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white.withAlpha(
                        25,
                      ), // Semi-transparent
                      child: const Icon(
                        LucideIcons.layoutDashboard,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Talent Directory",
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      color: Colors.white,
                      letterSpacing: 1.1,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(30),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "PRO VERSION",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Management v2.0",
                        style: TextStyle(fontSize: 13, color: Colors.white60),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // DRAWER ITEMS
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      "DATABASE CONFIG",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  _drawerItem(LucideIcons.flag, "Nationalities", "nationality"),
                  _drawerItem(LucideIcons.user, "Ethnicities", "ethnicity"),
                  _drawerItem(
                    LucideIcons.accessibility,
                    "Body Types",
                    "body_type",
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Text(
                      "CONTENT",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      LucideIcons.clapperboard,
                      color: Colors.deepPurple,
                    ),
                    title: const Text("Movies"),
                    onTap: () {
                      Navigator.pop(context); // Close drawer
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              MovieListScreen(isar: widget.isar),
                        ),
                      );
                    },
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Text(
                      "TOOLS",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      LucideIcons.fileSpreadsheet,
                      color: Colors.green,
                    ),
                    title: const Text("Export CSV (Excel)"),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      BackupService(widget.isar).exportToCSV();
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      LucideIcons.fileInput,
                      color: Colors.blue,
                    ),
                    title: const Text("Import CSV (Excel)"),
                    onTap: () async {
                      HapticFeedback.mediumImpact();
                      bool success = await BackupService(
                        widget.isar,
                      ).importFromCSV();
                      if (success && mounted) {
                        HapticFeedback.heavyImpact();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Import successful!"),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),

            // FOOTER
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    _appVersion,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "PREMIUM DIRECTORY SYSTEM",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 9,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _selectedIndex = index),
        children: _categories
            .map((cat) => CategoryListPage(isar: widget.isar, category: cat))
            .toList(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          HapticFeedback.lightImpact(); // Click feel
          _addNewPerson();
        },
        label: Text('Add ${_categories[_selectedIndex]}'),
        icon: const Icon(LucideIcons.plus),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: const [
          NavigationDestination(icon: Icon(LucideIcons.star), label: 'Stars'),
          NavigationDestination(icon: Icon(LucideIcons.users), label: 'Models'),
          NavigationDestination(
            icon: Icon(LucideIcons.clapperboard),
            label: 'JAV',
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, String type) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        HapticFeedback.mediumImpact();
        Navigator.pop(context); // Close drawer
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ManageAttributeScreen(
              isar: widget.isar,
              type: type,
              title: title,
            ),
          ),
        );
      },
    );
  }
}
