import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:tasksnap_app/screens/task_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final String userId;
  const HomeScreen({super.key, required this.userId});

  static const Color kDarkBrown = Color(0xFF5D4037);
  static const Color kBeigeBackground = Color(0xFFFFF9EB);
  static const Color kCardWhite = Colors.white;
  static const Color kTextGrey = Color(0xFF8D6E63); 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCardWhite,
      body: Column(
        children: [
          
          const SizedBox(height: 10),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userId)
                  .collection('tasks')
                  .orderBy('deadline')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Error al cargar', style: TextStyle(color: kDarkBrown)),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: kDarkBrown));
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No tienes tareas aún.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: kDarkBrown,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final data = doc.data() as Map<String, dynamic>;

                    final String title = data['title'] ?? 'Sin título';
                    final String? description = data['description'];
                    final String? imgUrl = data['imageUrl'];
                    final Timestamp ts = data['deadline'];
                    final DateTime deadline = ts.toDate();

                    final DateTime now = DateTime.now();
                    final DateTime today = DateTime(now.year, now.month, now.day);
                    final DateTime dueDay = DateTime(deadline.year, deadline.month, deadline.day);

                    bool isExpired = dueDay.isBefore(today);
                    bool isToday = dueDay.isAtSameMomentAs(today);

                    Color statusColor = Colors.grey.shade300; 
                    if (isExpired) {
                      statusColor = const Color(0xFFEF5350); 
                    } else if (isToday) {
                      statusColor = const Color(0xFFFFB74D); 
                    }

                    return GestureDetector(
                      onTap: () async { 
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TaskDetailScreen(
                              userId: userId,
                              taskId: doc.id,
                            ),
                          ),
                        );
                        if (updated == true) {
                          (context as Element).reassemble();
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        height: 140, // Altura fija para uniformidad
                        decoration: BoxDecoration(
                          color: kCardWhite,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 130,
                              height: 140,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(25),
                                  bottomLeft: Radius.circular(25),
                                ),
                                image: (imgUrl != null && imgUrl.isNotEmpty)
                                    ? DecorationImage(
                                        image: FileImage(File(imgUrl)),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                                color: Colors.grey[200], // Fondo si no hay imagen
                              ),
                              child: (imgUrl == null || imgUrl.isEmpty)
                                  ? Icon(Icons.image_outlined,
                                      size: 40, color: Colors.grey[400])
                                  : null,
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(15, 15, 15, 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Título
                                    Text(
                                      title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: kDarkBrown,
                                        fontSize: 18,
                                        height: 1.1,
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    // Fecha Límite
                                    Text(
                                      "Límite: ${DateFormat('dd MMM, hh:mm a').format(deadline)}",
                                      style: const TextStyle(
                                        color: kTextGrey,
                                        fontSize: 12,
                                      ),
                                    ),
                                    
                                    const Spacer(), // Empuja el contenido hacia abajo

                                    // Fila inferior: Descripción corta + Indicador
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Descripción corta (Texto)
                                        Expanded(
                                          child: Text(
                                            description ?? "Sin detalles",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: kTextGrey.withOpacity(0.7),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        
                                        // Círculo Indicador de Estado
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: statusColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}