import 'package:fithubss/progress_tracking_page.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cable_latpulldown.dart';
import 'lever_seatedrow.dart';
import 'cable_seatedrow.dart';
import 'barbell_curl.dart';
import 'dumbbell_alternate_biceps.dart';
import 'dumbbell_prone_incline_curl.dart';

class Day2WorkoutPage extends StatefulWidget {
  const Day2WorkoutPage({super.key});

  @override
  State<Day2WorkoutPage> createState() => _Day2WorkoutPageState();
}

class _Day2WorkoutPageState extends State<Day2WorkoutPage> {
  String workoutTitle = 'BACK AND BICEPS';
  Set<String> completedWorkouts = {};
  bool alreadySubmitted = false;

  final List<String> allWorkouts = [
    "CABLE LAT PULL DOWN",
    "LEVER SEATED ROW",
    "CABLE SEATED ROW",
    "BARBELL CURL",
    "DUMBLE ALTERNATE BICEPS CURL",
    "DUMBLE PRONE INCLINE CURL",
  ];

  @override
  void initState() {
    super.initState();
    _loadWorkoutTitle();
    _loadCompletedWorkouts();
    _checkIfDay2AlreadySubmitted();
  }

  Future<void> _checkIfDay2AlreadySubmitted() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data();
    if (data != null && data['day2Completed'] == true) {
      setState(() {
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Day 2 has already been submitted!")),
        );
      }
    }
  }

  Future<void> _loadWorkoutTitle() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = doc.data();
      if (data != null && data.containsKey('day2Title')) {
        setState(() {
          workoutTitle = data['day2Title'] as String? ?? workoutTitle;
        });
      }
    }
  }

  Future<void> _loadCompletedWorkouts() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('day2Workouts')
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
                  'day2Title': newTitle,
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

  Future<void> _submitDay2Workouts() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || alreadySubmitted) return;

    final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);
    final progressRef = userDoc.collection('progress').doc('day2').collection('entries');
    final timestamp = Timestamp.now();

    Map<String, dynamic> allWorkoutData = {};

    for (var workout in completedWorkouts) {
      final workoutDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('day2Workouts')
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

      await userDoc.update({
        'day2Completed': true,
        'day2SubmittedAt': timestamp,
      });

      setState(() {
        alreadySubmitted = true;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProgressTrackingPage()),
      );
    }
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
                case "CABLE LAT PULL DOWN":
                  targetPage = const CableLatPullDownPage();
                  break;
                case "LEVER SEATED ROW":
                  targetPage = const LeverSeatedrowPage();
                  break;
                case "CABLE SEATED ROW":
                  targetPage = const CableSeatedrowPage();
                  break;
                case "BARBELL CURL":
                  targetPage = const BarbellcurlPage();
                  break;
                case "DUMBLE ALTERNATE BICEPS CURL":
                  targetPage = const DumbbellAlternateBicepsPage();
                  break;
                case "DUMBLE PRONE INCLINE CURL":
                  targetPage = const DumbbellinclinepronePage();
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
                  await FirebaseFirestore.instance.collection('users').doc(uid).update({'day2Title': ''});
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
                  _buildMuscleBox("Biceps", FontAwesomeIcons.dumbbell),
                  _buildMuscleBox("Lats", FontAwesomeIcons.handshake),
                  _buildMuscleBox("Forearms", FontAwesomeIcons.personRunning),
                  _buildMuscleBox("Traps", FontAwesomeIcons.arrowsUpDown),
                  _buildMuscleBox("Shoulder", FontAwesomeIcons.handBackFist),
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
              onPressed: allDone && !alreadySubmitted ? _submitDay2Workouts : null,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text("Submit Day 2"),
              style: ElevatedButton.styleFrom(
                backgroundColor: allDone && !alreadySubmitted ? Colors.green : Colors.grey,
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
