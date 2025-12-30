import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static Future<void> updateDaySummary({
    required String userId,
    required String dayDocId,
    required String workoutName,
    required Map<String, Map<String, dynamic>> setsData,
  }) async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('progress_summary')
        .doc(dayDocId);

    await docRef.set({
      'date': FieldValue.serverTimestamp(),
      'workouts': {
        workoutName: {
          'sets': setsData,
        },
      },
    }, SetOptions(merge: true));
  }
}
