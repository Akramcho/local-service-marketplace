import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../links/facebook_link_validator.dart';
import '../links/facebook_validation.dart';
import '../secondary_scripts/my_services_slots.dart';
import '../secondary_scripts/profile_picture.dart';
import '../secondary_scripts/profile_name.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
//import ''

Future<void> main ()async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const FavoritesPage());

}

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> with WidgetsBindingObserver {

  final _formKey = GlobalKey<FormState>();
  String? _facebookLink;
  final userId = FirebaseAuth.instance.currentUser!.uid;
  //final CollectionReference serviceslot = FirebaseFirestore.instance.collection('ServiceSlots');
  final CollectionReference favorites = FirebaseFirestore.instance.collection('favorites');

  final CollectionReference favorite_offers = FirebaseFirestore.instance.collection('favoriteOffers');

  // final favoriteOffers = FirebaseFirestore.instance.collection('favorites')
  //     .where('Slot_Type', isEqualTo: 'offer');

  final user = FirebaseAuth.instance.currentUser!;
  final double coverHeight = 280;
  bool showOverlay = false;
  bool showLinkInputOverlay = true;
  bool highlightServices = true;
  bool highlightOffers = false;
  bool isMySavedOffersPressed = false;
  bool isMySavedServicesPressed = true;
  List<String> professionList = [];
  List<String> cityList = [];
  Set<String> favoriteSlotIds = {};
  String? selectedProfession;
  String? selectedCity;
  bool isServiceSlotAvailable = true;
  bool isAvailable = true;
  String available = 'Available';
  String  occupied = 'Occupied';
  bool isFavorited=false;

  late final _professionController = TextEditingController();
  final _usernameController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  final _phonenumberController = TextEditingController();
  final _secondarynumberController = TextEditingController();
  final _facebookLinkController = TextEditingController();
//  final _emailController = TextEditingController();

  @override
  void dispose(){
    _usernameController.dispose();
    _professionController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _phonenumberController.dispose();
    _secondarynumberController.dispose();
    // _emailController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  FocusNode _focusNode = FocusNode();
  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    super.initState();
    fetchProfessions();
    fetchLists();
    fetchFavorites();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    });
  }
  @override
  void didChangeMetrics() {
    final bottomInset = WidgetsBinding.instance.window.viewInsets.bottom;
    if (bottomInset == 0) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  void fetchProfessions() async {
    try {
      final doc = await FirebaseFirestore.instance.collection('list_of_professions').doc('soIIqyL99nOh7ndA1zvA').get();
      final data = doc.data();
      if (data != null && data['profession'] is List) {
        setState(() {
          professionList = List<String>.from(data['profession']);
        });
      }
    } catch (e) {
      print('Error fetching professions: $e');
    }
  }

  void fetchLists() async {
    try {
      final doc = await FirebaseFirestore.instance.collection('list_of_cities').doc('wzJScIZcFWM1D5IUjdJO').get();
      final data = doc.data();
      if (data != null && data['city'] is List) {
        setState(() {
          cityList = List<String>.from(data['city']);
        });
      }
    } catch (e) {
      print('Error fetching professions: $e');
    }
  }
  Future<void> fetchFavorites() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await FirebaseFirestore.instance
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .get();

    favoriteSlotIds = snapshot.docs.map((doc) => doc['slotId'].toString()).toSet();
    setState(() {}); // Rebuild UI when favorites are loaded
  }


  @override
//final CollectionReference serviceslot = FirebaseFirestore.instance.collection('ServiceSlots');
  Future<Map<String, dynamic>> getMyServiceSlots(String email) async {
    return FirebaseFirestore.instance
        .collection('ServiceSlots')
        .where(
      'email',
      isEqualTo: email,
    )
        .get()
        .then((snapshot) => snapshot.docs.single.data())
        .catchError(
          (e) {
        if (e.message == 'No element') {
          print("Couldn't find User for Mobile Number $email");
        } else if (e.message == 'Too many elements') {
          print("Found duplicate Users for Mobile Number $email");
        }
        return null;
      },
      test: (e) => e is StateError,
    );
  }
  //ServiceSlots
  Future  addService(String username,String profession,String city,String address ,String phoneNumber, String user_email,bool availability) async{
    /*await FirebaseFirestore.instance.collection('users').add({
    'username':username ,
    'profession':profession,
    'city':city,
    'address' : address,
    'phone number':phoneNumber,
  });*/
    await FirebaseFirestore.instance.collection('ServiceSlots').add({
      'username':username ,
      'profession':profession,
      'city':city,
      'address' : address,
      'phone number':phoneNumber,
      'email' : user_email,
      'availability' : availability,
    });
  }
  Future  addToFav(String username ,String docId,String profession,String city,String address ,String phoneNumber, String current_user_email) async{

    await FirebaseFirestore.instance.collection('favorites').add({
      'username':username ,
      'profession':profession,
      'city':city,
      'address' : address,
      'phone number':phoneNumber,
      'email' : current_user_email,

    });
  }


  @override
  Widget build(BuildContext context) {

    final mediaQuery = MediaQuery.of(context);
    FocusNode myFocusNode = new FocusNode();
    bool _isDropdownOpen = false;

    return Scaffold(
      backgroundColor: const Color(0xFF212432),
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF212432),
              Color(0xFF0B0C11)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack( // ADDED: Wrap body with Stack
          children: [
            Column(
              children: [
                Column(
                  children: [
                    Stack(
                      children: [
                        Container(//slots background
                          height: mediaQuery.size.height * .82,

                          //padding: EdgeInsets.fromLTRB(0,0,0,15),
                          //margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color:  Color(0xFF0B0C11),
                            border: Border(
                              // top: BorderSide(color: Color(0xFF848588), width: 1.0),
                            ),
                            borderRadius: BorderRadius.only(
                              // topLeft: Radius.circular(21),
                              // topRight: Radius.circular(21),
                              // bottomRight: Radius.circular(21),
                              // bottomLeft: Radius.circular(21),
                            ),
                          ),
                        ),
                        //services/offers buttons
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded( // Makes each button take equal available space
                                child: _buildMySavedServicessButton('Saved Offers'),

                              ),
                              SizedBox(width: 3), // Small gap between buttons
                              Expanded(
                                child: _buildMySavedOffersButton('Saved Services'),
                              ),
                            ],
                          ),
                          /*child: Row(
                            //alignment: WrapAlignment.center,
                            //spacing: 2,
                           // runSpacing: 10.0,
                            children: [//slots here
                              _buildServicesButton('My Services'),
                              //Padding(padding: EdgeInsets.only(right: 3)),
                              _buildOffersButton('My Offers'),
                              *//* if(isServiceSlotAvailable)
                                _buildServiceSlot('hello'),
                              _buildServiceSlot('hello'),*//*
                            ],
                          ),*/
                        ),

                        //SizedBox(height: 10),
                        Positioned.fill(
                          top: mediaQuery.size.height * 0.062,
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Column(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  physics: BouncingScrollPhysics(),
                                  child: Column(
                                    children: [
                                      isMySavedOffersPressed ? _buildMyFavoriteServicesSlot() : _buildMyFavoriteOfferSlot(),
                                      // isMySavedOffersPressed ? _buildMyFavoriteServicesSlot() : _buildMyFavoriteServicesSlot(),
                                      // if (isMySavedOffersPressed)
                                      //   isMySavedServicesPressed ?
                                      //   _buildMyFavoriteServicesSlot():_buildMyFavoriteOfferSlot(),
                                      //   _buildMyFavoriteServicesSlot():_buildMyFavoriteServicesSlot(),




                                      SizedBox(height: 150), // Your extra space
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ],
            ),

            // ------------------------------------Service fill form - start

          ],
        ),
      ),
    );
  }
  //------------------------------------favorites widgets//*--------------------------------------------------------------------
  //service favorites
  Widget _buildMyFavoriteServicesSlot() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * .83,
      child: StreamBuilder(
        stream: favorites.where('email', isEqualTo: user.email.toString())
            .where('Slot_Type', isEqualTo:'service')
            .snapshots(),

        builder: (context, AsyncSnapshot<QuerySnapshot> streamSnapshot) {
          if (streamSnapshot.hasData) {
            return FutureBuilder(
              future: Future.delayed(Duration(milliseconds: 200)), // ⏱ 1 second delay
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator()); // Show loading spinner during delay
                }
                //---------------------filtering favorties slots -start
                return FutureBuilder<List<DocumentSnapshot>>(
                    future: _filterFavorites(streamSnapshot.data!.docs),
                    builder: (context, filteredSnapshot) {
                      if (filteredSnapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }

                      if (!filteredSnapshot.hasData || filteredSnapshot.data!.isEmpty) {
                        return Center(child: Text(
                          'Empty',
                          style: TextStyle(
                              color: Color(0x6CFFFFFF),
                              fontSize: 20.0),
                        ));
                      }
                      final validFavorites = filteredSnapshot.data!;

                      //-------------------------------------filtering end

                      return ListView.builder(
                        //itemCount: validFavorites.length,
                        itemCount: streamSnapshot.data!.docs.length + 1,
                        // Added +1 to itemCount for extra space
                        itemBuilder: (context, index) {
                          if (index == streamSnapshot.data!.docs.length) {
                            // This is the last item, add extra space
                            return SizedBox(height: 300.0);
                            //return Padding(padding: EdgeInsets.fromLTRB(0,0,0,200));


                          }

                          final DocumentSnapshot documentSnapshot = streamSnapshot
                              .data!.docs[index];
                          final doc = streamSnapshot.data!.docs[index];
                          /* if (){

                      }
*/

                          return GestureDetector(
                            onTap: () {
                            },
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(5, 10, 5, 5),
                              child: SizedBox(
                                width: double.infinity,
                                height: !doc['availability']? 320.0 : 300.0,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 0.0, vertical: 10.0),

                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(27.0)),
                                    color: Color(0xFF171923).withOpacity(.65),
                                    border: Border(
                                      left: BorderSide(
                                          color: Color(0xFF8EBBFF), width: 0.5),
                                      right: BorderSide(
                                          color: Color(0xFF8EBBFF), width: 0.5),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(2, 0, 0, 0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            print(
                                              int.tryParse(documentSnapshot['days_estimation'].toString()) ?? 0,
                                            );

                                          },

                                          child: Center(
                                            child: Container(
                                              width: 120,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                color: Color(0xB20B0C11),
                                                borderRadius: BorderRadius.circular(
                                                    15.0),
                                                border: Border(
                                                  left: BorderSide(
                                                      color: Color(0xFF8EBBFF),
                                                      width: 1.0),
                                                  right: BorderSide(
                                                      color: Color(0xFF8EBBFF),
                                                      width: 1.5),
                                                ),
                                              ),
                                              child: Center(
                                                child: doc['availability']
                                                    ? Text(
                                                  'Available',
                                                  style: TextStyle(
                                                      color: Color(0xFF6DFF88),
                                                      fontSize: 15.0),
                                                )
                                                    : Text(
                                                  'Occupied',
                                                  style: TextStyle(
                                                      color: Color(0xFFC3133C),
                                                      fontSize: 15.0),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        SizedBox(height: 20),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Row(
                                            children: [
                                              Text(
                                                'Username: ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                documentSnapshot['username'],
                                                style: TextStyle(
                                                    color: Color(0xFFEAEAEA),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Row(
                                            children: [
                                              Text(
                                                'Profession : ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                documentSnapshot['profession'],
                                                style: TextStyle(
                                                    color: Color(0xFFF79E1B),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Row(
                                            children: [
                                              Text(
                                                'City : ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                documentSnapshot['city'],
                                                style: TextStyle(
                                                    color: Color(0xFFEAEAEA),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 3),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Row(
                                            children: [
                                              Text(
                                                'Phone number : ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                documentSnapshot['phone number'],
                                                style: TextStyle(
                                                    color: Color(0xFFEAEAEA),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 3),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Column(
                                            children: [
                                              Text(
                                                'Address : ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Column(
                                            children: [
                                              Text(
                                                documentSnapshot['address'],
                                                textAlign: TextAlign.left,
                                                style: TextStyle(
                                                    color: Color(0xFFEAEAEA),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!doc['availability']) ...[
                                          Container(
                                            padding: EdgeInsets.fromLTRB(20,0,0,0), // Optional padding
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min, // ← This is the key line
                                              children: [
                                                Text(
                                                  'Available in ',
                                                  style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                _DaysCountdownText(
                                                  initialDays: int.tryParse(documentSnapshot['days_estimation'].toString()) ?? 0,
                                                ),
                                                Text(
                                                  ' days',
                                                  style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ]else ...[

                                        ],

                                        Padding(
                                          padding: EdgeInsets.fromLTRB(0, 0, 0, 20),

                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment
                                              .spaceEvenly,
                                          children: [
                                            GestureDetector(
                                              onTap: () {

                                              },

                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 0.0),

                                                child: Container(
                                                  //padding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                                                  width: 100,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: Color(0xFF373C53),
                                                    borderRadius: BorderRadius
                                                        .circular(30.0),
                                                  ),
                                                  child: Center(
                                                    child: Text('Images',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 13.0,
                                                        fontWeight: FontWeight
                                                            .bold,),),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                // final CurrentDoc = FirebaseFirestore
                                                //     .instance.collection(
                                                //     'favorites')
                                                //     .where('email', isEqualTo: user.email.toString())
                                                //     .doc(doc.id);
                                                //      CurrentDoc.delete();
                                                final CurrentDoc = FirebaseFirestore.instance
                                                    .collection('favorites')
                                                    .where('email', isEqualTo: user.email.toString()) // Filter by current user
                                                    .where(FieldPath.documentId, isEqualTo: doc.id) // Match the slot ID
                                                    .get().then((querySnapshot) {
                                                  for (var document in querySnapshot.docs) {
                                                    document.reference.delete(); // Deletes only the user's favorite slot
                                                  }

                                                }

                                                );
                                                //print(doc.id);
                                              },
                                              //   onTap: () async {
                                              //     var querySnapshot = await FirebaseFirestore.instance
                                              //         .collection('favorites')
                                              //         .where('email', isEqualTo: user.email.toString()) // Filter by current user's email
                                              //         .where(FieldPath.documentId, isEqualTo: doc.id) // Match the slot ID
                                              //         .get();
                                              //
                                              //     for (var document in querySnapshot.docs) {
                                              //       await document.reference.delete(); // Deletes the specific favorite slot for this user
                                              //     }
                                              //   },
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 0.0),

                                                child: Container(
                                                  //padding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                                                  width: 100,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: Color(0x373C53),
                                                    borderRadius: BorderRadius
                                                        .circular(30.0),
                                                    border: Border(
                                                      left: BorderSide(
                                                          color: Color(0xFFC3133C),
                                                          width: 1.0),
                                                      right: BorderSide(
                                                          color: Color(0xFFC3133C),
                                                          width: 1.5),
                                                      top: BorderSide(
                                                          color: Color(0xFFC3133C),
                                                          width: 1.0),
                                                      bottom: BorderSide(
                                                          color: Color(0xFFC3133C),
                                                          width: 1.5),
                                                    ),

                                                  ),
                                                  child: Center(
                                                    child: Text('Delete',
                                                      style: TextStyle(
                                                        color: Color(0xFFC3133C),
                                                        fontSize: 15.0,
                                                        fontWeight: FontWeight
                                                            .bold,),),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () {},
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 0.0),

                                                child: Container(
                                                  //padding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                                                  width: 100,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: Color(0xFF373C53),
                                                    borderRadius: BorderRadius
                                                        .circular(30.0),
                                                  ),
                                                  child: Center(
                                                    child: Text('Links',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 13.0,
                                                        fontWeight: FontWeight
                                                            .bold,),),
                                                  ),
                                                ),
                                              ),
                                            ),

                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
  //offers favorites
  // _filterFavoriteOffers
  // _buildMyFavoriteOfferSlot()
  Widget _buildMyFavoriteOfferSlot() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * .83,
      child: StreamBuilder(
        stream: favorites.where('email', isEqualTo: user.email.toString())
            .where('Slot_Type', isEqualTo:'offer')
            .snapshots(),

        builder: (context, AsyncSnapshot<QuerySnapshot> streamSnapshot) {
          if (streamSnapshot.hasData) {
            return FutureBuilder(
              future: Future.delayed(Duration(milliseconds: 200)), // ⏱ 1 second delay
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator()); // Show loading spinner during delay
                }
                //---------------------filtering favorties slots -start
                return FutureBuilder<List<DocumentSnapshot>>(
                    future: _filterFavoriteOffers(streamSnapshot.data!.docs),
                    builder: (context, filteredSnapshot) {
                      if (filteredSnapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }

                      if (!filteredSnapshot.hasData || filteredSnapshot.data!.isEmpty) {
                        return Center(child: Text(
                          'Empty',
                          style: TextStyle(
                              color: Color(0x6CFFFFFF),
                              fontSize: 20.0),
                        ));
                      }
                      final validFavorites = filteredSnapshot.data!;

                      //-------------------------------------filtering end

                      return ListView.builder(
                        //itemCount: validFavorites.length,
                        itemCount: streamSnapshot.data!.docs.length + 1,
                        // Added +1 to itemCount for extra space
                        itemBuilder: (context, index) {
                          if (index == streamSnapshot.data!.docs.length) {
                            // This is the last item, add extra space
                            return SizedBox(height: 300.0);
                            //return Padding(padding: EdgeInsets.fromLTRB(0,0,0,200));


                          }

                          final DocumentSnapshot documentSnapshot = streamSnapshot
                              .data!.docs[index];
                          final doc = streamSnapshot.data!.docs[index];
                          /* if (){

                      }
*/

                          return GestureDetector(
                            onTap: () {
                            },
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(5, 10, 5, 5),
                              child: SizedBox(
                                width: double.infinity,
                                height:  400.0,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 0.0, vertical: 10.0),

                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(27.0)),
                                    color: Color(0xFF171923).withOpacity(.65),
                                    border: Border(
                                      left: BorderSide(
                                          color: Color(0xFF8EBBFF), width: 0.5),
                                      right: BorderSide(
                                          color: Color(0xFF8EBBFF), width: 0.5),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(2, 0, 0, 0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [


                                        SizedBox(height: 20),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Row(
                                            children: [
                                              Text(
                                                'User/Entity: ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                documentSnapshot['username'],
                                                style: TextStyle(
                                                    color: Color(0xFFEAEAEA),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Row(
                                            children: [
                                              Text(
                                                'Profession : ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                documentSnapshot['profession'],
                                                style: TextStyle(
                                                    color: Color(0xFFF79E1B),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 2),

                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Row(
                                            children: [
                                              Text(
                                                'Establishment : ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                documentSnapshot['establishment'],
                                                style: TextStyle(
                                                    color: Color(0xFFF79E1B),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Row(
                                            children: [
                                              Text(
                                                'Email : ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                documentSnapshot['offer_email'],
                                                style: TextStyle(
                                                    color: Color(0xFFFFFFFF),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),

                                        SizedBox(height: 3),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Row(
                                            children: [
                                              Text(
                                                'City : ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                documentSnapshot['city'],
                                                style: TextStyle(
                                                    color: Color(0xFFEAEAEA),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 3),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Row(
                                            children: [
                                              Text(
                                                'Phone number : ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                documentSnapshot['phone number'],
                                                style: TextStyle(
                                                    color: Color(0xFFEAEAEA),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 3),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Column(
                                            children: [
                                              Text(
                                                'Address : ',
                                                style: TextStyle(
                                                    color: Color(0xFF8EBBFF),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Column(
                                            children: [
                                              Text(
                                                documentSnapshot['address'],
                                                textAlign: TextAlign.left,
                                                style: TextStyle(
                                                    color: Color(0xFFEAEAEA),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 3),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 0, 0),
                                          child: Column(
                                            children: [
                                              Text(
                                                'Offer : ',
                                                style: TextStyle(
                                                    color: Color(0xFFF79E1B),
                                                    fontSize: 17.0,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20, 0, 5, 0),
                                          child: Column(
                                            children: [
                                              Text(
                                                documentSnapshot['offer_description'],
                                                textAlign: TextAlign.left,
                                                style: TextStyle(
                                                    color: Color(0xFFEAEAEA),
                                                    fontSize: 17.0),
                                              ),
                                            ],
                                          ),
                                        ),

                                        Padding(
                                          padding: EdgeInsets.fromLTRB(0, 0, 0, 20),

                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment
                                              .spaceEvenly,
                                          children: [
                                            GestureDetector(
                                              onTap: () {

                                              },

                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 0.0),

                                                child: Container(
                                                  //padding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                                                  width: 100,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: Color(0xFF373C53),
                                                    borderRadius: BorderRadius
                                                        .circular(30.0),
                                                  ),
                                                  child: Center(
                                                    child: Text('Images',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 13.0,
                                                        fontWeight: FontWeight
                                                            .bold,),),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                // final CurrentDoc = FirebaseFirestore
                                                //     .instance.collection(
                                                //     'favorites')
                                                //     .where('email', isEqualTo: user.email.toString())
                                                //     .doc(doc.id);
                                                //      CurrentDoc.delete();
                                                final CurrentDoc = FirebaseFirestore.instance
                                                    .collection('favorites')
                                                    .where('email', isEqualTo: user.email.toString()) // Filter by current user
                                                    .where(FieldPath.documentId, isEqualTo: doc.id) // Match the slot ID
                                                    .get().then((querySnapshot) {
                                                  for (var document in querySnapshot.docs) {
                                                    document.reference.delete(); // Deletes only the user's favorite slot
                                                  }
                                                });
                                                //print(doc.id);
                                              },
                                              //   onTap: () async {
                                              //     var querySnapshot = await FirebaseFirestore.instance
                                              //         .collection('favorites')
                                              //         .where('email', isEqualTo: user.email.toString()) // Filter by current user's email
                                              //         .where(FieldPath.documentId, isEqualTo: doc.id) // Match the slot ID
                                              //         .get();
                                              //
                                              //     for (var document in querySnapshot.docs) {
                                              //       await document.reference.delete(); // Deletes the specific favorite slot for this user
                                              //     }
                                              //   },
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 0.0),

                                                child: Container(
                                                  //padding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                                                  width: 100,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: Color(0x373C53),
                                                    borderRadius: BorderRadius
                                                        .circular(30.0),
                                                    border: Border(
                                                      left: BorderSide(
                                                          color: Color(0xFFC3133C),
                                                          width: 1.0),
                                                      right: BorderSide(
                                                          color: Color(0xFFC3133C),
                                                          width: 1.5),
                                                      top: BorderSide(
                                                          color: Color(0xFFC3133C),
                                                          width: 1.0),
                                                      bottom: BorderSide(
                                                          color: Color(0xFFC3133C),
                                                          width: 1.5),
                                                    ),

                                                  ),
                                                  child: Center(
                                                    child: Text('Delete',
                                                      style: TextStyle(
                                                        color: Color(0xFFC3133C),
                                                        fontSize: 15.0,
                                                        fontWeight: FontWeight
                                                            .bold,),),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () {},
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 0.0),

                                                child: Container(
                                                  //padding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                                                  width: 100,
                                                  height: 40,
                                                  decoration: BoxDecoration(
                                                    color: Color(0xFF373C53),
                                                    borderRadius: BorderRadius
                                                        .circular(30.0),
                                                  ),
                                                  child: Center(
                                                    child: Text('Links',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 13.0,
                                                        fontWeight: FontWeight
                                                            .bold,),),
                                                  ),
                                                ),
                                              ),
                                            ),

                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Future<List<DocumentSnapshot>> _filterFavorites(List<DocumentSnapshot> favorites) async {
    List<DocumentSnapshot> validFavorites = [];

    // Get all slot IDs from the target collection
    final slotsSnapshot = await FirebaseFirestore.instance
        .collection('ServiceSlots') // Replace with your target collection
        .get();

    // Extract all existing slot IDs
    final existingSlotIds = slotsSnapshot.docs.map((doc) => doc.id).toSet();

    // Filter favorites: Extract slot ID from composite ID and check existence
    for (var fav in favorites) {
      // Split the favorite ID (format: "email_docID")
      final parts = fav.id.split('_');
      if (parts.length < 2) continue; // Skip if format is invalid

      final slotId = parts[1]; // The slot ID is after the underscore
      if (existingSlotIds.contains(slotId)) {
        validFavorites.add(fav);
      }
    }

    return validFavorites;
  }
  Future<List<DocumentSnapshot>> _filterFavoriteOffers(List<DocumentSnapshot> favorites) async {
    List<DocumentSnapshot> validFavorites = [];

    // Get all slot IDs from the target collection
    final slotsSnapshot = await FirebaseFirestore.instance
        .collection('OfferSlots') // Replace with your target collection
        .get();

    // Extract all existing slot IDs
    final existingSlotIds = slotsSnapshot.docs.map((doc) => doc.id).toSet();

    // Filter favorites: Extract slot ID from composite ID and check existence
    for (var fav in favorites) {
      // Split the favorite ID (format: "email_docID")
      final parts = fav.id.split('_');
      if (parts.length < 2) continue; // Skip if format is invalid

      final slotId = parts[1]; // The slot ID is after the underscore
      if (existingSlotIds.contains(slotId)) {
        validFavorites.add(fav);
      }
    }

    return validFavorites;
  }


  Widget _buildMySavedOffersButton(String text) {
    return GestureDetector(
      onTap: () {
        print('Clicked on :  $text' );
        setState(() {
          isMySavedOffersPressed = true;
          isMySavedServicesPressed = false;
        });
      },
      child: SizedBox(
        width: 175.0,
        height: 42.0,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
          decoration: BoxDecoration(
            color:  Color(0xFF0B0C11),
            borderRadius: BorderRadius.only(
              //topLeft: Radius.circular(12),
              //topRight: Radius.circular(15),
              bottomRight: Radius.circular(5),
              //bottomRight: Radius.circular(30),
              bottomLeft: Radius.circular(5),
            ),
            border:  Border( bottom:  isMySavedOffersPressed ?
            BorderSide(color: Color(0xFF8EBBFF), width: 1.0) :
            BorderSide(color: Colors.transparent, width: 1.0),

              // right:   isServicesPressed ?
              // BorderSide(color: Color(0xFF8EBBFF), width: 1.0) :
              // BorderSide(color: Colors.transparent, width: 1.0),


              //Color(0xFF8EBBFF)
              //top: BorderSide(color: Color(0xFF848588), width: 1.0),
              // left: BorderSide(color: Color(0xFF848588), width: 1.0),
              //right: BorderSide(color: Color(0xFF848588), width: 1.0),
            ),

          ),

          child: Center(

            child: Text(
              text,
              style: isMySavedOffersPressed ? TextStyle(
                //color: Color(0xFF212432),
                color:  Color(0xFF8EBBFF),
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
              ) :TextStyle(
                //color: Color(0xFF212432),
                color:  Color(0xFF848588),
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),

    );
  }
  Widget _buildMySavedServicessButton(String text) {
    return GestureDetector(
      onTap: () {

        print('Clicked on :  $text' );
        setState(() {
          isMySavedOffersPressed = false;
          isMySavedServicesPressed = true;
        });

      },
      child: SizedBox(
        width: 175.0,
        height: 42.0,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
          decoration: BoxDecoration(
            color:  Color(0xFF0B0C11),
            borderRadius: BorderRadius.only(
              //topLeft: Radius.circular(15),
              //topRight: Radius.circular(12),
              //bottomRight: Radius.circular(30),
              bottomLeft: Radius.circular(5),
            ),
            border:  Border( bottom:  isMySavedServicesPressed ?
            BorderSide(color: Color(0xFF8EBBFF), width: 1.0) :
            BorderSide(color: Colors.transparent, width: 1.0),

              // right:   isServicesPressed ?
              // BorderSide(color: Color(0xFF8EBBFF), width: 1.0) :
              // BorderSide(color: Colors.transparent, width: 1.0),


              //Color(0xFF8EBBFF)
              //top: BorderSide(color: Color(0xFF848588), width: 1.0),
              // left: BorderSide(color: Color(0xFF848588), width: 1.0),
              //right: BorderSide(color: Color(0xFF848588), width: 1.0),
            ),
          ),
          child: Center(
            child: Text(
              text,
              style: isMySavedServicesPressed ? TextStyle(
                //color: Color(0xFF212432),
                color:  Color(0xFF8EBBFF),
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
              ) :TextStyle(
                //color: Color(0xFF212432),
                color:  Color(0xFF848588),
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),

    );
  }
  Widget _buildInfoRow(String label, String value, Color valueColor, Color labelColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: labelColor, fontWeight: FontWeight.bold,fontSize: 17)),
          const SizedBox(width: 4),
          Text(value, style: TextStyle(color: valueColor,fontSize: 17.0,)),
        ],
      ),
    );
  }

  bool isFacebookLinkValid(String link) {
    return link.startsWith("https://www.facebook.com/");
  }

  Widget serviceSlotStatus() {
    return Center(
      child: Text(
        '- No services Found -',
        style: TextStyle(
          fontSize: 16,
          color: Colors.white, // Change color as needed
        ),
      ),
    );
  }
}
class _DaysCountdownText extends StatefulWidget {
  final int initialDays;

  const _DaysCountdownText({required this.initialDays});

  @override
  __DaysCountdownTextState createState() => __DaysCountdownTextState();
}

class __DaysCountdownTextState extends State<_DaysCountdownText> {
  late int _remainingDays;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingDays = widget.initialDays;
    _startDailyCountdown();
  }

  void _startDailyCountdown() {
    // Calculate time until next midnight
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final initialDelay = nextMidnight.difference(now);

    Timer(initialDelay, () {
      setState(() => _remainingDays--);
      // Update every 24 hours
      _timer = Timer.periodic(Duration(days: 1), (_) {
        if (_remainingDays > 0) {
          setState(() => _remainingDays--);
        } else {
          _timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '$_remainingDays',
      style: TextStyle(
        color: Color(0xFF6DFF88),
        fontSize: 17.0,
      ),
    );
  }
}
/* Widget _buildServiceSlot() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.62,
      //child: StreamBuilder(stream: serviceslot.snapshots(), builder: (context , AsyncSnapshot<QuerySnapshot> streamSnapshot){
      child: StreamBuilder(stream: serviceslot.where('email', isEqualTo: user.email.toString()).snapshots(), builder: (context , AsyncSnapshot<QuerySnapshot> streamSnapshot){

        if(streamSnapshot.hasData ){

          return ListView.builder(
              itemCount: streamSnapshot.data!.docs.length,
              itemBuilder: (context,index){
                final DocumentSnapshot documentSnapshot = streamSnapshot.data!.docs[index];
                //return Material(/*child: ListView(title : Text(documentSnapshot[name]),),*/);
                final doc= streamSnapshot.data!.docs[index];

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
                          color: Color(0xFF171923).withOpacity(.65),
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
                              SizedBox(height: 5),
                              GestureDetector(
                                onTap: (){
                                  final CurrentDoc = FirebaseFirestore.instance.collection('ServiceSlots').doc(doc.id);
                                  //print(doc.id);
                                      CurrentDoc.update({'availability':!doc['availability']});

                                      setState(() {
                                      this.isAvailable =! this.isAvailable  ;
                                       });

                                },
                                child: Center(
                                  //padding: EdgeInsets.symmetric(horizontal: 50.0),

                                  child: Container(
                                    width: 120,
                                    height: 30,
                                   // padding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                                    decoration: BoxDecoration(
                                      color: Color(0xB20B0C11),
                                      borderRadius: BorderRadius.circular(15.0),
                                      border: Border(
                                        left: BorderSide(color: Color(0xFF8EBBFF), width: 1.0,),
                                        right: BorderSide(color: Color(0xFF8EBBFF), width: 1.5),
                                        /*color: Color(0xFF848588),
                    width: 1.0,*/
                                      ),
                                    ),
                                    child: Center(
                                      child: doc['availability'] ? Text('AVAILABLE',
                                        style: TextStyle(color: Color(0xFF6DFF88) ,
                                          fontSize: 15.0,),
                                      ):Text('OCCUPIED',
                                        style: TextStyle(color: Color(0xFFC3133C) ,
                                          fontSize: 15.0,),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 20),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20,0,0,0),
                                child: Row(
                                  children: [
                                    Text( 'Username: ',
                                      style: TextStyle(
                                        //color: Color(0xFF212432),
                                        color:  Color(0xFF8EBBFF),
                                        fontSize: 17.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text( documentSnapshot['username'],
                                      style: TextStyle(
                                        //color: Color(0xFF212432),
                                        color:  Color(0xFFEAEAEA),
                                        fontSize: 17.0,
                                        //fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 5),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20,0,0,0),
                                /*child: Text( documentSnapshot['username'],
                                  style: TextStyle(
                                    //color: Color(0xFF212432),
                                    color:  Color(0xFF8EBBFF),
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),*/
                                child: Row(
                                  children: [
                                    Text( 'Profession : ',
                                      style: TextStyle(
                                        //color: Color(0xFF212432),
                                        color:  Color(0xFF8EBBFF),
                                        fontSize: 17.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text( documentSnapshot['profession'],
                                      style: TextStyle(
                                        //color: Color(0xFF212432),
                                        color:  Color(0xFFF79E1B),
                                        fontSize: 17.0,
                                        //fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 2),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20,0,0,0),
                                /*child: Text( documentSnapshot['username'],
                                  style: TextStyle(
                                    //color: Color(0xFF212432),
                                    color:  Color(0xFF8EBBFF),
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),*/
                                child: Row(
                                  children: [
                                    Text( 'City : ',
                                      style: TextStyle(
                                        //color: Color(0xFF212432),
                                        color:  Color(0xFF8EBBFF),
                                        fontSize: 17.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text( documentSnapshot['city'],
                                      style: TextStyle(
                                        //color: Color(0xFF212432),
                                        color:  Color(0xFFEAEAEA),
                                        fontSize: 17.0,
                                       // fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 3),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20,0,0,0),
                                /*child: Text( documentSnapshot['username'],
                                  style: TextStyle(
                                    //color: Color(0xFF212432),
                                    color:  Color(0xFF8EBBFF),
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),*/
                                child: Row(
                                  children: [
                                    Text( 'Phone number : ',
                                      style: TextStyle(
                                        //color: Color(0xFF212432),
                                        color:  Color(0xFF8EBBFF),
                                        fontSize: 17.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text( documentSnapshot['phone number'],
                                      style: TextStyle(
                                        //color: Color(0xFF212432),
                                        color:  Color(0xFFEAEAEA),
                                        fontSize: 17.0,
                                      //  fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 3),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20,0,0,0),
                                /*child: Text( documentSnapshot['username'],
                                  style: TextStyle(
                                    //color: Color(0xFF212432),
                                    color:  Color(0xFF8EBBFF),
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),*/
                                child: Column(
                                  children: [
                                    Text( 'Address : ',
                                      style: TextStyle(
                                        //color: Color(0xFF212432),
                                        color:  Color(0xFF8EBBFF),
                                        fontSize: 17.0,
                                        fontWeight: FontWeight.bold,

                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20,0,0,0),
                                child: Column(
                                  children: [
                                          Text( documentSnapshot['address'],textAlign: TextAlign.left,
                                                style: TextStyle(
                                                  //color: Color(0xFF212432),
                                                  color:  Color(0xFFEAEAEA),
                                                  fontSize: 17.0,
                                                  // fontWeight: FontWeight.bold,
                                                ),
                                              ),

                                  ],
                                ),
                              ),
                              Row(//bottom buttons
                                children: [
                                  GestureDetector(
                                    onTap: (){},
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 0.0),

                                      child: Container(
                                       // padding: EdgeInsets.fromLTRB(10, 12, 10, 12),
                                        decoration: BoxDecoration(
                                          color: Color(0xFF626DA3),
                                          borderRadius: BorderRadius.circular(27.0),
                                        ),
                                        child: Center(
                                          child: Text('Sign up',style: TextStyle(color: Colors.white , fontSize: 15.0,fontWeight: FontWeight.bold,),),
                                        ),
                                      ),
                                    ),
                                  ),

                                ],
                              ),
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
      }
      ),
    );
  }*/