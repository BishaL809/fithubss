import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorkoutDetailPage extends StatefulWidget {
  final String workoutId;

  const WorkoutDetailPage({super.key, required this.workoutId});

  @override
  State<WorkoutDetailPage> createState() => _WorkoutDetailPageState();
}

class _WorkoutDetailPageState extends State<WorkoutDetailPage> {
  final TextEditingController _targetController = TextEditingController();
  bool _savingTarget = false;

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _saveTarget(String target) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() {
      _savingTarget = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('day1Workouts')
          .doc(widget.workoutId)
          .update({'target': target});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Target saved!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save target: $e')),
      );
    } finally {
      setState(() {
        _savingTarget = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Workout Detail')),
        body: const Center(child: Text('User not logged in')),
      );
    }

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('day1Workouts')
        .doc(widget.workoutId);

    return Scaffold(
      appBar: AppBar(
        title: StreamBuilder<DocumentSnapshot>(
          stream: docRef.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) return const Text('Error');
            if (!snapshot.hasData || !snapshot.data!.exists) return const Text('Loading...');
            final data = snapshot.data!.data() as Map<String, dynamic>;
            final workoutName = data['workoutName'] ?? 'Workout';
            final day = data['day'] ?? '';
            return Text('$workoutName - $day');
          },
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: docRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Error loading workout data'));
          if (!snapshot.hasData || !snapshot.data!.exists) return const Center(child: CircularProgressIndicator());

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final sets = data['sets'] as Map<String, dynamic>? ?? {};
          final target = data['target'] ?? '';

          if (_targetController.text != target) {
            _targetController.text = target;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...sets.entries.map((entry) {
                final setName = entry.key;
                final setData = entry.value as Map<String, dynamic>;
                final reps = setData['reps'] ?? '-';
                final kg = setData['kg'] ?? '-';

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(setName.toUpperCase()),
                    subtitle: Text('Reps: $reps, Kg: $kg'),
                  ),
                );
              }),

              const SizedBox(height: 30),

              const Text(
                "Set Your Next Target",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: _targetController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Next Target (e.g., Bench 40 kg)',
                  suffixIcon: _savingTarget
                      ? const Padding(
                          padding: EdgeInsets.all(10.0),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          icon: const Icon(Icons.save),
                          onPressed: () {
                            final newTarget = _targetController.text.trim();
                            if (newTarget.isNotEmpty) {
                              _saveTarget(newTarget);
                            }
                          },
                        ),
                ),
              ),
              const SizedBox(height: 20),

ElevatedButton.icon(
  onPressed: () async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('day1Workouts')
        .doc(widget.workoutId)
        .get();

    final data = doc.data();
    if (data != null) {
      final sets = data['sets'] ?? {};
      final workoutName = data['workoutName'] ?? 'Workout';

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('progress')
          .doc('day1')
          .collection('entries')
          .add({
        'timestamp': Timestamp.now(),
        'workouts': {
          workoutName: sets,
        },
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout progress saved!')),
      );
    }
  },
  icon: const Icon(Icons.check),
  label: const Text('Mark as Done'),
),

            ],
          );
        },
      ),
    );
  }
}
