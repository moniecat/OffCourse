import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/best_score.dart';

/// The only writer to the `bestScores` collection.
///
/// Each student has exactly one record per module, stored under the
/// deterministic ID `{uid}_{moduleId}` (see SDD Chapter 5.3).
class ResultService {
  static final _db = FirebaseFirestore.instance;

  static String docId(String uid, String moduleId) => '${uid}_$moduleId';

  /// Records a completed attempt.
  /// Always increments `attemptCount`; replaces the score only when the new
  /// score is higher, or equal and faster (BR-12, BR-13).
  static Future<void> saveResult({
    required String courseId,
    required String moduleId,
    required int score,
    required int total,
    int elapsedSeconds = 0,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final ref = _db.collection('bestScores').doc(docId(uid, moduleId));
    final now = Timestamp.fromDate(DateTime.now());
    final snap = await ref.get();

    if (!snap.exists) {
      // Fold in any legacy auto-ID records written by older builds.
      final legacy = await _db
          .collection('bestScores')
          .where('userId', isEqualTo: uid)
          .where('moduleId', isEqualTo: moduleId)
          .get();

      var bestScore = score;
      var bestTotal = total;
      var bestTime = elapsedSeconds;
      var attempts = 1;
      final batch = _db.batch();

      for (final doc in legacy.docs) {
        final d = doc.data();
        final s = d['score'] as int? ?? 0;
        final t = d['elapsedSeconds'] as int? ?? 0;
        attempts += d['attemptCount'] as int? ?? 1;
        if (s > bestScore || (s == bestScore && t < bestTime)) {
          bestScore = s;
          bestTotal = d['total'] as int? ?? total;
          bestTime = t;
        }
        batch.delete(doc.reference);
      }

      batch.set(ref, {
        'userId': uid,
        'courseId': courseId,
        'moduleId': moduleId,
        'score': bestScore,
        'total': bestTotal,
        'elapsedSeconds': bestTime,
        'attemptCount': attempts,
        'updatedAt': now,
      });
      await batch.commit();
      return;
    }

    final data = snap.data()!;
    final existingScore = data['score'] as int? ?? 0;
    final existingTime = data['elapsedSeconds'] as int? ?? 0;
    final better = score > existingScore ||
        (score == existingScore && elapsedSeconds < existingTime);

    await ref.update({
      'attemptCount': FieldValue.increment(1),
      'updatedAt': now,
      if (better) 'score': score,
      if (better) 'total': total,
      if (better) 'elapsedSeconds': elapsedSeconds,
    });
  }

  /// Returns the best score record for a user + module, or null if none exists.
  static Future<BestScoreModel?> getBestScore({
    required String userId,
    required String moduleId,
  }) async {
    final doc =
        await _db.collection('bestScores').doc(docId(userId, moduleId)).get();
    if (doc.exists) return BestScoreModel.fromMap(doc.id, doc.data()!);

    // Legacy record not yet migrated.
    final snap = await _db
        .collection('bestScores')
        .where('userId', isEqualTo: userId)
        .where('moduleId', isEqualTo: moduleId)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return BestScoreModel.fromMap(snap.docs.first.id, snap.docs.first.data());
  }

  /// Deletes every score belonging to a user (account deletion, G3).
  static Future<void> deleteAllForUser(String uid) async {
    final snap = await _db
        .collection('bestScores')
        .where('userId', isEqualTo: uid)
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
