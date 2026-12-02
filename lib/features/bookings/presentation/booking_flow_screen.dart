import 'package:flutter/material.dart';

class BookingFlowScreen extends StatelessWidget {
  const BookingFlowScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Book a place')));
  }
}
