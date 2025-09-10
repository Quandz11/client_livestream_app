import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/post_provider.dart';
import '../models/post.dart';
import '../models/create_post_request.dart';
import '../models/update_post_request.dart';

class CreatePostScreen extends StatefulWidget {
  final Post? editPost; // For editing existing posts
  
  const CreatePostScreen({
    super.key,
    this.editPost,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _captionController = TextEditingController();
  final _locationController = TextEditingController();
  final _tagController = TextEditingController();
  
  final List<File> _selectedImages = [];
  List<String> _existingMediaUrls = [];
  List<String> _tags = [];
  bool _isPublic = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    // Pre-fill form if editing
    if (widget.editPost != null) {
      _captionController.text = widget.editPost!.caption ?? '';
      _locationController.text = widget.editPost!.location ?? '';
      _existingMediaUrls = List.from(widget.editPost!.mediaUrls);
      _tags = List.from(widget.editPost!.tags);
      _isPublic = widget.editPost!.isPublic;
    }
  }

  @override
  void dispose() {
    _captionController.dispose();
    _locationController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.editPost != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Post' : 'Create Post'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _submitPost,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(isEditing ? 'Update' : 'Post'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Caption input
              TextFormField(
                controller: _captionController,
                decoration: const InputDecoration(
                  labelText: 'Caption',
                  hintText: 'What\'s on your mind?',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
                maxLength: 5000,
                validator: (value) {
                  if ((value?.isEmpty ?? true) && 
                      _selectedImages.isEmpty && 
                      _existingMediaUrls.isEmpty) {
                    return 'Please add a caption or select images';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Location input
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  hintText: 'Add location (optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),

              const SizedBox(height: 16),

              // Tags input
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _tagController,
                    decoration: InputDecoration(
                      labelText: 'Tags',
                      hintText: 'Add tags (optional)',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.tag),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: _addTag,
                      ),
                    ),
                    onFieldSubmitted: (_) => _addTag(),
                  ),
                  
                  if (_tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: _tags.map((tag) => Chip(
                        label: Text('#$tag'),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        onDeleted: () => _removeTag(tag),
                      )).toList(),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 16),

              // Media section
              Text(
                'Media',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              
              // Existing media (for editing)
              if (_existingMediaUrls.isNotEmpty) ...[
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _existingMediaUrls.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 120,
                        margin: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                _existingMediaUrls[index],
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  width: 120,
                                  height: 120,
                                  color: theme.colorScheme.surfaceVariant,
                                  child: const Icon(Icons.broken_image),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => _removeExistingMedia(index),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
              
              // Selected images
              if (_selectedImages.isNotEmpty) ...[
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedImages.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 120,
                        margin: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _selectedImages[index],
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => _removeImage(index),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
              
              // Add media buttons
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _pickImages(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => _pickImages(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Privacy setting
              SwitchListTile(
                title: const Text('Public post'),
                subtitle: Text(
                  _isPublic 
                      ? 'Everyone can see this post'
                      : 'Only you can see this post',
                ),
                value: _isPublic,
                onChanged: (value) {
                  setState(() {
                    _isPublic = value;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag) && _tags.length < 20) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _removeExistingMedia(int index) {
    setState(() {
      _existingMediaUrls.removeAt(index);
    });
  }

  Future<void> _pickImages(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    
    if (source == ImageSource.gallery) {
      final List<XFile> images = await picker.pickMultiImage();
      if (images.isNotEmpty) {
        final totalImages = _selectedImages.length + 
                           _existingMediaUrls.length + 
                           images.length;
        
        if (totalImages > 10) {
          _showError('Maximum 10 images allowed');
          return;
        }
        
        setState(() {
          _selectedImages.addAll(images.map((image) => File(image.path)));
        });
      }
    } else {
      final XFile? image = await picker.pickImage(source: source);
      if (image != null) {
        final totalImages = _selectedImages.length + 
                           _existingMediaUrls.length + 1;
        
        if (totalImages > 10) {
          _showError('Maximum 10 images allowed');
          return;
        }
        
        setState(() {
          _selectedImages.add(File(image.path));
        });
      }
    }
  }

  Future<void> _submitPost() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final postProvider = context.read<PostProvider>();
      
      // TODO: Upload images to server and get URLs
      // For now, using placeholder URLs
      final mediaUrls = <String>[
        ..._existingMediaUrls,
        // In real implementation, upload _selectedImages and get URLs
        for (int i = 0; i < _selectedImages.length; i++)
          'https://placeholder.com/150x150', // Replace with actual upload
      ];

      if (widget.editPost != null) {
        // Update existing post
        final request = UpdatePostRequest(
          caption: _captionController.text.trim().isEmpty 
              ? null 
              : _captionController.text.trim(),
          mediaUrls: mediaUrls,
          location: _locationController.text.trim().isEmpty 
              ? null 
              : _locationController.text.trim(),
          tags: _tags,
          isPublic: _isPublic,
        );

        final success = await postProvider.updatePost(widget.editPost!.id, request);
        
        if (success && mounted) {
          Navigator.of(context).pop();
          _showSuccess('Post updated successfully!');
        }
      } else {
        // Create new post
        final request = CreatePostRequest(
          caption: _captionController.text.trim().isEmpty 
              ? null 
              : _captionController.text.trim(),
          mediaUrls: mediaUrls,
          location: _locationController.text.trim().isEmpty 
              ? null 
              : _locationController.text.trim(),
          tags: _tags,
          isPublic: _isPublic,
        );

        final success = await postProvider.createPost(request);
        
        if (success && mounted) {
          Navigator.of(context).pop();
          _showSuccess('Post created successfully!');
        }
      }

      if (postProvider.error != null) {
        _showError(postProvider.error!);
      }

    } catch (e) {
      _showError('Failed to ${widget.editPost != null ? 'update' : 'create'} post: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}
