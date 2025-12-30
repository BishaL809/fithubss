import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class ProgressTrackingPage extends StatefulWidget {
  const ProgressTrackingPage({super.key});

  @override
  State<ProgressTrackingPage> createState() => _ProgressTrackingPageState();
}

class _ProgressTrackingPageState extends State<ProgressTrackingPage> {
  String selectedDay = 'day1';
  final List<String> dayOptions = ['day1', 'day2', 'day3', 'day4', 'day5'];

  String formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    final day = DateFormat('EEEE').format(date);
    final dateString = DateFormat('MMMM d, y').format(date);
    return '$day, $dateString';
  }

  Future<void> deleteEntry(String entryId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('progress')
        .doc(selectedDay)
        .collection('entries')
        .doc(entryId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("User not logged in", style: TextStyle(color: Colors.white))),
        backgroundColor: Color(0xFF121212),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Progress Tracking",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                dropdownColor: const Color(0xFF1E1E1E),
                value: selectedDay,
                iconEnabledColor: Colors.white,
                items: dayOptions.map((day) {
                  return DropdownMenuItem(
                    value: day,
                    child: Text(
                      day.toUpperCase(),
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedDay = value;
                    });
                  }
                },
              ),
            ),
          )
        ],
        centerTitle: true,
        backgroundColor: const Color(0xFF222222),
      ),
      backgroundColor: const Color(0xFF121212),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('progress')
            .doc(selectedDay)
            .collection('entries')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Error fetching data', style: TextStyle(color: Colors.white)),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.purpleAccent));
          }

          final entries = snapshot.data?.docs ?? [];

          if (entries.isEmpty) {
            return const Center(
              child: Text("No progress yet!", style: TextStyle(color: Colors.white70)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entryDoc = entries[index];
              final entryId = entryDoc.id;
              final entryData = entryDoc.data() as Map<String, dynamic>;

              final timestamp = entryData['timestamp'] as Timestamp?;
              final workouts = entryData['workouts'] as Map<String, dynamic>?;

              if (timestamp == null || workouts == null) {
                return const SizedBox.shrink();
              }

              return Dismissible(
                key: Key(entryId),
                direction: DismissDirection.endToStart,
                background: Container(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (_) async {
                  bool confirmed = false;
                  final deletedData = entryData;
                  await deleteEntry(entryId);
                  confirmed = true;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.grey[900],
                      content: const Text("Progress deleted"),
                      action: SnackBarAction(
                        label: "Undo",
                        textColor: Colors.blueAccent,
                        onPressed: () async {
                          final uid = FirebaseAuth.instance.currentUser?.uid;
                          if (uid != null) {
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(uid)
                                .collection('progress')
                                .doc(selectedDay)
                                .collection('entries')
                                .doc(entryId)
                                .set(deletedData);
                          }
                        },
                      ),
                    ),
                  );

                  return confirmed;
                },
                child: Card(
                  color: const Color(0xFF1E1E1E),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatDate(timestamp),
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...workouts.entries.map((workoutEntry) {
                          final workoutName = workoutEntry.key;
                          final workoutData = Map<String, dynamic>.from(
                            workoutEntry.value as Map<String, dynamic>,
                          );

                          final setsData = Map<String, dynamic>.from(
                            workoutData['sets'] as Map? ?? {},
                          );

                          final sortedSetKeys = setsData.keys.toList()
                            ..sort((a, b) => a.compareTo(b));

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  workoutName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.cyanAccent,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ...sortedSetKeys.map((setName) {
                                  final setDetails = Map<String, dynamic>.from(
                                    setsData[setName] as Map,
                                  );

                                  final reps = setDetails['reps']?.toString() ?? '-';
                                  final kg = setDetails['kg']?.toString() ?? '-';

                                  return Text(
                                    "• $setName: $reps reps × $kg kg",
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: Colors.grey[300],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
