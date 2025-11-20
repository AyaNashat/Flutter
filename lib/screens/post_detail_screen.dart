import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';

class PostDetailScreen extends StatefulWidget {
  final Post post;

  PostDetailScreen({required this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final FirestoreService _fs = FirestoreService();
  final AuthService _auth = AuthService();
  final TextEditingController _commentController = TextEditingController();

  final Color primaryPurple = Color(0xFF6A1B9A);
  final Color lightPurple = Color(0xFFF3E5F5);

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final userId = user?.uid;

    return Scaffold(
      backgroundColor: lightPurple,

      appBar: AppBar(
        backgroundColor: primaryPurple,
        elevation: 0,
        title: Text(
          widget.post.title,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: Column(
        children: [
          SizedBox(height: 8),

          _buildPostHeader(),

          Expanded(
            child: StreamBuilder<List<Comment>>(
              stream: _fs.streamComments(widget.post.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: primaryPurple));
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Some thing happen during loading'));
                }

                final comments = snapshot.data;
                if (comments == null || comments.isEmpty) {
                  return Center(
                    child: Text(
                      'there is no comment',
                      style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: comments.length,
                  itemBuilder: (context, i) {
                    return _buildCommentCard(comments[i]);
                  },
                );
              },
            ),
          ),

          _buildCommentInput(userId),
        ],
      ),
    );
  }

  Widget _buildPostHeader() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.purple.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.post.title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: primaryPurple,
            ),
          ),
          SizedBox(height: 10),
          Text(
            widget.post.body,
            style: TextStyle(fontSize: 16, height: 1.4, color: Colors.grey[800]),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentCard(Comment comment) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.purple.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: primaryPurple,
            child: Icon(Icons.person, color: Colors.white),
          ),
          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'User: ${comment.userId}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  comment.text,
                  style:
                  TextStyle(fontSize: 15, color: Colors.grey[900], height: 1.3),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCommentInput(String? userId) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.purple.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: lightPurple,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: primaryPurple.withOpacity(0.4)),
              ),
              child: TextField(
                controller: _commentController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Add comment....',
                ),
              ),
            ),
          ),
          SizedBox(width: 8),
          CircleAvatar(
            radius: 24,
            backgroundColor: primaryPurple,
            child: IconButton(
              icon: Icon(Icons.send, color: Colors.white),
              onPressed: () async {
                final text = _commentController.text.trim();
                if (text.isEmpty || userId == null) return;

                await _fs.addComment(widget.post.id, text, userId);
                _commentController.clear();
              },
            ),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
}
