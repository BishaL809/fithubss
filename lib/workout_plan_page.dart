import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'day1_workout_page.dart';
import 'day2/day2_workout_page.dart';
import 'day3/day_3page.dart';
import 'day4/day4_workout_page.dart';
import 'day5/day_5page.dart';
import 'main_home_page.dart';

class WorkoutPage extends StatelessWidget {
  final String name;
  final String goal;
  final String experience;
  final bool showGetYourPlanButton;

  const WorkoutPage({
    super.key,
    required this.name,
    required this.goal,
    required this.experience,
    this.showGetYourPlanButton = true,
  });

Widget _dayBox(
  BuildContext context,
  String day,
  String description,
  IconData? icon,
  bool isToday,
  {String? imageAsset}  
)
 {
    return GestureDetector(
      onTap: () {
        if (day == "Day 1") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const Day1WorkoutPage()));
        } else if (day == "Day 2") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const Day2WorkoutPage()));
        } else if (day == "Day 3") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const Day3WorkoutPage()));
        } else if (day == "Day 4") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const Day4WorkoutPage()));
        } else if (day == "Day 5") {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const Day5WorkoutPage()));
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isToday
              ? const LinearGradient(
                  colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isToday ? null : Colors.grey[900],
          boxShadow: isToday
              ? [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
           imageAsset != null
    ? Image.asset(imageAsset, height: 30, width: 30)
    : Icon(icon, size: 30, color: isToday ? Colors.white : Colors.blueAccent),

            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isToday ? "🔥 $day (Today)" : day,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isToday ? Colors.white : Colors.white,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      color: isToday ? Colors.white70 : Colors.white60,
                    ),
                  ),
                ],
              ),
            ),
            if (isToday)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  if (day == "Day 1") {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const Day1WorkoutPage()));
                  } else if (day == "Day 2") {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const Day2WorkoutPage()));
                  } else if (day == "Day 3") {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const Day3WorkoutPage()));
                  } else if (day == "Day 4") {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const Day4WorkoutPage()));
                  } else if (day == "Day 5") {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const Day5WorkoutPage()));
                  }
                },
                child: const Text("View"),
              )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateTime.now();
    final DateTime startDate = DateTime(2024, 6, 10);
    final int daysPassed = today.difference(startDate).inDays;
    final int todayDay = (daysPassed % 5) + 1;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Text("Hey $name,", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            const Text("Your build muscle plan is ready!", style: TextStyle(fontSize: 18, color: Colors.white70)),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(FontAwesomeIcons.dumbbell, color: Colors.blueAccent),
                const SizedBox(width: 10),
                Text(goal, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white)),
                const SizedBox(width: 20),
                Icon(FontAwesomeIcons.userGraduate, color: Colors.purpleAccent),
                const SizedBox(width: 10),
                Text(experience, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white)),
              ],
            ),
            const SizedBox(height: 30),
            const Text("Your Weekly Plan", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 10),
           _dayBox(
  context,
  "Day 1",
  "CHEST AND TRICEPS BLAST",
  null,  
  todayDay == 1,
  imageAsset: 'assets/chest.png',
),

           _dayBox(
  context,
  "Day 2",
  "BACK AND BICEPS PUMP",
  null,  
  todayDay == 1,
  imageAsset: 'assets/back.png',
),
           _dayBox(
  context,
  "Day 3",
  "SHOULSER AND TRAPS SCULPT",
  null, 
  todayDay == 1,
  imageAsset: 'assets/shoulder.png',
),
            _dayBox(
  context,
  "Day 4",
  "LED DAY POWER",
  null, 
  todayDay == 1,
  imageAsset: 'assets/leg.png',
),
           _dayBox(
  context,
  "Day 5",
  "ABS AND QUADS",
  null,  
  todayDay == 1,
  imageAsset: 'assets/abs.png',
),
            if (showGetYourPlanButton) ...[
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MainHomePage(
                        name: name,
                        goal: goal,
                        experience: experience,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: const Text("Get Your Plan"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
