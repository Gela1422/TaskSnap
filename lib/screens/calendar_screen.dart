import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:tasksnap_app/screens/task_detail_screen.dart';

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class CalendarScreen extends StatefulWidget {
  final String userId;
  const CalendarScreen({super.key, required this.userId});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  LinkedHashMap<DateTime, List<QueryDocumentSnapshot>> _events = LinkedHashMap(
    equals: _isSameDay,
    hashCode: (k) => k.day * 1000000 + k.month * 10000 + k.year,
  );
  
  List<QueryDocumentSnapshot> _selectedTasks = [];

  final Color kDarkBrown = const Color(0xFF5D4037);
  final Color kBeigeBackground = const Color(0xFFFFF9EB);
  final Color kCardWhite = Colors.white;
  final Color kAccentBrown = const Color(0xFFA1887F);

  LinkedHashMap<DateTime, List<QueryDocumentSnapshot>> _groupByDay(List<QueryDocumentSnapshot> docs) {
    final map = LinkedHashMap<DateTime, List<QueryDocumentSnapshot>>(
      equals: _isSameDay,
      hashCode: (k) => k.day * 1000000 + k.month * 10000 + k.year,
    );
    for (var d in docs) {
      final data = d.data() as Map<String, dynamic>;
      if (data['deadline'] != null) {
        final DateTime dt = (data['deadline'] as Timestamp).toDate();
        final DateTime key = DateTime(dt.year, dt.month, dt.day);
        map.putIfAbsent(key, () => []);
        map[key]!.add(d);
      }
    }
    return map;
  }

  List<QueryDocumentSnapshot> _getEventsFor(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _events[key] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    // Usamos Scaffold para mantener el color de fondo correcto
    return Scaffold( 
      backgroundColor: kCardWhite,
      body: Column(
        children: [
          const SizedBox(height: 20), // Espacio superior para que no choque con el AppBar

          
          // TARJETA DEL CALENDARIO
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(
                color: kCardWhite,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.7),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.only(bottom: 10),
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('users')
                    .doc(widget.userId)
                    .collection('tasks')
                    .orderBy('deadline')
                    .snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const SizedBox(
                      height: 300,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  
                  final docs = snap.data!.docs;
                  _events = _groupByDay(docs);
                  
                  if (_selectedDay != null) {
                    _selectedTasks = _getEventsFor(_selectedDay!);
                  }

                  return TableCalendar(
                    locale: 'es_ES',
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (d) =>
                        _selectedDay != null ? _isSameDay(d, _selectedDay!) : false,
                    
                    onDaySelected: (selected, focused) {
                      setState(() {
                        _selectedDay = selected;
                        _focusedDay = focused;
                        _selectedTasks = _getEventsFor(selected);
                      });
                    },
                    
                    eventLoader: (day) => _getEventsFor(day),
                    
                    headerStyle: HeaderStyle(
                      titleCentered: true,
                      formatButtonVisible: false,
                      titleTextStyle: TextStyle(
                        color: kDarkBrown,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                      leftChevronIcon: Icon(Icons.chevron_left, color: kDarkBrown),
                      rightChevronIcon: Icon(Icons.chevron_right, color: kDarkBrown),
                    ),
                    
                    calendarStyle: CalendarStyle(
                      selectedDecoration: BoxDecoration(
                        color: kDarkBrown,
                        shape: BoxShape.circle,
                      ),
                      selectedTextStyle: const TextStyle(color: Colors.white),
                      todayDecoration: BoxDecoration(
                        color: const Color(0xFFD7CCC8),
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: TextStyle(color: kDarkBrown),
                      markerDecoration: BoxDecoration(
                        color: kAccentBrown,
                        shape: BoxShape.circle,
                      ),
                      markersMaxCount: 1,
                      defaultTextStyle: TextStyle(color: kDarkBrown),
                      weekendTextStyle: TextStyle(color: kDarkBrown.withOpacity(0.7)),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 20),

          // LISTA DE TAREAS DEL DÍA
          Expanded(
            child: _selectedTasks.isEmpty
                ? Center(
                    child: Text(
                      _selectedDay == null
                          ? 'Selecciona un día'
                          : 'No hay tareas para este día',
                      style: TextStyle(color: kDarkBrown.withOpacity(0.6), fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    itemCount: _selectedTasks.length,
                    itemBuilder: (context, i) {
                      final doc = _selectedTasks[i];
                      final data = doc.data() as Map<String, dynamic>;
                      final DateTime deadline =
                          (data['deadline'] as Timestamp).toDate();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          leading: Container(
                            width: 4,
                            height: 40,
                            decoration: BoxDecoration(
                              color: kAccentBrown,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          title: Text(
                            data['title'] ?? 'Sin título',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: kDarkBrown,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            DateFormat('hh:mm a').format(deadline),
                            style: TextStyle(
                              color: kDarkBrown.withOpacity(0.6),
                            ),
                          ),
                          trailing: Icon(Icons.arrow_forward_ios, size: 14, color: kDarkBrown.withOpacity(0.4)),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TaskDetailScreen(
                                  userId: widget.userId,
                                  taskId: doc.id,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}