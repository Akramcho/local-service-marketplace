import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PasswordResetPage extends StatefulWidget {
  const PasswordResetPage({super.key});

  @override
  State<PasswordResetPage> createState() => _PasswordResetPageState();
}

class _PasswordResetPageState extends State<PasswordResetPage> {
  final _emailController = TextEditingController();

  @override
  void dispose(){
    _emailController.dispose();
    super.dispose();
  }
  Future passwordReset()async{
    try{
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _emailController.text.trim());
      showDialog(context: context,
        builder: (context){
          return AlertDialog(
            content:Text('Password reset link sent ! Check your email') ,
          );
        },);
    } on FirebaseAuthException catch (e) {
      print(e);
      showDialog(context: context,
          builder: (context){
        return AlertDialog(
          content:Text(e.message.toString()) ,
        );
          },);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        backgroundColor: Color(0XFF101218),
        title: Text("Reset password" , style: TextStyle(color: Colors.white),),
      ),
      backgroundColor: Color (0xFF212432) ,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("- Enter your email address -", style: TextStyle(color: Colors.white,fontSize: 16.0,),),
          SizedBox(height: 15.0),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 25.0),
            child: Container(
              child: Padding(
                padding: const EdgeInsets.only(left: 0.0),
                child: TextField(
                  controller: _emailController,

                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.fromLTRB(20, 16, 20, 16),
                    filled: true,  // Important for background color
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(21.0)),
                      borderSide: BorderSide(color: Colors.transparent),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(21.0)),
                      borderSide: BorderSide(color: Color(0xFF8EBBFF), width: 2.0),
                    ),
                    border: InputBorder.none,
                    hintText: 'Email',

                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 15.0),


            MaterialButton(onPressed: passwordReset,
              child: Text('Send Email ' , style: TextStyle(fontWeight: FontWeight.bold,fontSize: 15.0,),),
              color:  Color(0xFF6DFFC5),

            ),
        ],
      ),
      
    );
  }
}
