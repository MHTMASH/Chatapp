// lib/screens/profile_screen.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';

import '../../api/apis.dart';
import '../../helper/dialogs.dart';
import '../../main.dart';
import '../../models/chat_user.dart';
import '../widgets/profile_image.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final ChatUser user;

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _localImagePath;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: FocusScope.of(context).unfocus,
      child: Scaffold(
        appBar: AppBar(title: const Text('Profile Screen')),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: FloatingActionButton.extended(
            backgroundColor: Colors.redAccent,
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ),
        body: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: mq.width * .05),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: mq.height * .03),

                  // PROFILE PICTURE
                  Stack(
                    children: [
                      if (_localImagePath != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(mq.height * .1),
                          child: Image.file(
                            File(_localImagePath!),
                            width: mq.height * .2,
                            height: mq.height * .2,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        ProfileImage(
                          size: mq.height * .2,
                          url: widget.user.image,
                        ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: MaterialButton(
                          elevation: 1,
                          onPressed: _showBottomSheet,
                          shape: const CircleBorder(),
                          color: Colors.white,
                          child: const Icon(Icons.edit, color: Colors.blue),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: mq.height * .03),
                  Text(
                    widget.user.email,
                    style: const TextStyle(color: Colors.black54, fontSize: 16),
                  ),
                  SizedBox(height: mq.height * .05),

                  // NAME FIELD
                  TextFormField(
                    initialValue: widget.user.name,
                    onSaved: (val) => APIs.me.name = val ?? '',
                    validator: (val) => (val != null && val.isNotEmpty)
                        ? null
                        : 'Required Field',
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.person, color: Colors.blue),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      hintText: 'eg. Happy Singh',
                      label: Text('Name'),
                    ),
                  ),

                  SizedBox(height: mq.height * .02),

                  // ABOUT FIELD
                  TextFormField(
                    initialValue: widget.user.about,
                    onSaved: (val) => APIs.me.about = val ?? '',
                    validator: (val) => (val != null && val.isNotEmpty)
                        ? null
                        : 'Required Field',
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.info_outline, color: Colors.blue),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      hintText: 'eg. Feeling Happy',
                      label: Text('About'),
                    ),
                  ),

                  SizedBox(height: mq.height * .05),

                  // UPDATE BUTTON
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      shape: const StadiumBorder(),
                      minimumSize: Size(mq.width * .5, mq.height * .06),
                    ),
                    onPressed: _updateProfile,
                    icon: const Icon(Icons.edit, size: 28),
                    label: const Text('UPDATE', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    Dialogs.showLoading(context);
    await APIs.updateActiveStatus(false);
    await APIs.auth.signOut();
    await GoogleSignIn().signOut();
    Navigator.pop(context); // hide loading
    Navigator.pop(context); // back to home
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _updateProfile() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      APIs.updateUserInfo().then((_) {
        Dialogs.showSnackbar(context, 'Profile Updated Successfully!');
      });
    }
  }

  void _showBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _buildImagePickerSheet(),
    );
  }

  Widget _buildImagePickerSheet() {
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.only(
        top: mq.height * .03,
        bottom: mq.height * .05,
      ),
      children: [
        const Text(
          'Pick Profile Picture',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: mq.height * .02),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildPickerButton(
                ImageSource.gallery, 'assets/images/add_image.png'),
            _buildPickerButton(ImageSource.camera, 'assets/images/camera.png'),
          ],
        ),
      ],
    );
  }

  Widget _buildPickerButton(ImageSource source, String assetPath) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        shape: const CircleBorder(),
        fixedSize: Size(mq.width * .3, mq.height * .15),
      ),
      onPressed: () async {
        final picker = ImagePicker();
        final XFile? image = await picker.pickImage(
          source: source,
          imageQuality: 80,
        );
        if (image == null) return;

        setState(() => _localImagePath = image.path);

        // Upload to Cloudinary and get URL
        final newUrl = await APIs.updateProfilePicture(File(image.path));
        if (newUrl != null) {
          // CHANGED: update Firebase Auth user's photoURL
          await APIs.auth.currentUser?.updatePhotoURL(newUrl);

          setState(() {
            widget.user.image = newUrl; // CHANGED: update screen user model
            APIs.me.photoURL = newUrl; // CHANGED: update shared user model
            _localImagePath = null; // clear local preview
          });
        }

        if (mounted) Navigator.pop(context);
      },
      child: Image.asset(assetPath),
    );
  }
}
