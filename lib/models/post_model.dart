import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  final String id;
  final String title;
  final String body;
  final String authorId;
  final Timestamp timestamp;

  Post({
    required this.id,
    required this.title,
    required this.body,
    required this.authorId,
    required this.timestamp,
  });

  factory Post.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Post(
      id: doc.id,
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      authorId: data['authorId'] ?? '',
      timestamp: data['timestamp'] ?? Timestamp.now(),
    );
  }
}
