import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChatMessages extends StatelessWidget {
  const ChatMessages({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('chat')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (ctx, chatSnapshots) {
        if (chatSnapshots.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (chatSnapshots.hasError) {
          return const Center(child: Text('Something went wrong.'));
        }

        final chatDocs = chatSnapshots.data?.docs ?? [];

        if (chatDocs.isEmpty) {
          return const Center(child: Text('No messages found.'));
        }

        return ListView.builder(
          reverse: true,
          itemCount: chatDocs.length,
          itemBuilder: (ctx, index) {
            final message = chatDocs[index].data();
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: NetworkImage(message['userImage']),
              ),
              title: Text(message['username']),
              subtitle: Text(message['text']),
            );
          },
        );
      },
    );
  }
}
