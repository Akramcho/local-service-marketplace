import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:servicespot/pages/lead_page.dart';
import 'package:servicespot/pages/services_page.dart';
import 'package:servicespot/pages/page_controller.dart';

import '../pages/Home_Page.dart';
import '../pages/Login_Page.dart';
import '../pages/profile_page.dart';
import 'auth_page.dart';

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context , snapshot){
          if (snapshot.hasData){
            return LeadPage();
             //return HomePage();
          }else{
            return AuthPage();
          }
        }
      ),
    );
  }
}
