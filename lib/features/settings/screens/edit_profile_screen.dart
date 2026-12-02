import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gapino_chat/core/utils/network_image_provider.dart';
import 'package:gapino_chat/core/utils/pick_image.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/providers/storage_repository.dart';
import '../../auth/models/user_model.dart';
import '../../auth/providers/auth_repository.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  final UserModel currentUser;
  const EditProfileScreen({super.key, required this.currentUser});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController nameController;
  late TextEditingController usernameController;
  File? imageFile;
  bool isLoading = false;
  String? usernameError;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.currentUser.name);
    usernameController = TextEditingController(
      text: widget.currentUser.username,
    );
  }

  void selectImage() async {
    final pickedImage = await pickImageFromGallery();
    if (pickedImage != null) setState(() => imageFile = pickedImage);
  }

  void saveProfile() async {
    setState(() {
      isLoading = true;
      usernameError = null;
    });
    final name = nameController.text.trim();
    final username = usernameController.text.trim();

    // 1. Check username availability.
    if (username != widget.currentUser.username) {
      final isUnique = await ref
          .read(authRepositoryProvider)
          .isUsernameUnique(username);
      if (!isUnique) {
        setState(() {
          isLoading = false;
          usernameError = 'این نام کاربری قبلاً گرفته شده است.';
        });
        return;
      }
    }

    try {
      String? profileUrl;
      // 2. Upload a new image if one was selected.
      if (imageFile != null) {
        profileUrl = await ref
            .read(storageRepositoryProvider)
            .storeFileToFirebase(
              'profilePics/${widget.currentUser.uid}',
              imageFile!,
            );
      }

      // 3. Update the database.
      await ref
          .read(authRepositoryProvider)
          .updateProfile(
            name: name,
            username: username,
            profilePicUrl: profileUrl,
          );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطا: $e')));
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final profileImage = networkImageProvider(widget.currentUser.profilePic);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(
          'ویرایش نمایه',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onSurface,
        ),
        actions: [
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: Icon(
                LucideIcons.check,
                color: Theme.of(context).colorScheme.primary,
              ),
              onPressed: saveProfile,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.1),
                  backgroundImage: imageFile != null
                      ? FileImage(imageFile!)
                      : profileImage,
                  child:
                      (imageFile == null &&
                          profileImage == null)
                      ? Text(
                          widget.currentUser.name.isEmpty
                              ? '?'
                              : widget.currentUser.name.substring(0, 1),
                          style: TextStyle(
                            fontSize: 32,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: selectImage,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        LucideIcons.camera,
                        color: Theme.of(context).colorScheme.onPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'نام و نام خانوادگی',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: usernameController,
            decoration: InputDecoration(
              labelText: 'نام کاربری',
              prefixText: '@',
              errorText: usernameError,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
