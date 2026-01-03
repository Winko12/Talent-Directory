import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:talent_directory/features/people/domain/attribute_model.dart';

import '../../domain/person_model.dart';

class AddPersonScreen extends StatefulWidget {
  final String category;
  final Isar isar;
  final Person? person;

  const AddPersonScreen({
    super.key,
    required this.category,
    required this.isar,
    this.person,
  });

  @override
  State<AddPersonScreen> createState() => _AddPersonScreenState();
}

class _AddPersonScreenState extends State<AddPersonScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  DateTime? _selectedDate;
  late List<TextEditingController> _altNameControllers;
  late List<TextEditingController> _linkControllers;

  List<String> _ethnicities = [];
  List<String> _nationalities = [];
  List<String> _bodyTypes = [];

  String? _selectedNationality;
  String? _selectedEthnicity;
  String? _selectedBodyType;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.person?.name ?? '');

    // Initialize Alternative Names
    final existingAlts = widget.person?.altNames ?? [];
    _altNameControllers = existingAlts.isEmpty
        ? [TextEditingController()]
        : existingAlts
              .map((name) => TextEditingController(text: name))
              .toList();

    // Initialize Links
    final existingLinks = widget.person?.links ?? [];
    _linkControllers = existingLinks.isEmpty
        ? [TextEditingController()]
        : existingLinks.map((e) => TextEditingController(text: e)).toList();

    _selectedDate = widget.person?.dob;

    if (widget.person != null) {
      _selectedNationality = widget.person!.nationality;
      _selectedEthnicity = widget.person!.ethnicity;
      _selectedBodyType = widget.person!.bodyType;
    }

    _loadAttributes();
  }

  Future<void> _loadAttributes() async {
    final e = await widget.isar.attributes
        .filter()
        .typeEqualTo('ethnicity')
        .findAll();
    final n = await widget.isar.attributes
        .filter()
        .typeEqualTo('nationality')
        .findAll();
    final b = await widget.isar.attributes
        .filter()
        .typeEqualTo('body_type')
        .findAll();

    setState(() {
      _ethnicities = e.map((at) => at.name).toList();
      _nationalities = n.map((at) => at.name).toList();
      _bodyTypes = b.map((at) => at.name).toList();

      if (widget.person == null) {
        if (_ethnicities.isNotEmpty) _selectedEthnicity = _ethnicities.first;
        if (_nationalities.isNotEmpty)
          _selectedNationality = _nationalities.first;
        if (_bodyTypes.isNotEmpty) _selectedBodyType = _bodyTypes.first;
      }
    });
  }

  void _presentDatePicker() async {
    HapticFeedback.lightImpact();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      HapticFeedback.selectionClick();
      setState(() => _selectedDate = pickedDate);
    }
  }

  void _savePerson() {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null) {
        HapticFeedback.vibrate();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please select Date of Birth"),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final person = widget.person ?? Person();
      person.name = _nameController.text.trim();
      person.altNames = _altNameControllers
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      person.links = _linkControllers
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      person.dob = _selectedDate!;
      person.nationality = _selectedNationality ?? '';
      person.ethnicity = _selectedEthnicity ?? '';
      person.bodyType = _selectedBodyType ?? '';
      person.category = widget.category.toLowerCase();
      HapticFeedback.mediumImpact();
      SystemSound.play(SystemSoundType.click);
      Navigator.pop(context, person);
    } else {
      // Form validation failed
      HapticFeedback.heavyImpact();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (var c in _altNameControllers) {
      c.dispose();
    }
    for (var c in _linkControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          widget.person == null ? 'Add ${widget.category}' : 'Edit Profile',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
          children: [
            _buildSectionHeader("Identity"),
            _buildCard([
              _buildTextField(
                controller: _nameController,
                label: "Full Name",
                icon: LucideIcons.user,
                validator: (v) => v!.isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              _buildDatePickerTile(),
            ]),
            const SizedBox(height: 24),
            _buildSectionHeader("Attributes"),
            _buildCard([
              _buildDropdown(
                value: _selectedEthnicity,
                label: "Ethnicity",
                icon: LucideIcons.personStanding,
                items: _ethnicities,
                onChanged: (val) => setState(() => _selectedEthnicity = val),
              ),
              const Divider(height: 32),
              _buildDropdown(
                value: _selectedNationality,
                label: "Nationality",
                icon: LucideIcons.flag,
                items: _nationalities,
                onChanged: (val) => setState(() => _selectedNationality = val),
              ),
              const Divider(height: 32),
              _buildDropdown(
                value: _selectedBodyType,
                label: "Body Type",
                icon: LucideIcons.accessibility,
                items: _bodyTypes,
                onChanged: (val) => setState(() => _selectedBodyType = val),
              ),
            ]),
            const SizedBox(height: 24),
            _buildDynamicSection(
              title: "Alternative Names",
              icon: LucideIcons.languages,
              controllers: _altNameControllers,
              onAdd: () => setState(
                () => _altNameControllers.add(TextEditingController()),
              ),
            ),
            const SizedBox(height: 12),
            _buildDynamicSection(
              title: "Links",
              icon: LucideIcons.link,
              controllers: _linkControllers,
              onAdd: () =>
                  setState(() => _linkControllers.add(TextEditingController())),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        width: double.infinity,
        height: 60,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
          ),
          onPressed: _savePerson,
          child: const Text(
            "SAVE PROFILE",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurple.shade300,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  Widget _buildDatePickerTile() {
    return InkWell(
      onTap: _presentDatePicker,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.calendar, size: 20, color: Colors.grey.shade600),
            const SizedBox(width: 12),
            Text(
              _selectedDate == null
                  ? 'Select Date of Birth'
                  : DateFormat('MMMM dd, yyyy').format(_selectedDate!),
              style: TextStyle(
                fontSize: 16,
                color: _selectedDate == null
                    ? Colors.grey.shade600
                    : Colors.black87,
              ),
            ),
            const Spacer(),
            const Icon(LucideIcons.chevronDown, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    String? value,
    required String label,
    required IconData icon,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: items.contains(value) ? value : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: InputBorder.none,
      ),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (val) {
        HapticFeedback.selectionClick(); // Feel the "snap" of the selection
        onChanged(val);
      },
    );
  }

  Widget _buildDynamicSection({
    required String title,
    required IconData icon,
    required List<TextEditingController> controllers,
    required VoidCallback onAdd,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(title),
        ...controllers.asMap().entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: entry.value,
                    label: "$title ${entry.key + 1}",
                    icon: icon,
                  ),
                ),
                if (controllers.length > 1)
                  IconButton(
                    icon: const Icon(
                      LucideIcons.trash2,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    onPressed: () {
                      HapticFeedback.mediumImpact(); // Confirm deletion
                      setState(() => controllers.removeAt(entry.key));
                    },
                  ),
              ],
            ),
          );
        }),
        TextButton.icon(
          onPressed: () {
            HapticFeedback.lightImpact(); // Quick feedback for adding
            onAdd();
          },
          icon: const Icon(LucideIcons.plus, size: 18),
          label: Text("Add $title"),
          style: TextButton.styleFrom(foregroundColor: Colors.deepPurple),
        ),
      ],
    );
  }
}
