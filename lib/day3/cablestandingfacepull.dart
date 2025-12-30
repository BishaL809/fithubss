import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';

class  CablestandingfacepullropePage extends StatefulWidget {
  const  CablestandingfacepullropePage({super.key});

  @override
  State<CablestandingfacepullropePage> createState() => _CablestandingfacepullropePageState();
}

class _CablestandingfacepullropePageState extends State<CablestandingfacepullropePage> {
  final List<TextEditingController> repsControllers =
      List.generate(6, (index) => TextEditingController());
  final List<TextEditingController> kgControllers =
      List.generate(6, (index) => TextEditingController());

  late VideoPlayerController _videoController;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset('')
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

    final Map<String, dynamic> setsData = {};

    for (int i = 0; i < 6; i++) {
      final reps = repsControllers[i].text.trim();
      final kg = kgControllers[i].text.trim();

      if (reps.isEmpty || kg.isEmpty) {
        if (i < 4) {
          // First 4 sets are required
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

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('day3Workouts')
        .doc('CABLE STANDING FACE PULL(Rope)')
        .set({'sets': setsData});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Saved successfully!")),
    );
  }

  Widget _buildSetInput(int setIndex) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Set ${setIndex + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: repsControllers[setIndex],
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Reps'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: kgControllers[setIndex],
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'KG'),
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
                VideoProgressIndicator(_videoController, allowScrubbing: true),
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
          color: Colors.grey.shade300,
          alignment: Alignment.center,
          child: const CircularProgressIndicator(),
        );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CABLE STANDING FACE PULL(Rope)", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            _buildVideoPlayer(),
            const SizedBox(height: 20),
            const Text("Enter your set details:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            for (int i = 0; i < 6; i++) _buildSetInput(i),
            ElevatedButton(
              onPressed: _saveWorkout,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text("Done"),
            ),
            const SizedBox(height: 30),
            const Text("Advice", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              "KEEP YOUR FEET PLANTED ON THE FLOOR AND DRIVE THROUGH YOUR HEELS TO HELP STABILIZE AND INCREASE POWER.",
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
