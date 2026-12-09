
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'complaint_model.dart';

class ComplaintService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> submitComplaint({
  required String title,
  required String category,
  required String location,
  required String description,
  required bool isAnonymous,
}) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login before submitting a complaint.');
    }

    if (title.trim().isEmpty ||
    category.trim().isEmpty ||
    location.trim().isEmpty ||
    description.trim().isEmpty) {
  throw Exception('Please fill in all required fields.');
}

    // Generate a unique Firestore document ID.
    final docRef = _firestore.collection('complaints').doc();

    final complaintId = 'CC-${docRef.id.toUpperCase()}';

    // Create the complaint model.
    final complaint = ComplaintModel(
  complaintId: complaintId,
  title: title.trim(),
  category: category.trim(),
  location: location.trim(),
  description: description.trim(),
  isAnonymous: isAnonymous,
  submittedByUid: user.uid,
);

    // Save the complaint in Firestore.
    await docRef.set(complaint.toMap());

    return complaintId;
  }
}
