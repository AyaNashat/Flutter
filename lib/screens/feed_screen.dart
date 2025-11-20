import 'package:firestorepost/screens/login_screen.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/post_model.dart';
import 'package:firestorepost/screens/post_detail_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';


class FeedScreen extends StatelessWidget {
  final FirestoreService _fs = FirestoreService();

  final Color primaryPurple = Color(0xFF6A1B9A);
  final Color lightPurple = Color(0xFFF3E5F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightPurple,

      appBar: AppBar(
        backgroundColor: primaryPurple,
        elevation: 0,
        title: Text(
          'Community Feed',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,

        actions: [
          IconButton(
            icon: Icon(Icons.logout, size: 28, color: Colors.white),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => LoginScreen()),
              );
            },
          ),
        ],
      ),

      body: StreamBuilder<List<Post>>(
        stream: _fs.streamPosts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: primaryPurple));
          }

          if (snapshot.hasError) {
            return Center(child: Text("there is a wrong during loading posts"));
          }

          final posts = snapshot.data;

          if (posts == null || posts.isEmpty) {
            return Center(
              child: Text(
                'there is no posts till now',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: posts.length,
            itemBuilder: (context, i) {
              final post = posts[i];
              return _buildPostCard(context, post);
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryPurple,
        child: Icon(Icons.add, size: 28),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => AddPostDialog(fs: _fs),
          );
        },
      ),
    );
  }

  Widget _buildPostCard(BuildContext context, Post post) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PostDetailScreen(post: post)),
        );
      },

      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black26.withOpacity(0.05),
              blurRadius: 6,
              offset: Offset(0, 3),
            )
          ],
          border: Border.all(color: Colors.purple.shade100),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              post.title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4A148C),
              ),
            ),
            SizedBox(height: 6),

            Text(
              post.body,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade700,
                height: 1.3,
              ),
            ),

            SizedBox(height: 10),
            Divider(color: Colors.purple.shade100),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ],
            )
          ],
        ),
      ),
    );
  }
}


class AddPostDialog extends StatefulWidget {
  final FirestoreService fs;
  AddPostDialog({required this.fs});

  @override
  State<AddPostDialog> createState() => _AddPostDialogState();
}

class _AddPostDialogState extends State<AddPostDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  final Color primaryPurple = Color(0xFF6A1B9A);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'Add New Post',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: primaryPurple,
        ),
      ),

      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Title',
                labelStyle: TextStyle(color: primaryPurple),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: primaryPurple),
                ),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),

            TextField(
              controller: _bodyController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Body',
                labelStyle: TextStyle(color: primaryPurple),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: primaryPurple),
                ),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
        ),

        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: primaryPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              )
          ),
          onPressed: () async {
            final title = _titleController.text.trim();
            final body = _bodyController.text.trim();

            if (title.isNotEmpty && body.isNotEmpty) {
              final userId = FirebaseAuth.instance.currentUser!.uid;
              await widget.fs.addPost(title, body, userId);
              Navigator.pop(context);
            }
          },
          child: Text('Add'),
        ),
      ],
    );
  }
}
