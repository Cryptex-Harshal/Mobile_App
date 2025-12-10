import 'package:flutter/material.dart';
import '../models/home_response.dart';

class ParticipantProfilePage extends StatelessWidget {
  final Participant participant;

  const ParticipantProfilePage({super.key, required this.participant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Participant Profile"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile image
            CircleAvatar(
              radius: 50,
              backgroundImage: participant.profileUrl != null
                  ? NetworkImage(participant.profileUrl!)
                  : null,
              child: participant.profileUrl == null
                  ? const Icon(Icons.person, size: 50)
                  : null,
            ),
            const SizedBox(height: 20),
            // First Name
            Text(
              " ${participant.partUsername}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
            ),
          )          
        ],
        ),
      ),
    );
  }
}
