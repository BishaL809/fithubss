import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'accountpage.dart';
import 'workout_plan_page.dart';
import 'progress_tracking_page.dart';
import 'routine_page.dart'; 

class MainHomePage extends StatefulWidget {
  final String name;
  final String goal;
  final String experience;

  const MainHomePage({
    super.key,
    required this.name,
    required this.goal,
    required this.experience,
  });

  @override
  State<MainHomePage> createState() => _MainHomePageState();
}

class _MainHomePageState extends State<MainHomePage> {
  int _selectedIndex = 1;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const RoutinePage(),  
      WorkoutPage(
        name: widget.name,
        goal: widget.goal,
        experience: widget.experience,
        showGetYourPlanButton: false,
      ),
      const ProgressTrackingPage(),
      AccountPage(
        name: widget.name,
        goal: widget.goal,
        experience: widget.experience,
      ),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: "Fit", style: TextStyle(color: Colors.black)),
              TextSpan(
                text: "hub",
                style: TextStyle(color: Color.fromARGB(255, 127, 0, 255)),
              ),
            ],
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.listCheck),
            label: 'Routine',
          ),
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.dumbbell),
            label: 'Workouts',
          ),
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.chartLine),
            label: 'Progress',
          ),
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.user),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
