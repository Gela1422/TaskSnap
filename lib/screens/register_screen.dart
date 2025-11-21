import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tasksnap_app/screens/navigation_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  File? _image;

  bool _obscureTextPass = true;
  bool _obscureTextConfirm = true;

  static const Color kDarkBrown = Color(0xFF5D4037);
  static const Color kBeigeBackground = Color(0xFFFFF9EB);
  static const Color kGreenButton = Color(0xFF9BBA74);
  static const Color kCoffeeButton = Color(0xFFC48D60);
  static const Color kCardWhite = Colors.white;

  static final BorderRadius kCardBorderRadius = BorderRadius.circular(24);
  static final BorderRadius kPillBorderRadius = BorderRadius.circular(50);

  Future<void> _pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() => _image = File(pickedFile.path));
      }
    } catch (e) {
      _showError("Error al seleccionar imagen: $e");
    }
  }

  Future<void> _register() async {
    if (_usernameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty ||
        _confirmPasswordController.text.trim().isEmpty) {
      _showError("Por favor completa todos los campos.");
      return;
    }

    if (_passwordController.text.trim() !=
        _confirmPasswordController.text.trim()) {
      _showError("Las contraseñas no coinciden.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final UserCredential cred =
          await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final User? user = cred.user;
      if (user == null) {
        _showError("No se pudo crear el usuario.");
        return;
      }

      String? photoUrl;

      if (_image != null) {
        final ref = _storage
            .ref()
            .child('profile_pics')
            .child('${user.uid}.jpg');

        await ref.putFile(_image!);
        photoUrl = await ref.getDownloadURL();
      }

      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'username': _usernameController.text.trim(),
        'email': _emailController.text.trim(), 
        'profilePhotoUrl': photoUrl,
        'createdAt': Timestamp.now(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => NavigationScreen(
            userId: user.uid,
          ),
        ),
      );

    } on FirebaseAuthException catch (e) {
      _showError(_handleAuthError(e));
    } catch (e) {
      _showError("Ocurrió un error inesperado: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'La contraseña es muy débil (mín. 6 caracteres).';
      case 'email-already-in-use':
        return 'El correo ya está registrado.';
      case 'invalid-email':
        return 'Ingresa un correo válido.';
      default:
        return 'Error desconocido.';
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: kDarkBrown,
          ),
        ),
      );

  BoxDecoration _buildShadowBox() {
    return BoxDecoration(
      color: kCardWhite,
      borderRadius: kCardBorderRadius,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 10,
          offset: const Offset(0, 4),
        )
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400]),
        filled: true,
        fillColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCardWhite,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 20),
            color: kBeigeBackground,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 5,
                  left: 10,
                  bottom: 0,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: kDarkBrown),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const Text(
                  'Crear Cuenta',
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: _buildShadowBox(),
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.grey[200],
                            backgroundImage:
                                _image != null ? FileImage(_image!) : null,
                            child: _image == null
                                ? const Icon(
                                    Icons.person,
                                    size: 60,
                                    color: Colors.grey,
                                  )
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: -6,
                          right: -6,
                          child: ElevatedButton(
                            onPressed: _pickImage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kCoffeeButton,
                              foregroundColor: Colors.white,
                              shape: const CircleBorder(),
                              padding: const EdgeInsets.all(10),
                              elevation: 3,
                            ),
                            child: const Icon(Icons.upload, size: 18),
                          ),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  _label('Nombre de usuario'),
                  Container(
                    decoration: _buildShadowBox(),
                    child: TextField(
                      controller: _usernameController,
                      style: const TextStyle(color: kDarkBrown),
                      decoration: _inputDecoration('Ingresa tu nombre'),
                    ),
                  ),

                  const SizedBox(height: 20),

                  _label('Correo electrónico'),
                  Container(
                    decoration: _buildShadowBox(),
                    child: TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: kDarkBrown),
                      decoration: _inputDecoration('Ingresa tu correo'),
                    ),
                  ),

                  const SizedBox(height: 20),

                  _label('Contraseña'),
                  Container(
                    decoration: _buildShadowBox(),
                    child: TextField(
                      controller: _passwordController,
                      obscureText: _obscureTextPass,
                      style: const TextStyle(color: kDarkBrown),
                      decoration: _inputDecoration('Ingresa tu contraseña').copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureTextPass ? Icons.visibility_off : Icons.visibility,
                            color: kDarkBrown.withOpacity(0.6),
                          ),
                          onPressed: () {
                            setState(() => _obscureTextPass = !_obscureTextPass);
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  _label('Confirmar contraseña'),
                  Container(
                    decoration: _buildShadowBox(),
                    child: TextField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureTextConfirm,
                      style: const TextStyle(color: kDarkBrown),
                      decoration: _inputDecoration('Confirma tu contraseña').copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureTextConfirm ? Icons.visibility_off : Icons.visibility,
                            color: kDarkBrown.withOpacity(0.6),
                          ),
                          onPressed: () {
                            setState(() => _obscureTextConfirm = !_obscureTextConfirm);
                          },
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kGreenButton,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: kPillBorderRadius,
                      ),
                      elevation: 4,
                      shadowColor: kGreenButton.withOpacity(0.4),
                    ),
                    child: _isLoading
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text(
                            'Registrarse',
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),

                  const SizedBox(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("¿Ya tienes una cuenta? ", style: TextStyle(color: kDarkBrown.withOpacity(0.7), fontSize: 16)),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          'Inicia sesión',
                          style: TextStyle(
                            color: kDarkBrown,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
