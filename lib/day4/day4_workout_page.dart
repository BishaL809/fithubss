import 'package:fithubss/progress_tracking_page.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'leverseatedlegpress.dart';
import 'smithsquadpage.dart';
import 'sledhacksquadpage.dart';
import 'leverlegextension.dart';
import 'leverlyinglegcurl.dart';
import 'leverseatedcalfraise.dart';

class Day4WorkoutPage extends StatefulWidget {
  const Day4WorkoutPage({super.key});

  @override
  State<Day4WorkoutPage> createState() => _Day4WorkoutPageState();
}

class _Day4WorkoutPageState extends State<Day4WorkoutPage> {
  String workoutTitle = 'LEG DAY POWER';
  Set<String> completedWorkouts = {};

  final List<String> allWorkouts = [
    "LEVER SEATED LEG PRESS",
    "SMITH SQUAD",
    "SLED HACK SQUAD",
    "LEVER LEG EXTENSION",
    "LEVER LYING LEG CURL",
    "LEVER SEATED CALF RAISE",
  ];

  @override
  void initState() {
    super.initState();
    _loadWorkoutTitle();
    _loadCompletedWorkouts();
  }

  Future<void> _loadWorkoutTitle() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = doc.data();
      if (data != null && data.containsKey('day4Title')) {
        setState(() {
          workoutTitle = data['day4Title'] as String? ?? workoutTitle;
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
        .collection('day4Workouts')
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
                  'day4Title': newTitle,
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

  Future<void> _submitDay1Workouts() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);

    
    final progressRef = userDoc.collection('progress').doc('day4').collection('entries');

    final timestamp = Timestamp.now();


Map<String, dynamic> allWorkoutData = {};

for (var workout in completedWorkouts) {
  final workoutDoc = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('day4Workouts')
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
      'day4Completed': true,
      'day4SubmittedAt': Timestamp.now(),
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Day 4 workout submitted!")),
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
                case "LEVER SEATED LEG PRESS":
                  targetPage = const LeverseatedlegpressPage();
                  break;
                case "SMITH SQUAD":
                  targetPage = const SmithsquadPage();
                  break;
                case "SLED HACK SQUAD":
                  targetPage = const SledhacksquadPage();
                  break;
                case "LEVER LEG EXTENSION":
                  targetPage = const LeverlegextensionPage();
                  break;
                case "LEVER LYING LEG CURL":
                  targetPage = const LeverlyinglegcurlPage();
                  break;
                case "LEVER SEATED CALF RAISE":
                  targetPage = const LeverseatedcalfraisePage();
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
                  await FirebaseFirestore.instance.collection('users').doc(uid).update({'day4Title': ''});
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
            const Text("Working Muscles", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildMuscleBox("Quads", FontAwesomeIcons.dumbbell),
                  _buildMuscleBox("Calves", FontAwesomeIcons.handshake),
                  _buildMuscleBox("Glutes", FontAwesomeIcons.personRunning),
                  _buildMuscleBox("Hamstring", FontAwesomeIcons.arrowsUpDown),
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
              onPressed: allDone ? _submitDay1Workouts : null,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text("Submit Day 4"),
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
