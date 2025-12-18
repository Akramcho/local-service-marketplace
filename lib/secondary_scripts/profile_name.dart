

import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/material.dart';

import 'package:servicespot/main.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class ProfileName extends StatefulWidget {
  const ProfileName({super.key});

  @override
  State<ProfileName> createState() => _ProfilePictureState();
}

class _ProfilePictureState extends State<ProfileName> {

  @override
  void initState(){
    super.initState();
   // initialize username
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      ''
    );
  }


}
