import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/feed_provider.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _captionCtrl = TextEditingController();
  File? _image;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final res =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (res != null) setState(() => _image = File(res.path));
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    // simple wiring: refresh feed after a simulated upload
    // In a real app you'd call an upload usecase / repository here
    Future.microtask(() async {
      await Future.delayed(const Duration(seconds: 1));
      // refresh feed provider
      await ref.read(feedProvider.notifier).refresh();
    });

    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Post')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 180,
                  color: Colors.grey.shade200,
                  child: _image == null
                      ? const Center(child: Text('Tap to add image'))
                      : Image.file(_image!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _captionCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Write a caption...'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Caption required' : null,
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _submit, child: const Text('Post'))
            ],
          ),
        ),
      ),
    );
  }
}
