import 'package:flutter/material.dart';

class MarketoApp extends StatelessWidget {
  const MarketoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Marketo',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(child: Text('Marketo')),
      ),
    );
  }
}
