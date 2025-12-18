import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../links/facebook_link_validator.dart';
import '../links/facebook_validation.dart';
import '../secondary_scripts/my_services_slots.dart';
import '../secondary_scripts/profile_picture.dart';
import '../secondary_scripts/profile_name.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_search/dropdown_search.dart';
//import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import '../secondary_scripts/days_countdown.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main ()async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ServicesPage());

}

class ServicesPage extends StatefulWidget {
  final String? professionFilter;
  final String? cityFilter;

  const ServicesPage({
    Key? key,
    this.professionFilter,
    this.cityFilter,
  }) : super(key: key);

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}


class _ServicesPageState extends State<ServicesPage> with WidgetsBindingObserver {
  List<DocumentSnapshot> serviceSlots = [];
  final _formKey = GlobalKey<FormState>();
  String? _facebookLink;
  String? _instagramLink;
  final userId = FirebaseAuth.instance.currentUser!.uid;
  final CollectionReference serviceslot = FirebaseFirestore.instance.collection('ServiceSlots');
  final CollectionReference favorites = FirebaseFirestore.instance.collection('favorites');
  final user = FirebaseAuth.instance.currentUser!;
  final double coverHeight = 280;
  bool showOverlay = false;
  bool showDaysEstimationPanel = false ;
  bool showLinksPanel = false ;
  bool showLinkInputOverlay = true;
  bool highlightServices = true;
  bool highlightOffers = false;
  bool isMyServicesPressed = false ;//was true
  bool isAllServicesPressed = true ;//was false
  List<String> professionList = [];
  List<String> cityList = [];
  Set<String> favoriteSlotIds = {};
  String? selectedProfession;
  String? selectedCity;
  bool isServiceSlotAvailable = true;
  bool isAvailable = true;
  String available = 'Available';
  String  occupied = 'Occupied';
  bool isFavorited =false;
  bool isEstimationDateAdded = false;
  String globalDocId = '' ;
  int daysEstimation = 0;
  bool confirm_num_of_days = false;
  String SlotType = 'service';
  String fblink ='';
  String instalink ='';
  late final _professionController = TextEditingController();
  final _usernameController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  final _phonenumberController = TextEditingController();
  final _secondarynumberController = TextEditingController();
  final _facebookLinkController = TextEditingController();
  final _instagramLinkController = TextEditingController();
  final _days_estimation_Controller = TextEditingController();
  //final _daysEstimation_Controller =


//  final _emailController = TextEditingController();
  //------------------------------------------empty field check start
  bool _isUsernameValid = true;
  String? _usernameErrorText;
//------------------------------------------empty field check end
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
    fetchSlots();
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
      final doc = await FirebaseFirestore.instance.collection('list_of_professions').doc('G2FpMCN7RRR4SXYLcwn7').get();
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
      final doc = await FirebaseFirestore.instance.collection('list_of_cities').doc('KapKzNlvZ3mViMFr000h').get();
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
  void deleteSlot(String docId) async {
    await FirebaseFirestore.instance.collection('ServiceSlots').doc(docId).delete();

    // Update UI instantly without full refresh
    setState(() {
      serviceSlots.removeWhere((slot) => slot.id == docId);
    });
  }
  void fetchSlots() async {
    var snapshot = await FirebaseFirestore.instance.collection('ServiceSlots').get();
    setState(() {
      serviceSlots = snapshot.docs;
    });
  }


  Future<void> fetchFavorites() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await FirebaseFirestore.instance
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .get();

    favoriteSlotIds = snapshot.docs.map((doc) => doc.id).toSet();

    setState(() {}); // Rebuild UI when favorites are loaded
  }
  Future<List<String>> getFavoriteSlots(String userId) async {
    var snapshot = await FirebaseFirestore.instance
        .collection('favorites')
        .where('email', isEqualTo: user.email )
        .get();



    return snapshot.docs.map((doc) => doc.id).toList(); // Extract document IDs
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
  Future  addService(String username,String profession,String city,String address ,
      String phoneNumber, String user_email,bool availability,String ,String SlotType,String fb_link,String insta_link
      ) async{
    await FirebaseFirestore.instance.collection('ServiceSlots').add({
      'username':username ,
      'profession':profession,
      'city':city,
      'address' : address,
      'phone number':phoneNumber,
      'email' : user_email,
      'availability' : availability,
      'days_estimation': daysEstimation,
      'Slot_Type':SlotType,
      'fb_link': fb_link,
      'insta_link': insta_link,
    });
  }
  Future  addEstimatedDays(String daysEstimation) async{
    await FirebaseFirestore.instance.collection('ServiceSlots').add({
      'days_estimation': daysEstimation,
    });
  }
  Future  addToFav(String username ,String docId,String profession,String city,String address ,String phoneNumber, String current_user_email,bool isFavorite) async{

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
    final bool isFiltered =
        (widget.professionFilter?.isNotEmpty ?? false) ||
            (widget.cityFilter?.isNotEmpty       ?? false);

    return Scaffold(
      backgroundColor: const Color(0xFF212432),
      resizeToAvoidBottomInset: false,
      appBar: isFiltered
          ?  AppBar(
        backgroundColor: Color(0xFF212432),
        elevation: 0,
        title: Text('Filtered services',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        leading: BackButton(),
      ): null,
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
                          height: mediaQuery.size.height * .8,

                          //padding: EdgeInsets.fromLTRB(0,0,0,15),
                          //margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color:  Color(0xFF0B0C11),
                            border: Border(
                              // top: BorderSide(color: Color(0xFF848588), width: 1.0),
                            ),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(21),
                              topRight: Radius.circular(21),
                              bottomRight: Radius.circular(21),
                              bottomLeft: Radius.circular(21),
                            ),
                          ),
                        ),
                        //services/offers buttons
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded( // Makes each button take equal available space
                                child: _buildMyServicesButton('My Services'),
                              ),
                              SizedBox(width: 3), // Small gap between buttons
                              Expanded(
                                child: _buildAllServicesButton('All Services'),
                              ),
                            ],
                          ),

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

                                      if (isServiceSlotAvailable)
                                        isMyServicesPressed ?
                                        _buildMyServiceSlot():_buildAllServiceSlot(),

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
            Positioned(
              right: 10,
              bottom: 20,
              child: GestureDetector(
                onTap: () {

                  setState(() {
                    showOverlay = true;
                  });
                },
                child: Container(
                  height: 70,
                  width: 70,
                  decoration: BoxDecoration(
                    color: Color(0xFF171923),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                      color: Color(0xFF8EBBFF),
                      width: 2.0,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "+",
                      style: TextStyle(
                        color: Color(0xFF8EBBFF),
                        fontSize: 42,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // ------------------------------------Service fill form - start
            if (showOverlay)
              Positioned.fill(
                child: SingleChildScrollView(
                  child: Container(
                    color: Colors.black.withOpacity(0.8),
                    height: 760,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                        child: Container(
                          //height: mediaQuery.size.height * 1,
                          height: 760,
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Color(0xFF0B0C11),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Color(0xFF8EBBFF), width: 0.5),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: 15),
                              Text(
                                '- Poste a service -',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 30),
                              //----------------------------------------username input
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 0.0),
                                  child: TextField(
                                    focusNode: _focusNode,
                                    controller: _usernameController,
                                    style: TextStyle(color: Colors.white),
                                    onEditingComplete: () {
                                      SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack); // Hides bars
                                    },
                                    decoration: InputDecoration(
                                      contentPadding: EdgeInsets.fromLTRB(20, 16, 20, 16),
                                      filled: true,  // Important for background color
                                      fillColor: Color(0xFF212432),
                                      prefixIcon: Icon( //icons
                                        Icons.person_2_outlined,
                                        color: Colors.white,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                                        borderSide: BorderSide(color: Colors.transparent),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                                        borderSide: BorderSide(color: Color(0xFF8EBBFF), width: 1.0),


                                      ),
                                      border: InputBorder.none,

                                      labelText: 'Username',
                                      hintStyle: TextStyle( color: Colors.white54),
                                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                                      labelStyle: TextStyle(color: Colors.white54),
                                      floatingLabelStyle: TextStyle(
                                        color: Color(0xFF8EBBFF), // Label color when floating (focused)
                                      ),

                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 15.0),
                              //------------------------------profession input
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: DropdownMenu<String>(
                                  // Dynamic width based on screen width, with some padding
                                  width: MediaQuery.of(context).size.width - 40,  // 40 accounts for the left/right padding
                                  menuHeight: 200,  // Height of the dropdown list
                                  initialSelection: selectedProfession,
                                  requestFocusOnTap: false,
                                  enableFilter: false,
                                  inputDecorationTheme: InputDecorationTheme(
                                    filled: true,
                                    fillColor: Color(0xFF212432),
                                    contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),  // Adjusted padding
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25.0),
                                      borderSide: BorderSide(color: Colors.white54, width: 1.0),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25.0),
                                      borderSide: BorderSide(color: Color(0xFFCBB2AB), width: 1.0),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25.0),
                                      borderSide: BorderSide(color: Color(0xFF8EBBFF), width: 1.0),
                                    ),

                                    hintStyle: TextStyle( color: Colors.white54),
                                  ),
                                  textStyle: TextStyle(color: Colors.white, fontSize: 16),
                                  leadingIcon: Icon(Icons.work_outline_outlined, color: Colors.white),
                                  hintText: 'Profession',
                                  dropdownMenuEntries: professionList.map<DropdownMenuEntry<String>>(
                                        (String profession) => DropdownMenuEntry<String>(
                                      value: profession,
                                      label: profession,

                                      style: MenuItemButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(horizontal: 16),  // Padding added for items
                                      ),
                                    ),
                                  ).toList(),
                                  onSelected: (String? value) {
                                    setState(() {
                                      selectedProfession = value;
                                      _professionController.text = value!;


                                    });
                                  },
                                  menuStyle: MenuStyle(
                                    backgroundColor: WidgetStatePropertyAll(Color(0xFF212432)),
                                    elevation: WidgetStatePropertyAll(8),
                                    shape: WidgetStatePropertyAll(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(21),
                                      ),
                                    ),
                                    fixedSize: WidgetStatePropertyAll(Size(MediaQuery.of(context).size.width - 40, 200)),
                                  ),
                                ),
                              ),
                              SizedBox(height: 15.0),
                              //---------------------------------city input
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: DropdownMenu<String>(
                                  // Dynamic width based on screen width, with some padding
                                  width: MediaQuery.of(context).size.width - 40,  // 40 accounts for the left/right padding
                                  menuHeight: 200,  // Height of the dropdown list
                                  initialSelection: selectedCity,
                                  requestFocusOnTap: false,
                                  enableFilter: false,
                                  inputDecorationTheme: InputDecorationTheme(
                                    filled: true,
                                    fillColor: Color(0xFF212432),
                                    contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),  // Adjusted padding
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25.0),
                                      borderSide: BorderSide(color: Colors.white54, width: 1.0),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25.0),
                                      borderSide: BorderSide(color: Color(0xFFCBB2AB), width: 1.0),
                                    ),

                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25.0),
                                      borderSide: BorderSide(color: Color(0xFF8EBBFF), width: 1.0),
                                    ),
                                    hintStyle: TextStyle( color: Colors.white54),
                                  ),
                                  textStyle: TextStyle(color: Colors.white, fontSize: 16),
                                  leadingIcon: Icon(Icons.location_on_outlined, color: Colors.white),
                                  hintText: 'Location',
                                  dropdownMenuEntries: cityList.map<DropdownMenuEntry<String>>(
                                        (String city) => DropdownMenuEntry<String>(
                                      value: city,
                                      label: city,

                                      style: MenuItemButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(horizontal: 16),  // Padding added for items
                                      ),
                                    ),
                                  ).toList(),
                                  onSelected: (String? value) {
                                    setState(() {
                                      selectedCity = value;
                                      _cityController.text = value!;
                                    });
                                  },
                                  menuStyle: MenuStyle(
                                    backgroundColor: WidgetStatePropertyAll(Color(0xFF212432)),
                                    elevation: WidgetStatePropertyAll(8),
                                    shape: WidgetStatePropertyAll(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(21),
                                      ),
                                    ),
                                    fixedSize: WidgetStatePropertyAll(Size(MediaQuery.of(context).size.width - 40, 200)),
                                  ),
                                ),
                              ),

                              SizedBox(height: 15.0),
                              //---------------------------------phone number input
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 0.0),
                                  child: TextField(
                                    controller: _phonenumberController,
                                    style: TextStyle(color: Colors.white),
                                    keyboardType: TextInputType.number,
                                    maxLength: 10,
                                    decoration: InputDecoration(
                                      filled: true,  // Important for background color
                                      fillColor: Color(0xFF212432),
                                      contentPadding: EdgeInsets.fromLTRB(20, 16, 20, 16),
                                      prefixIcon: Icon( //icons
                                        Icons.phone,
                                        color: Colors.white,
                                      ),
                                      labelText: 'Phone Number',
                                      counterText: '', // Hides the character counter
                                      hintStyle: TextStyle( color: Colors.white54),
                                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                                      labelStyle: TextStyle(color: Colors.white54),
                                      floatingLabelStyle: TextStyle(
                                        color: Color(0xFF8EBBFF), // Label color when floating (focused)
                                      ),

                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                                        borderSide: BorderSide(color: Colors.transparent),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                                        borderSide: BorderSide(color: Color(0xFF8EBBFF), width: 1.0),
                                      ),
                                    ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(10),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 15.0),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 0.0),
                                  child: TextField(
                                    maxLength: 34,
                                    controller: _addressController,
                                    style: TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      contentPadding: EdgeInsets.fromLTRB(20, 16, 20, 16),
                                      filled: true,  // Important for background color
                                      fillColor: Color(0xFF212432),
                                      prefixIcon: Icon( //icons
                                        Icons.location_history_outlined,
                                        color: Colors.white,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                                        borderSide: BorderSide(color: Colors.transparent),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                                        borderSide: BorderSide(color: Color(0xFF8EBBFF), width: 1.0),


                                      ),
                                      border: InputBorder.none,

                                      labelText: 'Address',
                                      hintStyle: TextStyle( color: Colors.white54),
                                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                                      labelStyle: TextStyle(color: Colors.white54),
                                      floatingLabelStyle: TextStyle(
                                        color: Color(0xFF8EBBFF), // Label color when floating (focused)
                                      ),

                                    ),
                                  ),
                                ),
                              ),
                              // SizedBox(height: 15.0),
                              // //---------------------------------days estimation input
                              // Padding(
                              //   padding: EdgeInsets.symmetric(horizontal: 5.0),
                              //   child: Padding(
                              //     padding: const EdgeInsets.only(left: 0.0),
                              //     child: TextField(
                              //       controller: _days_estimation_Controller,
                              //       style: TextStyle(color: Colors.white),
                              //       keyboardType: TextInputType.number,
                              //       maxLength: 10,
                              //       decoration: InputDecoration(
                              //         filled: true,  // Important for background color
                              //         fillColor: Color(0xFF212432),
                              //         contentPadding: EdgeInsets.fromLTRB(20, 16, 20, 16),
                              //         prefixIcon: Icon( //icons
                              //           Icons.numbers,
                              //           color: Colors.white,
                              //         ),
                              //         labelText: 'days estimation',
                              //         counterText: '', // Hides the character counter
                              //         hintStyle: TextStyle( color: Colors.white54),
                              //         floatingLabelBehavior: FloatingLabelBehavior.auto,
                              //         labelStyle: TextStyle(color: Colors.white54),
                              //         floatingLabelStyle: TextStyle(
                              //           color: Color(0xFF8EBBFF), // Label color when floating (focused)
                              //         ),
                              //
                              //         enabledBorder: OutlineInputBorder(
                              //           borderRadius: BorderRadius.all(Radius.circular(25.0)),
                              //           borderSide: BorderSide(color: Colors.transparent),
                              //         ),
                              //         focusedBorder: OutlineInputBorder(
                              //           borderRadius: BorderRadius.all(Radius.circular(25.0)),
                              //           borderSide: BorderSide(color: Color(0xFF8EBBFF), width: 1.0),
                              //         ),
                              //       ),
                              //       inputFormatters: [
                              //         FilteringTextInputFormatter.digitsOnly,
                              //         LengthLimitingTextInputFormatter(2),
                              //       ],
                              //     ),
                              //   ),
                              // ),
                              //-------------------------------------------add links
                              SizedBox(height: 20),
                              Text(
                                '- Add links -',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 15),
                              // FacebookDomainForm(),
                              SizedBox(height: 0),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 0.0),
                                  child: TextField(
                                    controller: _facebookLinkController,
                                    style: TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      contentPadding: EdgeInsets.fromLTRB(20, 16, 20, 16),
                                      filled: true,  // Important for background color
                                      fillColor: Color(0xFF212432),
                                      prefixIcon: Icon( //icons
                                        Icons.facebook,
                                        color: Colors.white,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                                        borderSide: BorderSide(color: Colors.transparent),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(Radius.circular(25.0)),
                                        borderSide: BorderSide(color: Color(0xFF8EBBFF), width: 1.0),
                                      ),
                                      border: InputBorder.none,
                                      labelText: 'Facebook Page Link',
                                      hintStyle: TextStyle( color: Colors.white54),
                                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                                      labelStyle: TextStyle(color: Colors.white54),
                                      floatingLabelStyle: TextStyle(
                                        color: Color(0xFF8EBBFF), // Label color when floating (focused)
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 20),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: TextField(
                                  controller: _instagramLinkController,
                                  style: TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    contentPadding: EdgeInsets.fromLTRB(20, 16, 20, 16),
                                    filled: true,
                                    fillColor: Color(0xFF212432),
                                    prefixIcon: Icon(Icons.camera_alt, color: Colors.white),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25.0),
                                      borderSide: BorderSide(color: Colors.transparent),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25.0),
                                      borderSide: BorderSide(color: Color(0xFF8EBBFF), width: 1.0),
                                    ),
                                    border: InputBorder.none,
                                    labelText: 'Instagram Page Link',
                                    hintStyle: TextStyle( color: Colors.white54),
                                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                                    labelStyle: TextStyle(color: Colors.white54),
                                    floatingLabelStyle: TextStyle(
                                      color: Color(0xFF8EBBFF), // Label color when floating (focused)
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 15),
                              //---------------------------------------------poste/cancel buttons
                              Spacer(),
                              Center(//confirm/close buttons
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    //spacing: 50,
                                    children: [
                                      GestureDetector(
                                        onTap: (){
                                          final fbLink = _facebookLinkController.text.trim();
                                          if (fbLink.isNotEmpty && !isFacebookLinkValid(fbLink)) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('Please enter a valid Facebook page URL')),
                                            );
                                            return;
                                          }
                                          final ig = _instagramLinkController.text.trim();
                                          if (ig.isNotEmpty && !isInstagramLinkValid(ig)) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('Please enter a valid Instagram link'),
                                                backgroundColor: Colors.redAccent,
                                              ),
                                            );
                                            return;
                                          }

                                          print('Current user is : $user');//----------------------------------------------------------
                                          //------------experimental null check before posting start
                                          final username = _usernameController.text.trim();
                                          final profession = _professionController.text.trim();
                                          final city = _cityController.text.trim();
                                          final address = _addressController.text;
                                          final phoneNumber = _phonenumberController.text.trim();
                                          final num_of_days = _days_estimation_Controller.hashCode;

                                          if (username.isEmpty) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Username cannot be empty')),
                                            );
                                            return;
                                          }

                                          if (profession.isEmpty) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Profession cannot be empty')),
                                            );
                                            return;
                                          }

                                          if (city.isEmpty) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('City cannot be empty')),
                                            );
                                            return;
                                          }

                                          if (address.isEmpty) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Address cannot be empty')),
                                            );
                                            return;
                                          }

                                          if (phoneNumber.isEmpty) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Phone number cannot be empty')),
                                            );
                                            return;
                                          }

                                          // Phone number format validation (e.g., must be at least 10 digits)
                                          if (phoneNumber.length < 10 || !RegExp(r'^[0-9]+$').hasMatch(phoneNumber)) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Enter a valid phone number (at least 10 digits)')),
                                            );
                                            return;
                                          }
                                          //-----------------exp end
                                          addService(
                                            //username, profession, city, address, phoneNumber
                                            _usernameController.text,
                                            _professionController.text,
                                            _cityController.text,
                                            _addressController.text,
                                            _phonenumberController.text,
                                            user.email.toString(),
                                            isAvailable = true,
                                            _days_estimation_Controller.text,
                                            SlotType,
                                            _facebookLinkController.text,
                                            _instagramLinkController.text,

                                          );
                                          selectedProfession = null;
                                          selectedCity = null;
                                          _professionController.clear();
                                          _cityController.clear();
                                          _addressController.clear();
                                          _phonenumberController.clear();
                                          _usernameController.clear();
                                          //_days_estimation_Controller.clear();
                                          setState(() {
                                            showOverlay = false;
                                            isServiceSlotAvailable = true;
                                          });
                                        },
                                        //padding: EdgeInsets.symmetric(horizontal: 130.0),

                                        child: Container(
                                          width: 100,
                                          height: 40,
                                          padding: EdgeInsets.fromLTRB(10, 10, 10, 10),
                                          decoration: BoxDecoration(
                                            //color: Color(0xFF6DFFC5),
                                            borderRadius: BorderRadius.circular(30.0),
                                            border: Border.all(color: Color(0xFF6DFFC5)),
                                          ),
                                          child: Center(
                                            child: Text('Poste',style: TextStyle(color: Color(0xFF6DFFC5) , fontSize: 15.0,fontWeight: FontWeight.bold,),),
                                          ),
                                        ),

                                      ),
                                      SizedBox(width: 50),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            print('cleared value: ${_professionController.text}');
                                            showOverlay = false;
                                            selectedProfession = null;
                                            selectedCity = null;
                                            _professionController.clear();
                                            _cityController.clear();
                                            _addressController.clear();
                                            _phonenumberController.clear();
                                            _usernameController.clear();
                                            _facebookLinkController.clear();
                                            _instagramLinkController.clear();
                                          });
                                        },
                                        //padding: EdgeInsets.symmetric(horizontal: 130.0),
                                        child: Container(
                                          width: 100,
                                          height: 40,
                                          padding: EdgeInsets.fromLTRB(10, 10, 10, 10),
                                          decoration: BoxDecoration(
                                            //color: Color(0xFF6DFFC5),
                                            borderRadius: BorderRadius.circular(30.0),
                                            border: Border.all(color: Colors.red),

                                          ),
                                          child: Center(
                                            child: Text('Cancel',style: TextStyle(color: Colors.red , fontSize: 15.0,fontWeight: FontWeight.bold,),),
                                          ),
                                        ),

                                      ),
                                    ]
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // ------------------------------------Service fill form - end
            if (showDaysEstimationPanel)
              Stack(
                children: [
                  // Full-screen background overlay
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () => setState(() => showDaysEstimationPanel = false),
                      child: Container(
                        color: Colors.black.withOpacity(0.9),
                      ),
                    ),
                  ),

                  // Centered content with SingleChildScrollView
                  Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom + 20, // Keyboard padding
                      ),
                      child: Container(
                        height: 250, // Increased height to accommodate keyboard
                        width: 300,
                        margin: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Color(0xFF0B0C11),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Color(0xFF8EBBFF),
                            width: 0.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              spreadRadius: 5,
                              blurRadius: 7,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(height: 20),
                            Text(
                              'Free after how many days?',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 60),

                            // TextField with proper constraints
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight: 70, // Limits text field height
                                ),
                                child: TextField(
                                  controller: _days_estimation_Controller,
                                  style: TextStyle(color: Colors.white),
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Color(0xFF212432),
                                    contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                                    prefixIcon: Icon(Icons.numbers, color: Colors.white),
                                    labelText: 'Days estimation',
                                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                                    floatingLabelStyle: TextStyle(
                                      color: Color(0xFF8EBBFF),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25),
                                      borderSide: BorderSide.none,
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25),
                                      borderSide: BorderSide(
                                        color: Color(0xFF8EBBFF),
                                        width: 1.0,
                                      ),
                                    ),
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(2),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(height: 25),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: Color(0xFF6DFFC5),
                                    width: 1.5,
                                  ),
                                ),
                                minimumSize: Size(90, 40),
                              ),
                              onPressed: () async {

                                final daysEstimation = int.tryParse(_days_estimation_Controller.text) ?? 0;

                                await FirebaseFirestore.instance
                                    .collection('ServiceSlots')
                                    .doc(globalDocId)
                                    .update({
                                  'days_estimation': _days_estimation_Controller
                                      .text,
                                });


                                setState(() {
                                  showDaysEstimationPanel = false;
                                });

                                await updateAllFavoritesEstimationDays(globalDocId, daysEstimation);
                              },
                              child: Text(
                                'Confirm',
                                style: TextStyle(
                                  color: Color(0xFF6DFFC5),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            //----------------------------------links
            if (showLinksPanel)
              Stack(
                children: [
                  // Full-screen background overlay
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () => setState(() => showDaysEstimationPanel = false),
                      child: Container(
                        color: Colors.black.withOpacity(0.9),
                      ),
                    ),
                  ),

                  // Centered content with SingleChildScrollView
                  Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom + 20, // Keyboard padding
                      ),
                      child: Container(
                        height: 200, // Increased height to accommodate keyboard
                        width: 302,
                        margin: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Color(0xFF0B0C11),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Color(0xFF8EBBFF),
                            width: 0.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              spreadRadius: 5,
                              blurRadius: 7,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                if(fblink  !='')
                                  Padding(
                                    padding: EdgeInsets.fromLTRB(5, 5, 5, 5),

                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              20),
                                          side: BorderSide(
                                            color: Colors.blue,
                                            width: 1.5,
                                          ),
                                        ),
                                        minimumSize: Size(90, 40),
                                      ),
                                      onPressed: () async {
                                        print(fblink);


                                        setState(() {
                                          showLinksPanel = false;
                                        });
                                        if (fblink.isNotEmpty) {
                                          final Uri url = Uri.parse(fblink);
                                          if (await canLaunchUrl(url)) {
                                            await launchUrl(url);
                                          } else {
                                            throw 'Could not launch $url';
                                          }
                                        }
                                      },
                                      child: Text(
                                        'fb',
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                if(instalink  !='')
                                  Padding(
                                    padding: EdgeInsets.fromLTRB(5, 5, 5, 5),
                                    child: Material(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: InkWell(
                                        onTap: () async {
                                          print(instalink);
                                          setState(() {
                                            showLinksPanel = false;
                                          });
                                          if (instalink.isNotEmpty) {
                                            final Uri url = Uri.parse(instalink);
                                            if (await canLaunchUrl(url)) {
                                              await launchUrl(url);
                                            } else {
                                              throw 'Could not launch $url';
                                            }
                                          }
                                        },
                                        child: Container(
                                          width: 90, // Same as your minimumSize
                                          height: 40, // Same as your minimumSize
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(20),
                                            gradient: LinearGradient(
                                              colors: [
                                                Color(0xFF833AB4), // Purple
                                                Color(0xFFC13584), // Pink
                                                Color(0xFFE1306C), // Red
                                                Color(0xFFFD1D1D), // Orange
                                              ],
                                            ),
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.all(1.5), // This creates the "border" effect
                                            child: Container(
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(20),
                                                color: Color(0xFF0B0C11), // Inner background
                                              ),
                                              alignment: Alignment.center,
                                              child: ShaderMask(
                                                shaderCallback: (bounds) {
                                                  return LinearGradient(
                                                    colors: [
                                                      Color(0xFF833AB4),
                                                      Color(0xFFC13584),
                                                      Color(0xFFE1306C),
                                                      Color(0xFFFD1D1D),
                                                    ],
                                                  ).createShader(bounds);
                                                },
                                                child: Text(
                                                  'insta',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )


                              ],
                            ),

                            //SizedBox(height: 60),

                            // TextField with proper constraints
                            Spacer(),

                            SizedBox(height: 25),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: Colors.red,
                                    width: 1.5,
                                  ),
                                ),
                                minimumSize: Size(90, 40),
                              ),
                              onPressed: ()  {
                                // print(fblink);
                                // print(instalink);

                                setState(() {
                                  showLinksPanel = false;
                                });

                              },
                              child: Text(
                                'Close',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(height: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
  //----------------------------------my services button tab
  Widget _buildMyServicesButton(String text) {
    return GestureDetector(
      onTap: () {
        print('Clicked on :  $text' );
        setState(() {
          isMyServicesPressed = true;
          isAllServicesPressed = false;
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
            border:  Border( bottom:  isMyServicesPressed ?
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
              style: isMyServicesPressed ? TextStyle(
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
  //------------------------------------my offers button tab
  Widget _buildAllServicesButton(String text) {
    return GestureDetector(
      onTap: () {

        print('Clicked on :  $text' );
        setState(() {
          isMyServicesPressed = false;
          isAllServicesPressed = true;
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
            border:  Border( bottom:  isAllServicesPressed ?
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
              style: isAllServicesPressed ? TextStyle(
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
  //------------------------------------slot widgets//*--------------------------------------------------------------------

  Widget _buildMyServiceSlot() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * .83,
      child: StreamBuilder(
        stream: serviceslot.where('email', isEqualTo: user.email.toString()).snapshots(),

        builder: (context, AsyncSnapshot<QuerySnapshot> streamSnapshot) {
          if (streamSnapshot.hasData) {
            return FutureBuilder(
                future: Future.delayed(Duration(milliseconds: 200)), // ⏱ 1 second delay
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                        child: CircularProgressIndicator()); // Show loading spinner during delay
                  }

                  return ListView.builder(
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
                          if (!isMyServicesPressed) {
                            setState(() {
                              isMyServicesPressed = true;
                            },);
                          }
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
                                    SizedBox(height: 5),
                                    GestureDetector(
                                      onTap: () async {

                                        //remove after availability in case things dont work
                                        final CurrentSlot = FirebaseFirestore
                                            .instance.collection('ServiceSlots')
                                            .doc(doc.id);
                                        CurrentSlot.update({
                                          'availability': !doc['availability'],
                                          'days_estimation': null,
                                        });
                                        setState(() {
                                          isAvailable = !isAvailable;
                                          if(doc['availability']){
                                            showDaysEstimationPanel = !showDaysEstimationPanel ;
                                            globalDocId = doc.id;
                                          }

                                        });
                                        print('$isAvailable');
                                        //update all doc of that id in favorites collection
                                        await updateAllFavoritesStatus(doc.id, !doc['availability']);
                                        //
                                        // int daysEstimation = documentSnapshot.get('days_estimation') is int
                                        //    ? documentSnapshot['days_estimation']
                                        //    : int.tryParse(documentSnapshot['days_estimation'].toString()) ?? 0;
                                        //
                                        // await updateAllFavoritesEstimationDays(doc.id,daysEstimation);



                                        //update favorites here
                                      },
                                      child: Center(
                                        child: Column(
                                          children: [
                                            Container(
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
                                          ],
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
                                    SizedBox(height: 0),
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
                                    SizedBox(height: 0),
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
                                          onTap: () async {
                                            final CurrentDoc = FirebaseFirestore
                                                .instance.collection(
                                                'ServiceSlots').doc(doc.id);
                                            CurrentDoc.delete();

                                            final CurrentfavDoc = FirebaseFirestore
                                                .instance.collection('favorites').
                                            where('email', isEqualTo: user.email.toString()).
                                            where('Slot_Type' , isEqualTo: 'service').
                                            get().then((querySnapshot) {
                                              for (var document in querySnapshot.docs) {
                                                document.reference.delete(); // Deletes only the user's favorite slot
                                              }
                                            });



                                            // Match the slot ID


                                          },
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
                                          onTap: () {

                                            setState(() {
                                              showLinksPanel = true;
                                              fblink =documentSnapshot['fb_link'];
                                              instalink =documentSnapshot['insta_link'];
                                            });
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
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildAllServiceSlot() {
    Query<Map<String, dynamic>> query =
    FirebaseFirestore.instance.collection('ServiceSlots');

    if (widget.professionFilter != null && widget.professionFilter!.isNotEmpty) {
      query = query.where(
        'profession',
        isEqualTo: widget.professionFilter,
      );
    }

    if (widget.cityFilter != null && widget.cityFilter!.isNotEmpty) {
      query = query.where(
        'city',
        isEqualTo: widget.cityFilter,
      );
    }


    return SizedBox(
      height: MediaQuery.of(context).size.height * .83,
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return FutureBuilder<List<String>>(
            future: getFavoriteSlots(user.email.toString()), // Fetch favorite IDs for this user
            builder: (context, favoriteSnapshot) {
              if (!favoriteSnapshot.hasData) {
                return Center(
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              List<String> favoriteIds = favoriteSnapshot.data!;

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 150),
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  if (index == snapshot.data!.docs.length) {
                    return SizedBox(height: 300.0);
                  }
                  var doc = snapshot.data!.docs[index];
                  bool isFavorite = favoriteIds.contains('${user.email}_${doc.id}'); // Check if the slot exists in this user's favorites
                  return Padding(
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
                              SizedBox(height: 5),
                              GestureDetector(
                                onTap: () {

                                  /*final CurrentDoc = FirebaseFirestore.instance.collection('ServiceSlots').doc(doc.id);
                                CurrentDoc.update({'availability': !doc['availability']});*/
                                  setState(() {});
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
                                      doc['username'],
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
                                      doc['profession'],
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
                                      doc['city'],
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
                                      doc['phone number'],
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
                                      doc['address'],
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
                                        initialDays: int.tryParse(doc['days_estimation'].toString()) ?? 0,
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
                                    onTap: () async {
                                      if (isFavorite) {
                                        await FirebaseFirestore.instance
                                            .collection('favorites')
                                            .doc('${user.email}_${doc.id}') // Ensure only this user's favorite is deleted
                                            .delete();
                                        setState(() => favoriteIds.remove(doc.id)); // Instantly reflect change
                                      } else {
                                        //${user.email}_${doc.id}
                                        await FirebaseFirestore.instance.collection('favorites').doc('${user.email}_${doc.id}').set({
                                          ...(doc.data() as Map<String, dynamic>? ?? {}),
                                          'email': user.email.toString() // Keep track of user who favorited it
                                        });
                                        setState(() => favoriteIds.add(doc.id)); // Instantly reflect change
                                      }
                                    },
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
                                          border: Border.all(
                                            color: isFavorite ? Colors.orange : Colors.grey,
                                          ),
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.star,
                                            color: isFavorite ? Colors.orange : Colors.grey, // Show correct star color **only for this user**
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {

                                      setState(() {
                                        showLinksPanel = true;
                                        fblink =doc['fb_link'];
                                        instalink =doc['insta_link'];

                                      });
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
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEstimatedDaysInput({required String docId}){
    return   Stack(
      children: [
        // Full-screen background overlay
        Positioned.fill(
          child: GestureDetector(
            onTap: () => setState(() => showDaysEstimationPanel = true),
            child: Container(
              color: Colors.black.withOpacity(0.7),
            ),
          ),
        ),

        // Centered content with SingleChildScrollView
        Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20, // Keyboard padding
            ),
            child: Container(
              height: 280, // Increased height to accommodate keyboard
              width: 300,
              margin: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Color(0xFF0B0C11),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Color(0xFF8EBBFF),
                  width: 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 20),
                  Text(
                    'Free after how many days?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 20),

                  // TextField with proper constraints
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: 70, // Limits text field height
                      ),
                      child: TextField(
                        controller: _days_estimation_Controller,
                        style: TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Color(0xFF212432),
                          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                          prefixIcon: Icon(Icons.numbers, color: Colors.white),
                          labelText: 'Days estimation',
                          floatingLabelBehavior: FloatingLabelBehavior.auto,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide(
                              color: Color(0xFF8EBBFF),
                              width: 1.0,
                            ),
                          ),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(2),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: Color(0xFF6DFFC5),
                          width: 1.5,
                        ),
                      ),
                      minimumSize: Size(90, 40),
                    ),
                    onPressed: () async {


                      final CurrentSlot = FirebaseFirestore
                          .instance.collection('ServiceSlots')
                          .doc(docId);
                      CurrentSlot.update({
                        'days_estimation': _days_estimation_Controller,
                      });


                      setState(() => showDaysEstimationPanel = false);
                    },
                    child: Text(
                      'Confirm',
                      style: TextStyle(
                        color: Color(0xFF6DFFC5),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
  Future<void> updateAllFavoritesStatus(String originalDocId, bool newStatus ) async {
    try {
      // Get all favorites where ID CONTAINS the originalDocId
      final favorites = await FirebaseFirestore.instance
          .collection('favorites')
          .get();

      // Filter documents where ID ends with originalDocId (_docid part)
      final matchingFavorites = favorites.docs.where((doc) =>
          doc.id.endsWith('_$originalDocId')
      );


      // Batch update
      if (matchingFavorites.isNotEmpty) {
        final batch = FirebaseFirestore.instance.batch();
        for (final doc in matchingFavorites) {
          batch.update(doc.reference, {
            'availability': newStatus,
          });
        }
        await batch.commit();
      }
    } catch (e) {
      print('Error updating favorites: $e');
    }
  }

  Future<void> updateAllFavoritesEstimationDays(String originalDocId, int numOfDays) async {
    try {
      // Get all favorites where ID CONTAINS the originalDocId
      final favorites = await FirebaseFirestore.instance
          .collection('favorites')
          .get();

      // Filter documents where ID ends with originalDocId (_docid part)
      final matchingFavorites = favorites.docs.where((doc) =>
          doc.id.endsWith('_$originalDocId')
      );


      // Batch update
      if (matchingFavorites.isNotEmpty) {
        final batch = FirebaseFirestore.instance.batch();
        for (final doc in matchingFavorites) {
          batch.update(doc.reference, {'days_estimation': numOfDays});
        }
        await batch.commit();
      }
    } catch (e) {
      print('Error updating favorites: $e');
    }
  }

  bool isFacebookLinkValid(String link) {
    return link.startsWith("https://www.facebook.com/");
  }
  bool isInstagramLinkValid(String link) {
    return link.startsWith("https://www.instagram.com/");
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
  void getServiceSlotInfo (){

  }
  void HighlightSelectedPage (){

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
