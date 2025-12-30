import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'experience_page.dart';

class GoalPage extends StatefulWidget {
  final String name;
  final String gender;
  final int age;

  const GoalPage({
    super.key,
    required this.name,
    required this.gender,
    required this.age,
  });

  @override
  _GoalPageState createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  String? selectedGoal;

  void _saveGoal() async {
    if (selectedGoal != null) {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'goal': selectedGoal,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Goal saved: $selectedGoal')),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ExperiencePage(
              name: widget.name,
              gender: widget.gender,
              age: widget.age,
              goal: selectedGoal!,
            ),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select your goal")),
      );
    }
  }

  Widget _goalButton(String label, IconData icon, Color color) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedGoal = label;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selectedGoal == label ? color.withOpacity(0.2) : Colors.white,
          border: Border.all(
            color: selectedGoal == label ? color : Colors.grey,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selectedGoal == label ? color : Colors.black),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: selectedGoal == label ? color : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: "Fit", style: TextStyle(color: Colors.black)),
              TextSpan(text: "hub", style: TextStyle(color: Color.fromARGB(255, 127, 0, 255))),
            ],
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 30),
            const Text(
              "What is your main goal?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 30),
            _goalButton("Build Muscle", FontAwesomeIcons.dumbbell, Colors.blue),
            _goalButton("Keep Fit", FontAwesomeIcons.heartPulse, Colors.green),
            _goalButton("Lose Weight", FontAwesomeIcons.fire, Colors.red),
            const Spacer(),
            ElevatedButton(
              onPressed: _saveGoal,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}

