import 'package:flutter/material.dart';

import '../data/default_services.dart';
import '../models/community_post.dart';
import '../providers/app_scope.dart';
import '../repositories/community_repository.dart';
import '../utils/validators.dart';
import '../widgets/responsive_container.dart';
import '../widgets/servora_text_field.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key, this.repository});

  final CommunityRepository? repository;

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  late final CommunityRepository _repository;
  String _selectedCategory = DefaultServices.categories.first.title;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? InMemoryCommunityRepository();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    final user = scope?.notifier?.authService.currentUser;
    final body = _descriptionController.text.trim();
    final summary = body.length > 90 ? '${body.substring(0, 90)}...' : body;

    final post = CommunityPost(
      id: 'post_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      authorName: user?.fullName ?? 'Anonymous Citizen',
      authorId: user?.id ?? 'anonymous',
      category: _selectedCategory,
      summary: summary,
      body: body,
      postedAt: DateTime.now().toUtc(),
    );

    await _repository.createPost(post);

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop(post);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Post')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 640,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Share a Public-Service Update',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Post tips, reminders, or questions for the community.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      ServoraTextField(
                        controller: _titleController,
                        label: 'Title',
                        prefixIcon: Icons.title_rounded,
                        textInputAction: TextInputAction.next,
                        validator: (String? value) =>
                            Validators.requiredField(value, 'Title'),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: DefaultServices.categories.map((c) {
                          return DropdownMenuItem<String>(
                            value: c.title,
                            child: Text(c.title),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() {
                              _selectedCategory = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        validator: (String? value) =>
                            Validators.requiredField(value, 'Description'),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _isSaving ? null : _submit,
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Publish Post'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
