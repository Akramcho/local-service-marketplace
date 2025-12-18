import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class GetOfferSlots extends StatefulWidget {
  const GetOfferSlots({super.key});

  @override
  State<GetOfferSlots> createState() => _GetOfferSlotsState();
}

class _GetOfferSlotsState extends State<GetOfferSlots> {
  final CollectionReference users = FirebaseFirestore.instance.collection('users');
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(stream: users.snapshots(), builder: (context , AsyncSnapshot<QuerySnapshot> streamSnapshot){
        if(streamSnapshot.hasData){
          return ListView.builder(
              itemCount: streamSnapshot.data!.docs.length,
              itemBuilder: (context,index){
                final DocumentSnapshot documentSnapshot = streamSnapshot.data!.docs[index];
                //return Material(/*child: ListView(title : Text(documentSnapshot[name]),),*/);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                    });
                  },
                  child: Padding(
                    padding:  EdgeInsets.all(15.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 300.0,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(27.0)),
                          border: Border(
                            left: BorderSide(color: Color(0xFF8EBBFF), width: 1.0,),
                            right: BorderSide(color: Color(0xFF8EBBFF), width: 1.5),
                            /*color: Color(0xFF848588),
                  width: 1.0,*/
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(2,0,0,0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 40),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20,0,0,0),
                                child: Text('unsername',
                                  style: TextStyle(
                                    //color: Color(0xFF212432),
                                    color:  Color(0xFF6DFFC5),
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              /* Padding(
                              padding: const EdgeInsets.fromLTRB(20,0,0,0),
                              child: Text('unsername',
                                style: TextStyle(
                                  //color: Color(0xFF212432),
                                  color:  Color(0xFF6DFFC5),
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),*/
                            ],
                          ),
                        ),

                      ),
                    ),
                  ),

                );
              });
        }
        return const Center(child: CircularProgressIndicator(),);
      }),
    );
  }
}