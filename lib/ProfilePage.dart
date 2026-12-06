import 'dart:io';

import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'cloudinary_config.dart';
import 'crud.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const purple = Color(0xFF49266F);
  static const cream = Color(0xFFFFF9F6);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  Map<String, dynamic> _profile = {};
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isUploading = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
        _loadError = 'You need to sign in to view your profile.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final profile = await CrudService('users').read(user.uid) ?? {};
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _nameController.text =
            _stringValue(profile['fullName']) ?? user.displayName ?? '';
        _emailController.text = user.email ?? '';
        _phoneController.text = _stringValue(profile['phoneNumber']) ?? '';
        _isLoading = false;
      });
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError =
            error.message ?? 'Could not load your profile. Please try again.';
        _isLoading = false;
      });
    }
  }

  String? _stringValue(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return null;
  }

  String? get _photoUrl {
    return _stringValue(_profile['photoUrl']) ??
        FirebaseAuth.instance.currentUser?.photoURL;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('You need to sign in to update your profile.');
      return;
    }

    setState(() => _isSaving = true);
    final fullName = _nameController.text.trim();
    final phoneNumber = _phoneController.text.trim();

    try {
      await CrudService('users').upsert(user.uid, {
        'uid': user.uid,
        'fullName': fullName,
        'email': user.email ?? '',
        'phoneNumber': phoneNumber,
      });
      if (!mounted) return;

      setState(() {
        _profile = {
          ..._profile,
          'uid': user.uid,
          'fullName': fullName,
          'email': user.email ?? '',
          'phoneNumber': phoneNumber,
        };
        _isSaving = false;
      });

      try {
        await user.updateDisplayName(fullName);
      } on FirebaseAuthException catch (error) {
        if (!mounted) return;
        _showMessage(
          'Profile saved, but the sign-in profile could not be updated: '
          '${error.message ?? error.code}',
        );
        return;
      }

      if (mounted) _showMessage('Profile updated.');
    } on FirebaseException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage(
        'Could not save your profile: '
        '${error.message ?? 'Check your connection and Firestore rules.'}',
      );
    }
  }

  Future<void> _changeProfilePicture() async {
    if (!CloudinaryConfig.isConfigured) {
      _showMessage(
        'Cloudinary is not configured. Set CLOUDINARY_CLOUD_NAME and '
        'CLOUDINARY_UPLOAD_PRESET when launching the app.',
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('You need to sign in to add a profile picture.');
      return;
    }

    setState(() => _isUploading = true);
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (image == null) return;

      final response =
          await CloudinaryPublic(
            CloudinaryConfig.cloudName,
            CloudinaryConfig.uploadPreset,
          ).uploadFile(
            CloudinaryFile.fromFile(
              image.path,
              identifier:
                  '${user.uid}_${DateTime.now().millisecondsSinceEpoch}_${image.name}',
              resourceType: CloudinaryResourceType.Image,
              folder: 'profile_pictures',
            ),
          );

      await CrudService('users')
          .upsert(user.uid, {'uid': user.uid, 'photoUrl': response.secureUrl});

      if (!mounted) return;
      setState(() {
        _profile = {..._profile, 'photoUrl': response.secureUrl};
      });
      _showMessage('Profile picture updated.');
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          'Could not open the photo picker: ${error.message ?? error.code}',
        );
      }
    } on CloudinaryException catch (error) {
      if (mounted) {
        _showMessage(
          'Cloudinary upload failed: ${error.message ?? error.statusCode}',
        );
      }
    } on DioException catch (error) {
      if (mounted) {
        _showMessage(
          'Could not connect to Cloudinary: '
          '${error.message ?? 'Check your internet connection.'}',
        );
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        _showMessage(
          'The image uploaded, but the profile could not be saved: '
          '${error.message ?? 'Check your Firestore rules and connection.'}',
        );
      }
    } on FileSystemException catch (error) {
      if (mounted) {
        _showMessage('Could not read the selected image: ${error.message}');
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Widget _buildAvatarPlaceholder() {
    return Container(
      color: const Color(0xFFF1E8F3),
      alignment: Alignment.center,
      child: const Icon(Icons.person, size: 62, color: purple),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: purple),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        surfaceTintColor: cream,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: purple))
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: purple),
                    const SizedBox(height: 12),
                    Text(_loadError!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _loadProfile,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 124,
                              height: 124,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 16,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: _photoUrl == null
                                  ? _buildAvatarPlaceholder()
                                  : Image.network(
                                      _photoUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          _buildAvatarPlaceholder(),
                                    ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Material(
                                color: purple,
                                shape: const CircleBorder(),
                                child: IconButton(
                                  onPressed: _isUploading
                                      ? null
                                      : _changeProfilePicture,
                                  color: Colors.white,
                                  icon: _isUploading
                                      ? const SizedBox(
                                          width: 19,
                                          height: 19,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.camera_alt_outlined),
                                  tooltip: 'Change profile picture',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _stringValue(_profile['fullName']) ??
                              user?.displayName ??
                              'HabiHaven Customer',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: purple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.email ?? '',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: _isUploading
                              ? null
                              : _changeProfilePicture,
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: const Text('Add or change profile picture'),
                          style: TextButton.styleFrom(foregroundColor: purple),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Personal Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: purple,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _nameController,
                    label: 'Full name',
                    icon: Icons.person_outline,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _emailController,
                    label: 'Email address',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    readOnly: true,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _phoneController,
                    label: 'Phone number',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  if (_stringValue(_profile['accountType']) != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.badge_outlined, color: purple),
                          const SizedBox(width: 12),
                          const Expanded(child: Text('Account type')),
                          Text(
                            _stringValue(_profile['accountType'])!,
                            style: const TextStyle(
                              color: purple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    style: FilledButton.styleFrom(
                      backgroundColor: purple,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Save Changes',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
