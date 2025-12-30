import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'workout_plan_page.dart';

class ExperiencePage extends StatefulWidget {
  final String name;
  final String gender;
  final int age;
  final String goal;

  const ExperiencePage({
    super.key,
    required this.name,
    required this.gender,
    required this.age,
    required this.goal,
  });

  @override
  _ExperiencePageState createState() => _ExperiencePageState();
}

class _ExperiencePageState extends State<ExperiencePage> {
  String? selectedExperience;

  void _saveExperience() async {
  if (selectedExperience != null) {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'experience': selectedExperience,
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => WorkoutPage(
            name: widget.name,
            goal: widget.goal,
            experience: selectedExperience!,
          ),
        ),
      );
    }
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please select your experience level")),
    );
  }
}


  Widget _experienceButton(String label, Color color) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedExperience = label;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selectedExperience == label ? color.withOpacity(0.2) : Colors.white,
          border: Border.all(
            color: selectedExperience == label ? color : Colors.grey,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: selectedExperience == label ? color : Colors.black,
          ),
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
              "How experienced are you with fitness?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 30),
            _experienceButton("Beginner", Colors.green),
            _experienceButton("Intermediate", Colors.orange),
            _experienceButton("Advanced", Colors.red),
            const Spacer(),
            ElevatedButton(
              onPressed: _saveExperience,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Finish"),
            ),
          ],
        ),
      ),
    );
  }
}
