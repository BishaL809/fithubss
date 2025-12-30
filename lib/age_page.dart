import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'goal_page.dart';


class AgePage extends StatefulWidget {
  final String name;
  final String gender;

  const AgePage({super.key, required this.name, required this.gender});

  @override

  _AgePageState createState() => _AgePageState();
}

class _AgePageState extends State<AgePage> {
  int selectedAge = 18;

  void _saveAge() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'age': selectedAge,
        });

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => GoalPage(
              name: widget.name,
              gender: widget.gender,
              age: selectedAge,
            ),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to save age: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: "Fit", style: TextStyle(color: Colors.black)),
              TextSpan(text: "hub", style: TextStyle(color: Colors.purple)),
            ],
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "What's your age?",
            style: TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: ListWheelScrollView.useDelegate(
              itemExtent: 50,
              diameterRatio: 1.5,
              onSelectedItemChanged: (index) {
                setState(() {
                  selectedAge = index + 10;
                });
              },
              childDelegate: ListWheelChildBuilderDelegate(
                builder: (context, index) {
                  return Center(
                    child: Text(
                      '${index + 10}',
                      style: const TextStyle(fontSize: 24),
                    ),
                  );
                },
                childCount: 91,  
              ),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: _saveAge,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(200, 50),
            ),
            child: const Text("Continue"),
          ),
        ],
      ),
    );
  }
}

