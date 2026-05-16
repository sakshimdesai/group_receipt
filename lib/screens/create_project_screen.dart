import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/session_service.dart';
import '../services/supabase_service.dart';
import 'project_dashboard_screen.dart';

class CreateProjectScreen extends StatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  State<CreateProjectScreen> createState() =>
      _CreateProjectScreenState();
}

class _CreateProjectScreenState
    extends State<CreateProjectScreen> {

  final TextEditingController projectNameController =
      TextEditingController();

  final TextEditingController descriptionController =
      TextEditingController();
  final TextEditingController memberNameController =
      TextEditingController();

  DateTime? _selectedDeadline;
  final List<String> _members = [];
  bool _isCreating = false;

  @override
  void dispose() {
    projectNameController.dispose();
    descriptionController.dispose();
    memberNameController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: DateTime(now.year + 10),
    );
    if (pickedDate == null) return;
    if (!mounted) return;
    setState(() {
      _selectedDeadline = pickedDate;
    });
  }

  void _addMember() {
    final name = memberNameController.text.trim();
    if (name.isEmpty) return;
    if (_members.contains(name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member already added.')),
      );
      return;
    }
    setState(() {
      _members.add(name);
      memberNameController.clear();
    });
  }

  Future<void> createProject() async {

    String projectName =
        projectNameController.text.trim();

    String description =
        descriptionController.text.trim();

    if (projectName.isEmpty || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all project fields.')),
      );
      return;
    }

    if (_members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one team member name.'),
        ),
      );
      return;
    }

    if (_isCreating) return;

    final membersToSave = List<String>.from(_members);
    if (!membersToSave.any((member) => member.toLowerCase() == 'admin')) {
      membersToSave.insert(0, 'Admin');
    }

    setState(() {
      _isCreating = true;
    });

    try {
      final joinCode = await SupabaseService.createUniqueJoinCode();
      await SupabaseService.saveProject(
        id: joinCode,
        name: projectName,
        description: description,
        deadline: _selectedDeadline,
        members: membersToSave,
        createdBy: 'Admin',
      );

      await SessionService.saveProjectSession(
        projectId: joinCode,
        projectName: projectName,
        members: membersToSave,
        memberName: 'Admin',
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ProjectDashboardScreen(
            projectId: joinCode,
            projectName: projectName,
            members: membersToSave,
          ),
        ),
      );
    } on PostgrestException catch (error, stackTrace) {
      debugPrint('Supabase PostgrestException while creating project:');
      debugPrint('message: ${error.message}');
      debugPrint('code: ${error.code}');
      debugPrint('details: ${error.details}');
      debugPrint('hint: ${error.hint}');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to create project: ${error.message}',
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Unexpected error while creating project: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to create project: $error',
          ),
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isCreating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text('Create Project'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            const Text(
              'Project Details',

              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Create a new collaborative project and invite team members.',

              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 32),

            TextField(

              controller: projectNameController,

              decoration: InputDecoration(

                labelText: 'Project Name',

                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextField(

              controller: descriptionController,

              maxLines: 4,

              decoration: InputDecoration(

                labelText:
                    'Project Description',

                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 20),
            GestureDetector(
              onTap: _pickDeadline,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white24),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _selectedDeadline == null
                      ? 'Select Deadline'
                      : 'Deadline: ${_selectedDeadline!.toLocal().toString().split(' ').first}',
                  style: TextStyle(color: Colors.grey.shade200),
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Team Members',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add each teammate by name. They will appear on Join Project.',
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: memberNameController,
                    decoration: InputDecoration(
                      labelText: 'Member name',
                      hintText: 'e.g. Alex',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addMember(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _addMember,
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_members.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'No members added yet.',
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _members
                    .map(
                      (member) => Chip(
                        label: Text(member),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        onDeleted: () {
                          setState(() {
                            _members.remove(member);
                          });
                        },
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 32),

            SizedBox(

              width: double.infinity,

              child: ElevatedButton(

                onPressed: createProject,
                // Keep existing visual language while preventing double-submit.
                // Button text reflects in-flight backend operation.

                child: Padding(

                  padding:
                      EdgeInsets.symmetric(
                    vertical: 16,
                  ),

                  child: Text(
                    _isCreating ? 'Creating...' : 'Create Project',

                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}