import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:tasksnap_app/services/notification_service.dart';

class AddTaskScreen extends StatefulWidget {
  final String userId;
  const AddTaskScreen({super.key, required this.userId});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  // Controladores y Variables
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  File? _image;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker(); //es para seleccionar imagenes de la galeria o camara
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Color kDarkBrown = const Color(0xFF5D4037);
  final Color kBeigeBackground = const Color(0xFFFFF9EB);
  final Color kLightButton = const Color(0xFFF3E5C2);
  final Color kCoffee = const Color(0xFFA1887F);
  final Color kCardWhite = Colors.white;
  final Color kGreenButton = const Color(0xFF7CB342);

  @override
  void dispose()
  {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  //es para guardar la imagen en el directorio de la app
  Future<String> _saveFileToAppDir(File file) async //guardar imagen en el directorio de la app
  {
    final dir = await getApplicationDocumentsDirectory();
    final filename =
        "${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}"; //es para evitar nombres duplicados
    final newPath = path.join(dir.path, filename);
    final copied = await file.copy(newPath);
    return copied.path;
  }

  Future<void> _pickImage(ImageSource source) async //para seleccionar imagen de la galeria o camara
  {
    try {
      final XFile? picked =
          await _picker.pickImage(source: source, imageQuality: 80); //es para reducir calidad y tamaño
      if (picked == null) return;

      final saved = await _saveFileToAppDir(File(picked.path)); //guardar en directorio de la app

      setState(() => _image = File(saved)); //actualizar estado con la nueva imagen
    } catch (e) {
      _showError('Error al seleccionar imagen: $e'); //mostrar error si falla
    }
  }

  Future<void> _selectDate(BuildContext context) async //para seleccionar fecha
  {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: kDarkBrown,
              onPrimary: Colors.white,
              surface: kBeigeBackground,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: kDarkBrown,
              onPrimary: Colors.white,
              surface: kBeigeBackground,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _saveTask() async //para guardar la tarea en Firestore
  {
    // Validación manual simple
    if (_titleController.text.trim().isEmpty ||
        _selectedDate == null ||
        _selectedTime == null) //si el titulo esta vacio o no se selecciono fecha u hora
        {
      _showError("Completa el título y selecciona fecha/hora.");
      return;
    }

    setState(() => _isLoading = true);

    try { // Guardar tarea en Firestore
      String? localImagePath; // Ruta local de la imagen
      if (_image != null) localImagePath = _image!.path; //si hay imagen, obtener su ruta

      final deadline = DateTime( //combinar fecha y hora seleccionadas
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final taskRef = _firestore // referencia al documento de la tarea
          .collection("users") // 
          .doc(widget.userId)
          .collection("tasks")
          .doc();

      final taskId = taskRef.id;

      await taskRef.set({ //guardar datos de la tarea
        "id": taskId,
        "title": _titleController.text.trim(),
        "description": _descriptionController.text.trim(),
        "deadline": Timestamp.fromDate(deadline),
        "imageUrl": localImagePath,
        "isCompleted": false,
        "createdAt": Timestamp.now(),
      });

      await NotificationService.scheduleTaskNotification( // es para programar notificación
        taskId: taskId,
        title: _titleController.text.trim(),
        deadline: deadline,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context) //mostrar mensaje de tarea guardada
          .showSnackBar(const SnackBar(content: Text("¡Tarea guardada!")));
      Navigator.pop(context); //volver a la pantalla anterior
    } catch (e) {
      _showError("Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }


  Widget _buildLabel(String text, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Row(
        children: [
          Text(
            text,
            style: TextStyle(
              color: kDarkBrown,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (icon != null) ...[
            const SizedBox(width: 6),
            Icon(icon, size: 18, color: Colors.grey),
          ]
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateText = _selectedDate == null
        ? "Seleccionar"
        : DateFormat("dd/MM/yyyy").format(_selectedDate!);
    final timeText = _selectedTime == null
        ? "Seleccionar"
        : _selectedTime!.format(context);

    final cleanInputDecoration = InputDecoration(
      filled: true,
      fillColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
    );

    final shadowBoxDecoration = BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: kCardWhite,
      appBar: AppBar(
        backgroundColor: kBeigeBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: kDarkBrown),
        title: Text(
          "Nueva Tarea",
          style: TextStyle(
            color: kDarkBrown,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("Título"),
            Container(
              decoration: shadowBoxDecoration,
              child: TextField(
                controller: _titleController,
                style: TextStyle(color: kDarkBrown),
                decoration: cleanInputDecoration.copyWith(hintText: "Título..."),
              ),
            ),
            const SizedBox(height: 20),

            _buildLabel("Descripción"),
            Container(
              decoration: shadowBoxDecoration,
              child: TextField(
                controller: _descriptionController,
                maxLines: 4,
                style: TextStyle(color: kDarkBrown),
                decoration: cleanInputDecoration.copyWith(hintText: "Descripción..."),
              ),
            ),
            const SizedBox(height: 25),

            Row(
              children: [
                // Fecha
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("Fecha", icon: Icons.calendar_today_outlined),
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: shadowBoxDecoration,
                          child: Center(
                            child: Text(
                              dateText,
                              style: TextStyle(color: kDarkBrown, fontSize: 15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Hora
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("Hora", icon: Icons.access_time),
                      GestureDetector(
                        onTap: () => _selectTime(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: shadowBoxDecoration,
                          child: Center(
                            child: Text(
                              timeText,
                              style: TextStyle(color: kDarkBrown, fontSize: 15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            _buildLabel("Imagen"),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Vista previa
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEEEEE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _image == null
                        ? Icon(Icons.image_not_supported,
                            color: Colors.grey[400], size: 40)
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(_image!, fit: BoxFit.cover),
                          ),
                  ),
                  const SizedBox(width: 20),

                  // Botones de acción
                  Expanded(
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kCoffee,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.camera_alt, size: 18),
                            label: const Text("Tomar foto"),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kLightButton,
                              foregroundColor: kDarkBrown,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.photo_library, size: 18),
                            label: const Text("Subir foto"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGreenButton,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Guardar Tarea",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}