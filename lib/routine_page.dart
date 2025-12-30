import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class WeeklyProgress {
  final int daysCompleted;
  final int weeklyGoal;
  final int streak;

  WeeklyProgress({
    required this.daysCompleted,
    required this.weeklyGoal,
    required this.streak,
  });

  factory WeeklyProgress.fromFirestore(Map<String, dynamic> data) {
    return WeeklyProgress(
      daysCompleted: data['daysCompleted'] ?? 0,
      weeklyGoal: data['weeklyGoal'] ?? 5,
      streak: data['streak'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'daysCompleted': daysCompleted,
      'weeklyGoal': weeklyGoal,
      'streak': streak,
    };
  }
}

class RoutinePage extends StatefulWidget {
  const RoutinePage({super.key});

  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage> {
  WeeklyProgress? _progress;
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  late String currentWeekId;

  @override
  void initState() {
    super.initState();
    currentWeekId = _getWeekId(DateTime.now());
    _calculateProgressAndStreak();
  }

  String _getWeekId(DateTime date) {
    final beginningOfYear = DateTime(date.year, 1, 1);
    final diff = date.difference(beginningOfYear);
    final weekNumber = ((diff.inDays + beginningOfYear.weekday) / 7).floor();
    return 'week_${weekNumber}_${date.year}';
  }

  DateTime get _startOfCurrentWeek {
    final now = DateTime.now();
    return now.subtract(Duration(days: now.weekday - 1));
  }

  DateTime get _endOfCurrentWeek {
    final start = _startOfCurrentWeek;
    return start.add(const Duration(days: 6, hours: 23, minutes: 59));
  }

  Future<void> _calculateProgressAndStreak() async {
    final start = Timestamp.fromDate(_startOfCurrentWeek);
    final end = Timestamp.fromDate(_endOfCurrentWeek);
    DateTime today = DateTime.now();

    int daysCompleted = 0;
    bool workedOutToday = false;

    for (int i = 1; i <= 5; i++) {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('progress')
          .doc('day$i')
          .collection('entries')
          .where('timestamp', isGreaterThanOrEqualTo: start)
          .where('timestamp', isLessThanOrEqualTo: end)
          .get();

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final workouts = data['workouts'];
        if (workouts != null && (workouts as Map).isNotEmpty) {
          daysCompleted++;
          DateTime workoutDate = (data['timestamp'] as Timestamp).toDate();
          if (_isSameDay(workoutDate, today)) {
            workedOutToday = true;
          }
        }
      }
    }

    int currentStreak = 0;
    DateTime? lastStreakUpdateDate;

    final metaDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('progressSummary')
        .doc('meta')
        .get();

    if (metaDoc.exists) {
      final metaData = metaDoc.data()!;
      currentStreak = metaData['streak'] ?? 0;
      final lastDone = metaData['lastCompletedDate'];
      final lastStreakTs = metaData['lastStreakUpdateDate'];

      if (lastDone != null)
      // ignore: curly_braces_in_flow_control_structures
      if (lastStreakTs != null) {
        lastStreakUpdateDate = (lastStreakTs as Timestamp).toDate();
      }
    }

    // Streak Update Logic: +10 if worked out today & not already added today
    if (workedOutToday) {
      if (lastStreakUpdateDate == null || !_isSameDay(lastStreakUpdateDate, today)) {
        currentStreak += 10;
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('progressSummary')
            .doc('meta')
            .set({
          'streak': currentStreak,
          'lastCompletedDate': Timestamp.fromDate(today),
          'lastStreakUpdateDate': Timestamp.fromDate(today),
        });
      }
    }

    final progress = WeeklyProgress(
      daysCompleted: daysCompleted,
      weeklyGoal: 5,
      streak: currentStreak,
    );

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('progressSummary')
        .doc(currentWeekId)
        .set(progress.toMap());

    setState(() {
      _progress = progress;
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Weekly Routine", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.black,
      ),
      body: _progress == null
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildRoutineSummaryCard(_progress!),
                  const SizedBox(height: 30),
                  const Text(
                    "✅ 10 points per workout day.\n🔥 Keep going to build your streak!",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildRoutineSummaryCard(WeeklyProgress progress) {
    return Card(
      color: Colors.grey[850],
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Routine Summary",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _summaryItem("Goal", "${progress.weeklyGoal} workouts"),
                _summaryItem("Completed", "${progress.daysCompleted}"),
                _summaryItem("Streak", "${progress.streak} 🔥"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
