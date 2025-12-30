import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';
import 'services/firestore_service.dart';

class DumbbellstandingtricepsPage extends StatefulWidget {
  const DumbbellstandingtricepsPage({super.key});

  @override
  State<DumbbellstandingtricepsPage> createState() => _DumbbellstandingtricepsPageState();
}

class _DumbbellstandingtricepsPageState extends State<DumbbellstandingtricepsPage> {
  final List<TextEditingController> repsControllers =
      List.generate(6, (index) => TextEditingController());
  final List<TextEditingController> kgControllers =
      List.generate(6, (index) => TextEditingController());

  late VideoPlayerController _videoController;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset('assets/dumbleStanding_triceps.mp4')
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _videoController.dispose();
    for (var controller in repsControllers) {
      controller.dispose();
    }
    for (var controller in kgControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveWorkout() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final Map<String, Map<String, dynamic>> setsData = {};

    for (int i = 0; i < 6; i++) {
      final reps = repsControllers[i].text.trim();
      final kg = kgControllers[i].text.trim();

      if (reps.isEmpty || kg.isEmpty) {
        if (i < 4) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Set ${i + 1} is required')),
          );
          return;
        } else {
          continue;
        }
      }

      setsData['set${i + 1}'] = {
        'reps': int.tryParse(reps) ?? 0,
        'kg': double.tryParse(kg) ?? 0,
      };
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('day1Workouts')
          .doc('DUMBBELL STANDING TRICEPS EXTENSION')
          .set({'sets': setsData});

       
      await FirestoreService.updateDaySummary(
        userId: uid,
        dayDocId: 'day1',
        workoutName: 'DUMBBELL STANDING TRICEPS EXTENSION',
        setsData: setsData,
      );

       
      final progressEntryRef = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('progress')
          .doc('day1')
          .collection('entries')
          .doc();  

      await progressEntryRef.set({
        'timestamp': FieldValue.serverTimestamp(),
        'workoutName': 'DUMBBELL STANDING TRICEPS EXTENSION',
        'sets': setsData,
      });

      Navigator.pop(context);  

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saved successfully!")),
      );
    } catch (e) {
      Navigator.pop(context);  

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving workout: $e")),
      );
    }
  }

   Widget _buildSetInput(int setIndex) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Set ${setIndex + 1}",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            )),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: repsControllers[setIndex],
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Reps',
                  labelStyle: TextStyle(color: Colors.grey),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: kgControllers[setIndex],
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'KG',
                  labelStyle: TextStyle(color: Colors.grey),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }


  Widget _buildVideoPlayer() {
    return _videoController.value.isInitialized
        ? SizedBox(
            height: 250,
            width: 250,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _videoController.value.size.width,
                      height: _videoController.value.size.height,
                      child: VideoPlayer(_videoController),
                    ),
                  ),
                  VideoProgressIndicator(
                    _videoController,
                    allowScrubbing: true,
                    colors: VideoProgressColors(
                      backgroundColor: Colors.grey,
                      playedColor: Colors.blue,
                      bufferedColor: Colors.white30,
                    ),
                  ),
                  Center(
                    child: IconButton(
                      icon: Icon(
                        _videoController.value.isPlaying
                            ? Icons.pause_circle
                            : Icons.play_circle,
                        color: Colors.white,
                        size: 50,
                      ),
                      onPressed: () {
                        setState(() {
                          _videoController.value.isPlaying
                              ? _videoController.pause()
                              : _videoController.play();
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          )
        : Container(
            height: 250,
            width: 250,
            color: Colors.grey.shade800,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(color: Colors.white),
          );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("DUMBBELL STANDING TRICEPS EXTENSION",
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            _buildVideoPlayer(),
            const SizedBox(height: 20),
            const Text(
              "Enter your set details:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10),
            for (int i = 0; i < 6; i++) _buildSetInput(i),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _saveWorkout,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text("Done"),
            ),
            const SizedBox(height: 30),
            const Text(
              "Advice",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 8),
            const Text(
              "KEEP YOUR FEET PLANTED ON THE FLOOR AND DRIVE THROUGH YOUR HEELS TO HELP STABILIZE AND INCREASE POWER.",
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}