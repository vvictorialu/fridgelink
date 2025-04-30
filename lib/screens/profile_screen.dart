import 'package:flutter/material.dart';
//import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';
import '../services/user_service.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _userSvc = UserService();
  final _picker  = ImagePicker();

  //UI controllers & state
  final _nameCtrl      = TextEditingController();
  final _apartmentCtrl = TextEditingController();
  bool   _notifyGrocery = true;
  bool   _notifyExpiry  = true;
  bool   _notifyMessage = true;
  String _defaultSort   = 'Category';
  String _privacy       = 'Roommates';

  bool   _loading       = false;
  bool   _initialized   = false;
  late String _email; // read‐only
  //late UserProfile _profile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Settings'),
      ),
      body: StreamBuilder<UserProfile>(
        stream: _userSvc.watchMyProfile(),
        builder: (ctx, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = snap.data!;

          //initialize controllers once
          if (!_initialized) {
            _initialized    = true;
            _nameCtrl.text  = profile.displayName;
            _apartmentCtrl.text = profile.apartmentId ?? '';
            _notifyGrocery = profile.notifyGrocery;
            _notifyExpiry  = profile.notifyExpiry;
            _notifyMessage = profile.notifyMessage;
            _defaultSort   = profile.defaultSort;
            _privacy       = profile.privacy;
            _email         = profile.email;
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                //avatar & upload pic
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: profile.photoURL != null
                          ? NetworkImage(profile.photoURL!)
                          : null,
                        child: profile.photoURL == null
                          ? const Icon(Icons.person, size: 50)
                          : null,
                      ),
                      Positioned(
                        bottom: 0, right: 0,
                        child: InkWell(
                          onTap: () => _pickAndUploadImage(profile),
                          child: const CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.blue,
                            child: Icon(Icons.edit, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                //display name
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: 12),

                //read-only email
                TextField(
                  controller: TextEditingController(text: _email),
                  decoration: const InputDecoration(labelText: 'Username',
                  filled: true, fillColor: Color(0xFFF0F0F0)),
                  //readOnly: true,
                  enabled: false,
                ),
                const SizedBox(height: 24),

                //notification toggles
                SwitchListTile(
                  title: const Text('Grocery Notifications'),
                  value: _notifyGrocery,
                  onChanged: (v) => setState(() => _notifyGrocery = v),
                ),
                SwitchListTile(
                  title: const Text('Expiry Alerts'),
                  value: _notifyExpiry,
                  onChanged: (v) => setState(() => _notifyExpiry = v),
                ),
                SwitchListTile(
                  title: const Text('Message Alerts'),
                  value: _notifyMessage,
                  onChanged: (v) => setState(() => _notifyMessage = v),
                ),
                const SizedBox(height: 16),

                //privacy dropdown
                DropdownButtonFormField<String>(
                  value: _privacy,
                  decoration: const InputDecoration(labelText: 'Privacy'),
                  items: const [
                    DropdownMenuItem(value: 'Roommates', child: Text('Roommates')),
                    DropdownMenuItem(value: 'Private',   child: Text('Private')),
                  ],
                  onChanged: (v) => setState(() => _privacy = v!),
                ),
                const SizedBox(height: 12),

                //default sort dropdown
                DropdownButtonFormField<String>(
                  value: _defaultSort,
                  decoration: const InputDecoration(labelText: 'Default Sort'),
                  items: const [
                    DropdownMenuItem(value: 'Expiry',   child: Text('Expiry')),
                    DropdownMenuItem(value: 'Category', child: Text('Category')),
                    DropdownMenuItem(value: 'Priority', child: Text('Priority')),
                  ],
                  onChanged: (v) => setState(() => _defaultSort = v!),
                ),
                const SizedBox(height: 12),

                //apartment ID field
                TextField(
                  controller: _apartmentCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Apartment ID',
                    hintText: 'Enter or join group',
                  ),
                ),
                const SizedBox(height: 24),

                //save button
                ElevatedButton(
                  onPressed: _loading ? null : () => _save(profile),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _loading
                        ? const SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                  // child: _loading
                  //     ? const CircularProgressIndicator()
                  //     : const Text('Save'),
                ),
                const SizedBox(height: 24),

                //logout button
                ElevatedButton.icon(
                  onPressed: _loading ? null : () async {
                    await AuthService().signOut();
                    //navigate to the login screen, clearing history
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Log Out'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
   Future<void> _pickAndUploadImage(UserProfile profile) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _loading = true);
    final file = File(picked.path);
    final ref  = FirebaseStorage.instance
      .ref('profile_pictures/${profile.uid}.jpg');

    try {
      // upload
      await ref.putFile(file);
      final url = await ref.getDownloadURL();

      // update Firestore
      profile.photoURL = url;
      await _userSvc.updateProfile(profile);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save(UserProfile original) async {
    setState(() { _loading = true; });

    //build an updated profile
    final updated = UserProfile(
      uid:           original.uid,
      displayName:   _nameCtrl.text.trim(),
      email:         original.email,
      apartmentId:   _apartmentCtrl.text.trim().isEmpty ? null : _apartmentCtrl.text.trim(),
      photoURL:      original.photoURL,   
      notifyGrocery: _notifyGrocery,
      notifyExpiry:  _notifyExpiry,
      notifyMessage: _notifyMessage,
      defaultSort:   _defaultSort,
      privacy:       _privacy,
    );

    try {
      await _userSvc.updateProfile(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    } finally {
      if (mounted) setState(() { _loading = false; });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _apartmentCtrl.dispose();
    super.dispose();
  }
}
