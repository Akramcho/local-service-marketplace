import 'package:flutter/material.dart';
import 'package:servicespot/pages/lead_page.dart';

class PageTabController extends StatefulWidget {
  const PageTabController({super.key});

  @override
  State<PageTabController> createState() => _PageTabControllerState();
}

class _PageTabControllerState extends State<PageTabController> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // 👈 This hides the debug banner globally
      title: 'Service Spot',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: LeadPage(), // 👈 Your custom page
    );
  }
}
