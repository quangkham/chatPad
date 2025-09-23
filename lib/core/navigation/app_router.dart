import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:chatpad/features/notes/presentation/note_pages.dart';
import 'package:chatpad/features/chat/presentation/chat_room_page.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const NotesPage()),
    GoRoute(path: '/room/:id', builder: (_, s) => ChatRoomPage(roomId: s.pathParameters['id']!)),
  ],
);
