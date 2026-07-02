import 'package:flutter/material.dart';

import '../controllers/course_controller.dart';
import '../models/course_model.dart';
import '../utils/validators.dart';

/// Add/Edit form for a [Course].
///
/// When [existingCourse] is null, the screen behaves as "Create" (POST).
/// When it's provided, the form is pre-filled with the existing course's
/// data and behaves as "Update" (PUT).
class CourseFormScreen extends StatefulWidget {
  final CourseController controller;
  final Course? existingCourse;

  const CourseFormScreen({
    super.key,
    required this.controller,
    this.existingCourse,
  });

  bool get isEditing => existingCourse != null;

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill existing data when editing.
    _titleController =
        TextEditingController(text: widget.existingCourse?.title ?? '');
    _descriptionController = TextEditingController(
        text: widget.existingCourse?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);

    final bool success;
    if (widget.isEditing) {
      final updated = widget.existingCourse!.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
      );
      success = await widget.controller.updateCourse(updated);
    } else {
      success = await widget.controller.addCourse(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isEditing
              ? 'Course updated successfully'
              : 'Course added successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              widget.controller.errorMessage ?? 'Something went wrong'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Course' : 'Add Course'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Course Title',
                    prefixIcon: Icon(Icons.menu_book_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => Validators.validateEmpty(v, 'Title'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.description_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      Validators.validateEmpty(v, 'Description'),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(widget.isEditing ? 'Save Changes' : 'Add Course'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
