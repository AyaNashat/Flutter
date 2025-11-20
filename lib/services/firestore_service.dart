import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;


  Stream<List<Post>> streamPosts() {
    return _db
        .collection('posts')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((query) =>
        query.docs.map((doc) => Post.fromDocument(doc)).toList());
  }


  Stream<List<Comment>> streamComments(String postId) {
    return _db
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((query) =>
        query.docs.map((doc) => Comment.fromDocument(doc)).toList());
  }


  Future<void> addComment(String postId, String commentText, String userId) async {
    final commentRef = _db
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .doc();
    await commentRef.set({
      'text': commentText,
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }


  Future<void> addPost(String title, String body, String authorId) async {
    final postRef = _db.collection('posts').doc();
    await postRef.set({
      'title': title,
      'body': body,
      'authorId': authorId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
