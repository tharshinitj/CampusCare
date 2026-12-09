import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  final FirebaseFirestore db =
      FirebaseFirestore.instance;

  // Check Firestore connection
  Future<bool> checkConnection() async {
    try {
      await db.collection('connection_test').limit(1).get();

      debugPrint('Firestore connection successful!');

      return true;
    } catch (e) {
      debugPrint('Firestore connection failed: $e');

      return false;
    }
  }
}
