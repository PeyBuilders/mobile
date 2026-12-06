import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Lee en voz alta (TalkBack, VoiceOver, lector web) cada mensaje de [messages].
class AppAnnouncer extends StatefulWidget {
  const AppAnnouncer({super.key, required this.messages, required this.child});

  final Stream<String> messages;
  final Widget child;

  @override
  State<AppAnnouncer> createState() => _AppAnnouncerState();
}

class _AppAnnouncerState extends State<AppAnnouncer> {
  StreamSubscription<String>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.messages.listen(_announce);
  }

  @override
  void didUpdateWidget(AppAnnouncer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.messages != widget.messages) {
      _subscription?.cancel();
      _subscription = widget.messages.listen(_announce);
    }
  }

  void _announce(String message) {
    if (!mounted) return;
    SemanticsService.sendAnnouncement(View.of(context), message, Directionality.of(context));
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
