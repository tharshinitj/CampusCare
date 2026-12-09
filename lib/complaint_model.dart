
import 'package:cloud_firestore/cloud_firestore.dart';

class ComplaintModel {
  final String complaintId;
  final String title;
  final String category;
  final String location;
  final String description;
  final bool isAnonymous;
  final String submittedByUid;
  final String status;

  ComplaintModel({
    required this.complaintId,
      required this.title,
    required this.category,
    required this.location,
    required this.description,
    required this.isAnonymous,
    required this.submittedByUid,
    this.status = 'Pending',
  });

  // Convert complaint details into Firestore data.
  Map<String, dynamic> toMap() {
    return {
      'complaintId': complaintId,
      'title': title,
      'category': category,
      'location': location,
      'description': description,
      'isAnonymous': isAnonymous,
      'submittedByUid': submittedByUid,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
