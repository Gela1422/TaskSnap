import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tasksnap_app/screens/register_screen.dart';
import 'package:tasksnap_app/screens/navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscureText = true;

  static const Color kDarkBrown = Color(0xFF5D4037);    
  static const Color kGreenButton = Color(0xFF9BBA74);
  static const Color kCardWhite = Colors.white;
  
  static final BorderRadius kPillBorderRadius = BorderRadius.circular(50);
  static final BorderRadius kCardBorderRadius = BorderRadius.circular(24);

  Future<void> _signIn() async //es para iniciar sesión
  {
    setState(() => _isLoading = true); //mostrar carga
    try {
      await _auth.signInWithEmailAndPassword( //iniciar sesión con email y contraseña
        email: _emailController.text.trim(), //elimina espacios en blanco
        password: _passwordController.text.trim(), //elimina espacios en blanco
      );

      final user = _auth.currentUser; //obtener usuario actual
      if (user != null && mounted) { //si el usuario no es nulo y el widget está montado
        Navigator.pushReplacement( //navegar a la pantalla principal y reemplazar la actual
          context,
          MaterialPageRoute(
            builder: (_) => NavigationScreen(userId: user.uid), // es para pasar solo el uid
          ),
        );
      }
    } on FirebaseAuthException catch (e) { //es para manejar errores de autenticación
      if (!mounted) return;
      _showError(_getErrorMessage(e.code)); //mostrar mensaje de error
    } catch (e) {
      if (!mounted) return;
      _showError("Ocurrió un error inesperado.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No se encontró un usuario con ese correo.';
      case 'wrong-password':
        return 'Contraseña incorrecta. Inténtalo de nuevo.';
      case 'invalid-email':
        return 'El formato del correo no es válido.';
      case 'invalid-credential':
        return 'Las credenciales son incorrectas.';
      default:
        return 'Ocurrió un error. Revisa tu conexión.';
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Helper para etiquetas
  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: kDarkBrown)),
      );

  // Helper para el contenedor con sombra
  BoxDecoration _buildShadowBox() {
    return BoxDecoration(
      color: kCardWhite,
      borderRadius: kCardBorderRadius,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.3), // Sombra
          blurRadius: 10,
          offset: const Offset(0, 4),
        )
      ],
    );
  }

  // Helper para el input limpio (sin bordes)
  InputDecoration _inputDecoration(String hint, {bool isPassword = false}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400]),
        filled: true,
        fillColor: Colors.transparent, // Fondo transparente
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: kDarkBrown.withOpacity(0.6),
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
              )
            : null,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCardWhite,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 160,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Si tienes un icono, iría aquí. Si no, solo texto estilizado.
                        Icon(Icons.check_circle_outline, size: 50, color: kGreenButton),
                        const SizedBox(height: 10),
                        const Text(
                          'TaskSnap',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: kDarkBrown,
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40), // Espacio distribuido

                const Text(
                  'Bienvenido de vuelta',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24, 
                    fontWeight: FontWeight.bold, 
                    color: kDarkBrown
                  ),
                ),
                
                const SizedBox(height: 30), // Espacio distribuido

                _label('Correo electrónico'),
                Container(
                  decoration: _buildShadowBox(),
                  child: TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: kDarkBrown),
                    decoration: _inputDecoration('ejemplo@correo.com'),
                  ),
                ),
                
                const SizedBox(height: 20),

                _label('Contraseña'),
                Container(
                  decoration: _buildShadowBox(),
                  child: TextField(
                    controller: _passwordController,
                    obscureText: _obscureText,
                    style: const TextStyle(color: kDarkBrown),
                    decoration: _inputDecoration('••••••••', isPassword: true),
                  ),
                ),

                const SizedBox(height: 40), // Espacio antes del botón

                ElevatedButton(
                  onPressed: _isLoading ? null : _signIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGreenButton,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: kPillBorderRadius),
                    elevation: 4,
                    shadowColor: kGreenButton.withOpacity(0.4),
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text(
                          'Iniciar Sesión', 
                          style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)
                        ),
                ),

                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("¿No tienes cuenta? ", style: TextStyle(color: kDarkBrown.withOpacity(0.7), fontSize: 16)),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
                      },
                      child: const Text(
                        "Regístrate",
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
        ),
      ),
    );
  }
}