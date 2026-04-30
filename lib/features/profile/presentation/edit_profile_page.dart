import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_mcp_test/core/providers.dart';
import 'package:flutter_mcp_test/core/utils/validators.dart';
import 'package:flutter_mcp_test/domain/models/user_profile.dart';

final isLoadingProvider = StateProvider<bool>((ref) => false);
final errorMessageProvider = StateProvider<String?>((ref) => null);

final currentProfileProvider = FutureProvider.family<UserProfile, String?>((ref, userId) {
  if (userId == null) throw StateError('No user logged in');
  return ref.read(profileServiceProvider).getProfile(userId);
});

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _imagePicker = ImagePicker();
  String? _selectedImagePath;
  String? _currentAvatarUrl;
  bool _initialized = false;

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  void _initFromProfile(UserProfile profile) {
    if (_initialized) return;
    _initialized = true;
    _nicknameController.text = profile.nickname;
    _currentAvatarUrl = profile.avatarUrl;
  }

  Future<void> _pickAvatar() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (picked != null) {
      setState(() => _selectedImagePath = picked.path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    ref.read(isLoadingProvider.notifier).state = true;
    ref.read(errorMessageProvider.notifier).state = null;

    try {
      final newNickname = _nicknameController.text.trim();
      final userId = ref.read(currentUserIdProvider);
      if (userId == null) return;
      if (newNickname != ref.read(currentProfileProvider(userId)).value?.nickname) {
        await ref.read(profileServiceProvider).updateNickname(newNickname);
      }

      if (_selectedImagePath != null) {
        final fileName =
            'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final url = await ref
            .read(profileServiceProvider)
            .uploadAvatar(_selectedImagePath!, fileName);
        await ref.read(profileServiceProvider).updateAvatarUrl(url);
      }

      ref.invalidate(currentProfileProvider(userId));

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      ref.read(errorMessageProvider.notifier).state = '保存失败，请稍后重试';
    } finally {
      ref.read(isLoadingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(currentUserIdProvider);
    final profileAsync = ref.watch(currentProfileProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('编辑资料'),
        actions: [
          TextButton(
            onPressed: ref.watch(isLoadingProvider) ? null : _save,
            child: const Text('保存'),
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          _initFromProfile(profile);
          return _buildForm();
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    final isLoading = ref.watch(isLoadingProvider);
    final errorMessage = ref.watch(errorMessageProvider);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Avatar section
          Center(
            child: GestureDetector(
              onTap: _pickAvatar,
              child: CircleAvatar(
                radius: 48,
                backgroundImage: _backgroundImage,
                child: (_selectedImagePath == null &&
                        _currentAvatarUrl == null)
                    ? Text(
                        _nicknameController.text.isNotEmpty
                            ? _nicknameController.text[0].toUpperCase()
                            : '?',
                        style: const TextStyle(fontSize: 36),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _pickAvatar,
              child: const Text('更换头像'),
            ),
          ),
          const SizedBox(height: 24),

          // Nickname field
          TextFormField(
            controller: _nicknameController,
            validator: Validators.nickname,
            decoration: const InputDecoration(
              labelText: '昵称',
              prefixIcon: Icon(Icons.person_outline),
              helperText: '2-20个字符',
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              errorMessage,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (isLoading) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }

  ImageProvider<Object>? get _backgroundImage {
    if (_selectedImagePath != null) {
      return FileImage(File(_selectedImagePath!));
    }
    if (_currentAvatarUrl != null) {
      return NetworkImage(_currentAvatarUrl!);
    }
    return null;
  }
}
