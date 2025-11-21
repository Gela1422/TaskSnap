import 'dart:io'; //task_detail_screen.dart 
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'edit_task_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  final String userId;
  final String taskId;

  const TaskDetailScreen({super.key, required this.userId, required this.taskId});

  static const Color kDarkBrown = Color(0xFF5D4037);       
  static const Color kBeigeBackground = Color(0xFFFFF9EB); 
  static const Color kBodyWhite = Colors.white;            
  
  static const Color kButtonDelete = Color(0xFF8D6E63);  
  static const Color kButtonEdit = Color(0xFFF5E6CC);      

  @override
  Widget build(BuildContext context) {
    return Scaffold( 
      backgroundColor: kBeigeBackground,
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('tasks')
            .doc(taskId)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: kDarkBrown));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final imgUrl = data['imageUrl'];
          final title = data['title'] ?? 'Sin título';
          final description = data['description'] ?? 'Sin descripción';
          final Timestamp ts = data['deadline'] ?? Timestamp.now();
          final date = ts.toDate();

          return Column(
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: kDarkBrown, size: 30),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Text(
                          "Detalles",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: kDarkBrown,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Roboto', 
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), 
                    ],
                  ),
                ),
              ),

              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: kBodyWhite, 
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Imagen
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.5), 
                                    blurRadius: 15,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                                image: imgUrl != null && imgUrl.isNotEmpty
                                    ? DecorationImage(
                                        image: FileImage(File(imgUrl)),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: (imgUrl == null || imgUrl.isEmpty)
                                  ? Icon(Icons.image, size: 50, color: Colors.grey[300])
                                  : null,
                            ),

                            const SizedBox(width: 25),

                            Expanded(
                              child: Container(
                                height: 120, 
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    color: kDarkBrown,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),

                        const SizedBox(height: 40),

                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 10),
                          child: Text(
                            "Descripción",
                            style: TextStyle(
                              color: kDarkBrown,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 150),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 4),
                              )
                            ],
                            border: Border.all(color: Colors.grey.shade100),
                          ),
                          child: Text(
                            description,
                            style: const TextStyle(color: kDarkBrown, fontSize: 16),
                          ),
                        ),

                        const SizedBox(height: 35),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                                    child: Row(
                                      children: [
                                        Icon(Icons.calendar_today_rounded, size: 20, color: kDarkBrown.withOpacity(0.6)),
                                        const SizedBox(width: 8),
                                        const Text("Fecha",
                                            style: TextStyle(
                                                color: kDarkBrown,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(vertical: 22),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(35),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        )
                                      ],
                                      border: Border.all(color: Colors.grey.shade100),
                                    ),
                                    child: Center(
                                      child: Text(
                                        DateFormat("dd/MM/yyyy").format(date),
                                        style: const TextStyle(
                                            color: kDarkBrown, fontSize: 16),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 25),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                                    child: Row(
                                      children: [
                                        Icon(Icons.access_time_rounded, size: 20, color: kDarkBrown.withOpacity(0.6)),
                                        const SizedBox(width: 8),
                                        const Text("Hora",
                                            style: TextStyle(
                                                color: kDarkBrown,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(vertical: 22),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(35),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        )
                                      ],
                                      border: Border.all(color: Colors.grey.shade100),
                                    ),
                                    child: Center(
                                      child: Text(
                                        DateFormat("hh:mm a").format(date),
                                        style: const TextStyle(
                                            color: kDarkBrown, fontSize: 16),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 80), 

                        Row(
                          children: [
                            // Botón Editar
                            Expanded(
                              child: SizedBox(
                                height: 55,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kButtonEdit,
                                    foregroundColor: kDarkBrown,
                                    elevation: 3,
                                    shadowColor: Colors.black.withOpacity(0.2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final updated = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                    builder: (_) => EditTaskScreen(
                                    userId: userId,
                                    taskId: taskId,
                                    taskData: data,
                                    ),
                                    ),
                               );

                              if (updated == true) {
                                   Navigator.pop(context, true); 
                                }
                                    },
                                  child: const Text("Editar",
                                      style: TextStyle(
                                          fontSize: 18, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 20), 
                            // Botón Eliminar
                            Expanded(
                              child: SizedBox(
                                height: 55,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kButtonDelete,
                                    foregroundColor: Colors.white,
                                    elevation: 3,
                                    shadowColor: Colors.black.withOpacity(0.2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  onPressed: () async {
                                    await FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(userId)
                                        .collection('tasks')
                                        .doc(taskId)
                                        .delete();
                                    if (context.mounted) {
                                      Navigator.pop(context);
                                    }
                                  },
                                  child: const Text(
                                    "Eliminar",
                                    style: TextStyle(
                                        fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 50), // Espacio final para que no se pegue al borde
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}