import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:tasksnap_app/services/notification_service.dart';

class EditTaskScreen extends StatefulWidget {
  final String userId;
  final String taskId;
  final Map<String, dynamic> taskData;

  const EditTaskScreen({
    super.key,
    required this.userId,
    required this.taskId,
    required this.taskData,
  });

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  File? _image;

  final ImagePicker _picker = ImagePicker();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? existingImagePath;

  final Color kDarkBrown = const Color(0xFF5D4037);
  final Color kBeigeBackground = const Color(0xFFFFF9EB);
  final Color kLightButton = const Color(0xFFF3E5C2);
  final Color kCoffee = const Color(0xFFA1887F);
  final Color kCardWhite = Colors.white;

  @override
  void initState() {
    super.initState();

    _titleController =
        TextEditingController(text: widget.taskData["title"] ?? "");
    _descriptionController =
        TextEditingController(text: widget.taskData["description"] ?? "");

    Timestamp ts = widget.taskData["deadline"];
    final date = ts.toDate();

    _selectedDate = date;
    _selectedTime = TimeOfDay(hour: date.hour, minute: date.minute);

    existingImagePath = widget.taskData["imageUrl"];

    if (existingImagePath != null && existingImagePath!.isNotEmpty) {
      _image = File(existingImagePath!);
    }
  }

  // guardar imagen local
  Future<String> _saveFileToAppDir(File file) async //guardar archivo en el directorio de la app
  {
    final dir = await getApplicationDocumentsDirectory(); //obtener directorio de documentos de la app
    final filename =
        "${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}"; //crear nombre unico para el archivo
    final newPath = path.join(dir.path, filename); //crear nueva ruta para el archivo
    return (await file.copy(newPath)).path; //copiar el archivo y devolver la nueva ruta
  }

  Future<void> _pickImage(ImageSource source) async { //para seleccionar imagen desde camara o galeria
    final picked = await _picker.pickImage(source: source, imageQuality: 80);

    if (picked == null) return;

    final savedPath = await _saveFileToAppDir(File(picked.path)); //guardar la imagen en el directorio de la app

    setState(() {
      _image = File(savedPath);
    });
  }

  Future<void> _saveTask() async {
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona fecha y hora")),
      );
      return;
    }

    final deadline = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    String? imagePathToSave = existingImagePath;

    if (_image != null) {
      imagePathToSave = _image!.path;
    }

    try {
      await _firestore
          .collection("users")
          .doc(widget.userId)
          .collection("tasks")
          .doc(widget.taskId)
          .update({
        "title": _titleController.text.trim(),
        "description": _descriptionController.text.trim(),
        "deadline": Timestamp.fromDate(deadline),
        "imageUrl": imagePathToSave,
      });
      await NotificationService.scheduleTaskNotification(
      taskId: widget.taskId,
      title: _titleController.text.trim(),
      deadline: deadline,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error al guardar: $e")));
    }
  }

  // Widget auxiliar para las etiquetas de los campos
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
    final dateText = DateFormat("dd/MM/yyyy").format(_selectedDate!);
    final timeText = _selectedTime!.format(context);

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
          "Editar",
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
                decoration: cleanInputDecoration,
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
                decoration: cleanInputDecoration,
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
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate!,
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
                        },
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
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _selectedTime!,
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
                        },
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
                              backgroundColor: kCoffee, // Botón Oscuro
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
                              backgroundColor: kLightButton, // Botón Claro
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
                onPressed: _saveTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7CB342),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  "Guardar Cambios",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
