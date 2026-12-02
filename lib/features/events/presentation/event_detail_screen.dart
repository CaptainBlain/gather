import 'package:flutter/material.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({required this.eventId, this.heroTag, super.key});

  final String eventId;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(eventId)));
  }
}
