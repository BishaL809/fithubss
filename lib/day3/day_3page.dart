import 'package:fithubss/progress_tracking_page.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'leverseatedshoulder.dart';
import 'dumbbellstandingoverhead.dart';
import 'dumbbellshrug.dart';
import 'leverlateralraise.dart';
import 'dumbbellseatedlateralraise.dart';
import 'cablestandingfacwpull.dart';

class Day3WorkoutPage extends StatefulWidget {
  const Day3WorkoutPage({super.key});

  @override
  State<Day3WorkoutPage> createState() => _Day3WorkoutPageState();
}

class _Day3WorkoutPageState extends State<Day3WorkoutPage> {
  String workoutTitle = 'SHOULDER AND TRAPS SCULPT';
  Set<String> completedWorkouts = {};

  final List<String> allWorkouts = [
    "LEVER SEATED SHOULDER PRESS",
    "DUMBBELL STANDING OVERHEAD PRESS",
    "CABLE STANDING FACE PULL",
    "DUMBBELL SHRUG",
    "LEVER LATERAL RAISE",
    "DUMBBELL SEATED LATERAL RAISE",
  ];

  @override
  void initState() {
    super.initState();
    _loadWorkoutTitle();
    _loadCompletedWorkouts();
    _checkIfDay3AlreadySubmitted();
  }

 Future<void> _checkIfDay3AlreadySubmitted() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data();
    if (data != null && data['day1Completed'] == true) {
      setState(() {
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Day 3 has already been submitted!")),
        );
      }
    }
  }

  Future<void> _loadCompletedWorkouts() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('day3Workouts')
        .get();

    setState(() {
      completedWorkouts = snapshot.docs.map((doc) => doc.id.toUpperCase()).toSet();
    });
  }

  Future<void> _renameWorkout() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final controller = TextEditingController(text: workoutTitle);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Rename Workout', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'New title',
            labelStyle: TextStyle(color: Colors.white70),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          ElevatedButton(
            onPressed: () async {
              final newTitle = controller.text.trim();
              if (newTitle.isNotEmpty) {
                await FirebaseFirestore.instance.collection('users').doc(uid).update({
                  'day3Title': newTitle,
                });
                setState(() {
                  workoutTitle = newTitle;
                });
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitDay3Workouts() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);
    final progressRef = userDoc.collection('progress').doc('day3').collection('entries');
    final timestamp = Timestamp.now();

    Map<String, dynamic> allWorkoutData = {};

    for (var workout in completedWorkouts) {
      final workoutDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('day3Workouts')
          .doc(workout)
          .get();

      final workoutData = workoutDoc.data();
      if (workoutData != null) {
        allWorkoutData[workout] = workoutData;
      }
    }

    if (allWorkoutData.isNotEmpty) {
      await progressRef.add({
        'timestamp': timestamp,
        'workouts': allWorkoutData,
      });
    }

    await userDoc.update({
      'day3Completed': true,
      'day3SubmittedAt': Timestamp.now(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Day 3 workout submitted!")),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ProgressTrackingPage()),
    );
  }

  Widget _buildMuscleBox(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white24),
        borderRadius: BorderRadius.circular(20),
        color: Colors.grey.shade800,
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.tealAccent),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _exerciseBox(String title) {
    final done = completedWorkouts.contains(title.toUpperCase());

    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: done ? Colors.green : Colors.white24),
        borderRadius: BorderRadius.circular(12),
        color: done ? Colors.green.withOpacity(0.1) : Colors.grey[850],
      ),
      child: Row(
        children: [
          Icon(Icons.fitness_center, color: done ? Colors.green : Colors.white),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: done ? Colors.green : Colors.white,
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.play_circle_fill, color: Colors.redAccent),
            onPressed: () {
              Widget? targetPage;

              switch (title.toUpperCase()) {
                case "LEVER SEATED SHOULDER PRESS":
                  targetPage = const LeverseatedshoulderPage();
                  break;
                case "DUMBBELL STANDING OVERHEAD PRESS":
                  targetPage = const DumbbellstandingoverheadPage();
                  break;
                case "CABLE STANDING FACE PULL":
                  targetPage = const CablestandingfaceepullropePage();
                  break;
                case "DUMBBELL SHRUG":
                  targetPage = const DumbbellshrugPage();
                  break;
                case "LEVER LATERAL RAISE":
                  targetPage = const LeverlateralraisePage();
                  break;
                case "DUMBBELL SEATED LATERAL RAISE":
                  targetPage = const DumbbellseatedlateralPage();
                  break;
                default:
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Video for $title coming soon!")),
                  );
              }

              if (targetPage != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => targetPage!),
                ).then((_) => _loadCompletedWorkouts());
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allDone = allWorkouts.every((w) => completedWorkouts.contains(w.toUpperCase()));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 1,
        leading: const BackButton(color: Colors.white),
        title: Text(
          workoutTitle,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            color: Colors.grey[900],
            onSelected: (value) async {
              if (value == 'rename') {
                await _renameWorkout();
              } else if (value == 'blank') {
                setState(() {
                  workoutTitle = '';
                });
                final uid = FirebaseAuth.instance.currentUser?.uid;
                if (uid != null) {
                  await FirebaseFirestore.instance.collection('users').doc(uid).update({'day3Title': ''});
                }
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'rename', child: Text("Rename", style: TextStyle(color: Colors.white))),
              PopupMenuItem(value: 'blank', child: Text("Leave Blank", style: TextStyle(color: Colors.white))),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Working Muscles", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildMuscleBox("Shoulder", FontAwesomeIcons.dumbbell),
                  _buildMuscleBox("Traps", FontAwesomeIcons.handshake),
                  _buildMuscleBox("Abs", FontAwesomeIcons.personRunning),
                  _buildMuscleBox("Chest", FontAwesomeIcons.arrowsUpDown),
                  _buildMuscleBox("Triceps", FontAwesomeIcons.handBackFist),
                  _buildMuscleBox("Biceps", FontAwesomeIcons.bolt),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Row(
              children: [
                Icon(Icons.fitness_center, color: Colors.white),
                SizedBox(width: 10),
                Text("Exercises", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
            const SizedBox(height: 10),
            ...allWorkouts.map(_exerciseBox),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: allDone ? _submitDay3Workouts : null,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text("Submit Day 3"),
              style: ElevatedButton.styleFrom(
                backgroundColor: allDone ? Colors.green : Colors.grey,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _loadWorkoutTitle {
}
