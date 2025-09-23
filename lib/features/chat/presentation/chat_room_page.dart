import 'package:flutter/material.dart';

class ChatRoomPage extends StatelessWidget {
  final String roomId;
  const ChatRoomPage({super.key, required this.roomId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(pinned: true, title: Text(': $roomId')),
          SliverFillRemaining(
            hasScrollBody: true,
            child: Column(
              children: [
                const Expanded(
                  child: Center(child: Text('Messages appear here')),
                ),
                SafeArea(
                  child: Row(
                    children: [
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(8),
                          child: TextField(
                            decoration: InputDecoration(hintText: 'Type...'),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
