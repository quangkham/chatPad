import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => context.push('/room/general'),
          child: const Text('Go to Chat room'),
        ),
      ),
    );
  }
}
