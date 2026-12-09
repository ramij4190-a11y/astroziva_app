import 'package:flutter/material.dart';

class AstrologersScreen extends StatelessWidget {
  const AstrologersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verified Astrologers')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Live Astrologer Directory (Chat & Call) connected to AstroZiva MySQL API.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Color(0xFF475569)),
          ),
        ),
      ),
    );
  }
}
