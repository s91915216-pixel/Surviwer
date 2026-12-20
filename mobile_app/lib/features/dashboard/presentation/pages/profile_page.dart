import 'package:surviwer/core/widgets/async_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/account_retention.dart';
import '../../../../core/storage/local_database/database_provider.dart';
import '../../../ships/domain/entities/ship.dart';

final profileImagePickerProvider = Provider<ImagePicker>(
  (ref) => ImagePicker(),
);

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _description = TextEditingController();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _uploadingPhoto = false;
  String _photoUrl = '';
  String _defaultVesselName = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _username,
      _email,
      _phone,
      _description,
      _currentPassword,
      _newPassword,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await ref
          .read(apiClientProvider)
          .get<Map<String, dynamic>>('/api/v1/auth/me');
      if (!mounted) return;
      _setUser(response.data?['user'] as Map<String, dynamic>? ?? const {});
    } catch (error) {
      if (mounted) _message('Could not load your profile: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _setUser(Map<String, dynamic> user) {
    if (user['id'] == null)
      throw StateError('The server returned an invalid profile.');
    _name.text = (user['name'] ?? '').toString();
    _username.text = (user['username'] ?? '').toString();
    _email.text = (user['email'] ?? '').toString();
    _phone.text = (user['phone'] ?? '').toString();
    _description.text = (user['profile_description'] ?? '').toString();
    _photoUrl = (user['photo_url'] ?? '').toString();
    final defaultVessel = user['default_vessel'];
    _defaultVesselName = defaultVessel is Map<String, dynamic>
        ? (defaultVessel['name'] ?? '').toString()
        : (user['default_vessel_name'] ?? '').toString();
  }

  Future<void> _cacheUser(Map<String, dynamic> user) async {
    await ref.read(apiClientProvider).saveCachedUser(user);
  }

  Future<void> _pickPhoto() async {
    if (_uploadingPhoto || _saving || _loading) return;
    setState(() => _uploadingPhoto = true);
    try {
      final file = await ref
          .read(profileImagePickerProvider)
          .pickImage(
            source: ImageSource.gallery,
            imageQuality: 88,
            maxWidth: 1600,
          );
      if (file == null || !mounted) return;
      final response = await ref
          .read(apiClientProvider)
          .post<Map<String, dynamic>>(
            '/api/v1/auth/profile/photo',
            data: FormData.fromMap({
              'photo': MultipartFile.fromBytes(
                await file.readAsBytes(),
                filename: file.name,
              ),
            }),
          );
      if (!mounted) return;
      final user = response.data?['user'] as Map<String, dynamic>? ?? const {};
      _setUser(user);
      await _cacheUser(user);
      if (mounted) _message('Profile photo updated.');
    } on PlatformException catch (error) {
      if (mounted) {
        _message(
          error.code == 'already_active'
              ? 'The photo picker is already open. Finish or cancel it before trying again.'
              : 'Could not open the photo library. Check photo access and try again.',
        );
      }
    } catch (error) {
      if (mounted)
        _message('Could not update profile photo. Please try again.');
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _changeShip() async {
    if (_saving || _uploadingPhoto) return;
    setState(() => _saving = true);
    try {
      final selected = await context.pushNamed<Ship>(
        RouteNames.selectShip,
        extra: {'selectionOnly': true},
      );
      if (selected == null || !mounted || selected.id.isEmpty) return;
      final response = await ref
          .read(apiClientProvider)
          .put<Map<String, dynamic>>(
            '/api/v1/auth/profile',
            data: {'default_vessel_id': selected.id},
          );
      if (!mounted) return;
      final user = response.data?['user'] as Map<String, dynamic>? ?? const {};
      setState(() {
        _setUser(user);
        if (_defaultVesselName.isEmpty) _defaultVesselName = selected.name;
      });
      await _cacheUser(user);
      if (mounted) _message('Default ship updated.');
    } catch (error) {
      if (mounted) _message('Could not update default ship: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    if (_saving || _uploadingPhoto || _loading) return;
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty) {
      _message('Name and email are required.');
      return;
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim())) {
      _message('Enter a valid email address.');
      return;
    }
    if (_newPassword.text.isNotEmpty && _newPassword.text.length < 8) {
      _message('New password must contain at least 8 characters.');
      return;
    }
    if (_newPassword.text.isNotEmpty && _currentPassword.text.isEmpty) {
      _message('Enter your current password before setting a new password.');
      return;
    }
    setState(() => _saving = true);
    try {
      final response = await ref
          .read(apiClientProvider)
          .put<Map<String, dynamic>>(
            '/api/v1/auth/profile',
            data: {
              'name': _name.text.trim(),
              'username': _username.text.trim().isEmpty
                  ? null
                  : _username.text.trim(),
              'email': _email.text.trim(),
              'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
              'profile_description': _description.text.trim().isEmpty
                  ? null
                  : _description.text.trim(),
              if (_newPassword.text.isNotEmpty) ...{
                'current_password': _currentPassword.text,
                'new_password': _newPassword.text,
              },
            },
          );
      if (!mounted) return;
      final user = response.data?['user'] as Map<String, dynamic>? ?? const {};
      _setUser(user);
      await _cacheUser(user);
      if (!mounted) return;
      _currentPassword.clear();
      _newPassword.clear();
      if (mounted) _message('Profile saved successfully.');
    } catch (error) {
      if (mounted) _message('Could not save profile: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        title: const Text('My Profile'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                GestureDetector(
                  onTap: _uploadingPhoto || _saving ? null : _pickPhoto,
                  key: const Key('profile-photo-picker'),
                  child: CircleAvatar(
                    radius: 34,
                    backgroundColor: const Color(0xFFE5F0FA),
                    backgroundImage: _photoUrl.isEmpty
                        ? null
                        : NetworkImage(
                            _photoUrl.startsWith('http')
                                ? _photoUrl
                                : '${AppConfig.apiBaseUrl}$_photoUrl',
                          ),
                    child: _uploadingPhoto
                        ? const CircularProgressIndicator()
                        : _photoUrl.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 38,
                            color: AppColors.primaryNavy,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 6),
                const Center(
                  child: Text(
                    'Tap photo to change',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _field('Full name', _name),
                _field('Username', _username),
                _field(
                  'Email',
                  _email,
                  keyboardType: TextInputType.emailAddress,
                ),
                _field(
                  'Mobile number',
                  _phone,
                  keyboardType: TextInputType.phone,
                ),
                _field('Profile description', _description, maxLines: 3),
                AsyncOutlinedButton.icon(
                  onPressed: _saving || _uploadingPhoto ? null : _changeShip,
                  icon: const Icon(Icons.directions_boat_outlined),
                  label: Text(
                    _defaultVesselName.isEmpty
                        ? 'Change ship'
                        : 'Change ship • $_defaultVesselName',
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Change password',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                _field('Current password', _currentPassword, obscure: true),
                _field(
                  'New password (8+ characters)',
                  _newPassword,
                  obscure: true,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: AsyncFilledButton(
                    onPressed: _saving || _uploadingPhoto ? null : _save,
                    child: _saving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Save Profile'),
                  ),
                ),
                const SizedBox(height: 18),
                AsyncOutlinedButton.icon(
                  onPressed: _saving || _uploadingPhoto ? null : _deleteAccount,
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text(
                    'Delete my account',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
                AsyncTextButton(
                  onPressed: () => context.push('/privacy'),
                  child: const Text('Privacy and evidence storage'),
                ),
              ],
            ),
    );
  }

  Future<void> _deleteAccount() async {
    if (_saving || _uploadingPhoto) return;
    final password = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete account?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'This removes your account and active sessions. This action cannot be undone.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm with password',
              ),
            ),
          ],
        ),
        actions: [
          AsyncTextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          AsyncFilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || password.text.isEmpty) {
      password.dispose();
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(apiClientProvider)
          .delete<dynamic>(
            '/api/v1/auth/profile',
            data: {'password': password.text},
          );
      // Account deletion revokes all tokens on the API before acknowledging.
      await clearAccountData(ref.read(appDatabaseProvider));
      await ref.read(apiClientProvider).clearAccessToken();
      await ref.read(apiClientProvider).clearCachedUser();
      if (mounted) context.goNamed(RouteNames.home);
    } catch (error) {
      if (mounted) _message('Could not delete account: $error');
    } finally {
      password.dispose();
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool obscure = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        enabled: !_saving && !_uploadingPhoto,
        obscureText: obscure,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
