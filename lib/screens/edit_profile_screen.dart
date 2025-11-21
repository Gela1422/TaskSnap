import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const EditProfileScreen({
    super.key,
    required this.userData,
    required this.userId,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  late TextEditingController _usernameController;
  File? _image;
  bool _isLoading = false;
  late final String _userId;

  static const Color kDarkBrown = Color(0xFF5D4037);
  static const Color kBeigeBackground = Color(0xFFFFF9EB);
  static const Color kGreenButton = Color(0xFF9BBA74);
  static const Color kCoffeeButton = Color(0xFFA1887F);
  static const Color kCardWhite = Colors.white;
  static final BorderRadius kLargeBorderRadius = BorderRadius.circular(24);
  static final BorderRadius kPillBorderRadius = BorderRadius.circular(50);

  @override
  void initState() {
    super.initState();
    _userId = widget.userId; // guardamos el userId localmente
    _usernameController = TextEditingController(
        text: widget.userData['username'] ?? '');
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_userId.isEmpty) return;

    if (_usernameController.text.trim().isEmpty) {
      _showError("El nombre de usuario no puede estar vacío.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      // foto actual
      String? photoUrl = widget.userData['profilePhotoUrl'];

      if (_image != null) {
        final ref = _storage.ref().child('profile_pics').child('$_userId.jpg');

        await ref.putFile(
          _image!,
          SettableMetadata(contentType: 'image/jpeg'),
        );

        photoUrl = await ref.getDownloadURL();
      }

      await _firestore.collection('users').doc(_userId).set({
        'username': _usernameController.text.trim(),
        'profilePhotoUrl': photoUrl,
        'email': widget.userData['email'] ?? '',
        'uid': _userId,
      }, SetOptions(merge: true));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Perfil actualizado"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true); // retorna true para refrescar perfil
    } catch (e) {
      _showError("Error al guardar: $e");
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String? currentPhotoUrl = widget.userData['profilePhotoUrl'];

    return Scaffold(
      backgroundColor: kCardWhite,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 50, bottom: 20),
            color: kBeigeBackground,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 0,
                  left: 10,
                  bottom: 0,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: kDarkBrown),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const Text(
                  'Editar',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: kDarkBrown,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 30),

                  Center(
                    child: CircleAvatar(
                      radius: 70,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _image != null
                          ? FileImage(_image!) as ImageProvider
                          : (currentPhotoUrl != null ? NetworkImage(currentPhotoUrl) : null),
                      child: (_image == null && currentPhotoUrl == null)
                          ? const Icon(Icons.person, size: 75, color: Colors.grey)
                          : null,
                    ),
                  ),

                  const SizedBox(height: 30),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.upload, size: 18),
                      label: const Text(
                        'Subir foto',
                        style: TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kGreenButton,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: kPillBorderRadius),
                        minimumSize: const Size(180, 50),
                        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),

                  _label('Nombre de usuario'),
                  Container(
                    decoration: _buildShadowBox(),
                    child: TextField(
                      controller: _usernameController,
                      style: const TextStyle(color: kDarkBrown, fontSize: 18),
                      decoration: _inputDecoration(Icons.person_outline),
                    ),
                  ),

                  const SizedBox(height: 35),

                  _label('Correo electrónico'),
                  Container(
                    decoration: _buildShadowBox(),
                    child: TextField(
                      enabled: false,
                      controller: TextEditingController(
                        text: widget.userData['email'] ?? '',
                      ),
                      style: const TextStyle(fontSize: 18, color: Colors.black54),
                      decoration: _inputDecoration(Icons.email_outlined),
                    ),
                  ),

                  const SizedBox(height: 50),

                  Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kCoffeeButton,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: kPillBorderRadius),
                        minimumSize: const Size(double.infinity, 56),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Guardar',
                              style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(text,
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 16, color: kDarkBrown)));

  BoxDecoration _buildShadowBox() {
    return BoxDecoration(
      color: kCardWhite,
      borderRadius: kLargeBorderRadius,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          blurRadius: 10,
          offset: const Offset(0, 4),
        )
      ],
    );
  }

  InputDecoration _inputDecoration(IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: kDarkBrown.withOpacity(0.5), size: 24),
      filled: true,
      fillColor: Colors.transparent,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
    );
  }
}
