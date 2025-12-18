import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../links/facebook_link_validator.dart';
import '../links/facebook_validation.dart';
import '../secondary_scripts/my_offers_slots.dart';
import '../secondary_scripts/profile_picture.dart';
import '../secondary_scripts/profile_name.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_search/dropdown_search.dart';
//import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';



Future<void> main ()async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const OffersPage());

}

class OffersPage extends StatefulWidget {
  final String? professionFilter;
  final String? cityFilter;

  const OffersPage({
    Key? key,
    this.professionFilter,
    this.cityFilter,
  }) : super(key: key);

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> with WidgetsBindingObserver {
  List<DocumentSnapshot> OfferSlots = [];
  final _formKey = GlobalKey<FormState>();
  String? _facebookLink;
  final userId = FirebaseAuth.instance.currentUser!.uid;
  final CollectionReference OfferSlot = FirebaseFirestore.instance.collection('OfferSlots');
  final CollectionReference favorites = FirebaseFirestore.instance.collection('favorites');
  final CollectionReference favoriteOffers = FirebaseFirestore.instance.collection('favoriteOffers');
  final user = FirebaseAuth.instance.currentUser!;
  final double coverHeight = 280;
  bool showOverlay = false;
  bool showLinkInputOverlay = true;
  bool highlightServices = false;
  bool highlightOffers = true;
  bool isMyOffersPressed = false ;
  bool isAllOffersPressed = true ;
  List<String> professionList = [];
  List<String> cityList = [];
  List<String> establishmentList = [];
  Set<String> favoriteSlotIds = {};
  String? selectedProfession;
  String? selectedEstablishment;
  String? selectedCity;
  bool isOfferSlotAvailable = true;
  bool isAvailable = true;
  String available = 'Available';
  String  occupied = 'Occupied';
  bool isFavorited=false;
  String SlotType = 'offer';


  late final _professionController = TextEditingController();
  late final _establishmentController = TextEditingController();
  final _usernameController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  final _phonenumberController = TextEditingController();
  final _secondarynumberController = TextEditingController();
  final _facebookLinkController = TextEditingController();
  final _instagramLinkController = TextEditingController();
  //---offer vars
  final _offerDescriptionController = TextEditingController();
  final _detailsController = TextEditingController();
  final _emailController = TextEditingController();
  final _salaryController = TextEditingController();
  //----
//  final _emailController = TextEditingController();

  @override
  void dispose(){
    _usernameController.dispose();
    _professionController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _phonenumberController.dispose();
    _secondarynumberController.dispose();
    _emailController.dispose();
    _offerDescriptionController.dispose();
    _detailsController.dispose();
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
    fetchEstablishments();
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

  void fetchEstablishments() async {
    try {
      final doc = await FirebaseFirestore.instance.collection('establishment').doc('DwMXoI5sBRWdi3FduaHe').get();
      final data = doc.data();
      if (data != null && data['type'] is List) {
        setState(() {
          establishmentList = List<String>.from(data['type']);
        });
      }
    } catch (e) {
      print('Error fetching  establishment list: $e');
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
    await FirebaseFirestore.instance.collection('OfferSlots').doc(docId).delete();

    // Update UI instantly without full refresh
    setState(() {
      OfferSlots.removeWhere((slot) => slot.id == docId);
    });
  }
  void fetchSlots() async {
    var snapshot = await FirebaseFirestore.instance.collection('OfferSlots').get();
    setState(() {
      OfferSlots = snapshot.docs;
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
//final CollectionReference Offerslot = FirebaseFirestore.instance.collection('OfferSlots');
  Future<Map<String, dynamic>> getMyOfferSlots(String email) async {
    return FirebaseFirestore.instance
        .collection('OfferSlots')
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
  Future  addOffer(String username,String profession,String city,String address ,
      String phoneNumber, String user_email,bool availability,String establishment,
      String offerDesc,String details , String email,String SlotType
      ) async{
    /*await FirebaseFirestore.instance.collection('users').add({
    'username':username ,
    'profession':profession,
    'city':city,
    'address' : address,
    'phone number':phoneNumber,
  });*/
    await FirebaseFirestore.instance.collection('OfferSlots').add({
      'username':username ,
      'profession':profession,
      'city':city,
      'address' : address,
      'phone number':phoneNumber,
      'email' : user_email,
      'availability' : availability,
      'establishment' : establishment,
      'offer_description' : offerDesc,
      'details' : details ,
      'offer_email' : email,
      'Slot_Type':SlotType,


    });
  }
  Future  addToFav(String username ,String docId,String profession,String city,String address ,String phoneNumber,
      String current_user_email,bool isFavorite,String establishment,String offerDesc,String details , String email
      ) async{

    await FirebaseFirestore.instance.collection('favorites').add({
      'username':username ,
      'profession':profession,
      'city':city,
      'address' : address,
      'phone number':phoneNumber,
      'email' : current_user_email,
      'establishment' : establishment,
      'offer_description' : offerDesc,
      'details' : details ,
      'offer_email' : email,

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
        title: Text('Filtered Offers',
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
                            color:  Color(0xFFFFFFFF),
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
                                child: _buildMyOffersButton('My Offers'),
                              ),
                              SizedBox(width: 3), // Small gap between buttons
                              Expanded(
                                child: _buildAllOffersButton('All Offers'),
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
                                      /* if (isServiceSlotAvailable) _buildMyServiceSlot(),
                                      if (isServiceSlotAvailable) _buildAllServiceSlot(),*/
                                      if (isOfferSlotAvailable)
                                        isMyOffersPressed ?
                                        _buildMyOfferSlot():_buildAllOfferSlot(),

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
                    //height: mediaQuery.size.height * 1,
                    height: 1250,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                        child: Container(
                          //height: mediaQuery.size.height * 1,
                          height: 1250,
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
                                '- Poste an Offer -',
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

                                      labelText: 'Entity/User Name',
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
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 0.0),
                                  child: TextField(
                                    //focusNode: _focusNode,
                                    controller: _emailController,
                                    style: TextStyle(color: Colors.white),
                                    onEditingComplete: () {
                                      SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack); // Hides bars
                                    },
                                    decoration: InputDecoration(
                                      contentPadding: EdgeInsets.fromLTRB(20, 16, 20, 16),
                                      filled: true,  // Important for background color
                                      fillColor: Color(0xFF212432),
                                      prefixIcon: Icon( //icons
                                        Icons.alternate_email,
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

                                      labelText: 'Email',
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
                                  hintText: 'Request Profession',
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
                              //------------------------------establishment input
                              SizedBox(height: 15.0),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: DropdownMenu<String>(
                                  // Dynamic width based on screen width, with some padding
                                  width: MediaQuery.of(context).size.width - 40,  // 40 accounts for the left/right padding
                                  menuHeight: 200,  // Height of the dropdown list
                                  initialSelection: selectedEstablishment,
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
                                  leadingIcon: Icon(Icons.business, color: Colors.white),
                                  hintText: 'Add Your Establishment',
                                  dropdownMenuEntries: establishmentList.map<DropdownMenuEntry<String>>(
                                        (String type) => DropdownMenuEntry<String>(
                                      value: type,
                                      label: type,

                                      style: MenuItemButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(horizontal: 16),  // Padding added for items
                                      ),
                                    ),
                                  ).toList(),
                                  onSelected: (String? value) {
                                    setState(() {
                                      selectedEstablishment = value;
                                      _establishmentController.text = value!;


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
                              //---------------------------------address input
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
                              SizedBox(height: 0.0),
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
                              //-------------------------------------------add links
                              SizedBox(height: 15.0),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: SizedBox(
                                  height: 90, // Fixed height to fit 2 lines
                                  child: TextField(
                                    //focusNode: _focusNode,
                                    controller: _offerDescriptionController,
                                    style: TextStyle(
                                      color: Colors.white,
                                      overflow: TextOverflow.ellipsis, // Adds "..." if text overflows
                                    ),
                                    maxLines: 3, // Strictly limits to 2 lines
                                    maxLength: 56, // Prevents excessive typing
                                    onEditingComplete: () {
                                      SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack);
                                    },
                                    decoration: InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 20,
                                        horizontal: 10,
                                      ),
                                      filled: true,
                                      fillColor: Color(0xFF212432),
                                      prefixIcon: Icon(
                                        Icons.text_fields_outlined,
                                        color: Colors.white,
                                        size: 24,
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
                                      labelText: 'Offer Brief Description',
                                      //hintText: 'Max 100 chars, 2 lines', // Hint to guide users
                                      hintStyle: TextStyle(color: Colors.white54),
                                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                                      labelStyle: TextStyle(color: Colors.white54),
                                      floatingLabelStyle: TextStyle(
                                        color: Color(0xFF8EBBFF),
                                      ),
                                      counterText: "", // Hides character counter
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 20),

                              Text(
                                '- Add Details -',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 15),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                child: SizedBox(
                                  height: 400, // Fixed height to fit 2 lines
                                  child: TextField(
                                    //focusNode: _focusNode,
                                    controller: _detailsController,
                                    style: TextStyle(
                                      color: Colors.white,
                                      overflow: TextOverflow.ellipsis, // Adds "..." if text overflows
                                    ),
                                    maxLines: 20, // Strictly limits to 2 lines
                                    maxLength: 400, // Prevents excessive typing
                                    onEditingComplete: () {
                                      SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack);
                                    },
                                    decoration: InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 20,
                                        horizontal: 10,
                                      ),
                                      filled: true,
                                      fillColor: Color(0xFF212432),
                                      prefixIcon: Icon(
                                        Icons.text_fields_outlined,
                                        color: Colors.white,
                                        size: 24,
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
                                      labelText: 'Offer Brief Description',
                                      //hintText: 'Max 100 chars, 2 lines', // Hint to guide users
                                      hintStyle: TextStyle(color: Colors.white54),
                                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                                      labelStyle: TextStyle(color: Colors.white54),
                                      floatingLabelStyle: TextStyle(
                                        color: Color(0xFF8EBBFF),
                                      ),
                                      counterText: "", // Hides character counter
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
                                          //---------------------------facebook validation start
                                          /*final fbLink = _facebookLinkController.text.trim();

                                          if (!isFacebookLinkValid(fbLink)) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Please enter a valid Facebook link')),
                                            );
                                            return;
                                          }*/
                                          //---------------------------facebook validation end
                                          print('Current user is : $user');//----------------------------------------------------------
                                          addOffer(
                                            //username, profession, city, address, phoneNumber
                                            _usernameController.text,
                                            _professionController.text,
                                            _cityController.text,
                                            _addressController.text,
                                            _phonenumberController.text,
                                            user.email.toString(),
                                            isAvailable = true,
                                            _establishmentController.text,
                                            _offerDescriptionController.text,
                                            _detailsController.text,
                                            _emailController.text,
                                            SlotType,

                                          );
                                          selectedProfession = null;
                                          selectedCity = null;
                                          _professionController.clear();
                                          _cityController.clear();
                                          _addressController.clear();
                                          _phonenumberController.clear();
                                          _usernameController.clear();
                                          _establishmentController.clear();
                                          _offerDescriptionController.clear();
                                          _detailsController.clear();
                                          _emailController.clear();
                                          setState(() {
                                            showOverlay = false;
                                            isOfferSlotAvailable = true;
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
                                            _establishmentController.clear();
                                            _offerDescriptionController.clear();
                                            _detailsController.clear();
                                            _emailController.clear();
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
          ],
        ),
      ),
    );
  }
  //----------------------------------my services button tab
  Widget _buildMyOffersButton(String text) {
    return GestureDetector(
      onTap: () {
        print('Clicked on :  $text' );
        setState(() {
          isMyOffersPressed = true;
          isAllOffersPressed = false;
        });
      },
      child: SizedBox(
        width: 175.0,
        height: 42.0,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
          decoration: BoxDecoration(
            color:  Color(0xFF989898),
            borderRadius: BorderRadius.only(
              //topLeft: Radius.circular(12),
              //topRight: Radius.circular(15),
              bottomRight: Radius.circular(5),
              //bottomRight: Radius.circular(30),
              bottomLeft: Radius.circular(5),
            ),
            border:  Border( bottom:  isMyOffersPressed ?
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
              style: isMyOffersPressed ? TextStyle(
                //color: Color(0xFF212432),
                color:  Color(0xFF8EBBFF),
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
              ) :TextStyle(
                //color: Color(0xFF212432),
                color:  Color(0xFF000000),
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
  Widget _buildAllOffersButton(String text) {
    return GestureDetector(
      onTap: () {

        print('Clicked on :  $text' );
        setState(() {
          isMyOffersPressed = false;
          isAllOffersPressed = true;
        });

      },
      child: SizedBox(
        width: 175.0,
        height: 42.0,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
          decoration: BoxDecoration(
            color:  Color(0xFF989898),
            borderRadius: BorderRadius.only(
              //topLeft: Radius.circular(15),
              //topRight: Radius.circular(12),
              //bottomRight: Radius.circular(30),
              bottomLeft: Radius.circular(5),
            ),
            border:  Border( bottom:  isAllOffersPressed ?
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
              style: isAllOffersPressed ? TextStyle(
                //color: Color(0xFF212432),
                color:  Color(0xFF8EBBFF),
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
              ) :TextStyle(
                //color: Color(0xFF212432),
                color:  Color(0xFF101010),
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

  Widget _buildMyOfferSlot() {

    return SizedBox(
      height: MediaQuery.of(context).size.height * .83,
      child: StreamBuilder(
        stream: OfferSlot.where('email', isEqualTo: user.email.toString()).snapshots(),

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
                          if (!isMyOffersPressed) {
                            setState(() {
                              isMyOffersPressed = true;
                            },);
                          }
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
                                    // SizedBox(height: 5),
                                    // GestureDetector(
                                    //   onTap: () {
                                    //     final CurrentDoc = FirebaseFirestore
                                    //         .instance.collection('OfferSlots')
                                    //         .doc(doc.id);
                                    //     CurrentDoc.update({
                                    //       'availability': !doc['availability']
                                    //     });
                                    //     setState(() {
                                    //       isAvailable = !isAvailable;
                                    //     });
                                    //   },
                                    //   child: Center(
                                    //     child: Container(
                                    //       width: 120,
                                    //       height: 30,
                                    //       decoration: BoxDecoration(
                                    //         color: Color(0xB20B0C11),
                                    //         borderRadius: BorderRadius.circular(
                                    //             15.0),
                                    //         border: Border(
                                    //           left: BorderSide(
                                    //               color: Color(0xFF8EBBFF),
                                    //               width: 1.0),
                                    //           right: BorderSide(
                                    //               color: Color(0xFF8EBBFF),
                                    //               width: 1.5),
                                    //         ),
                                    //       ),
                                    //       child: Center(
                                    //         child: doc['availability']
                                    //             ? Text(
                                    //           'Available',
                                    //           style: TextStyle(
                                    //               color: Color(0xFF6DFF88),
                                    //               fontSize: 15.0),
                                    //         )
                                    //             : Text(
                                    //           'Occupied',
                                    //           style: TextStyle(
                                    //               color: Color(0xFFC3133C),
                                    //               fontSize: 15.0),
                                    //         ),
                                    //       ),
                                    //     ),
                                    //   ),
                                    // ),
                                    SizedBox(height: 20),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          20, 0, 0, 0),
                                      child: Row(
                                        children: [
                                          Text(
                                            'User/Entity : ',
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
                                    SizedBox(height: 5),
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
                                      padding: EdgeInsets.fromLTRB(0, 0, 0, 25),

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
                                                child: Text('Add Images',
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
                                            final CurrentDoc = FirebaseFirestore
                                                .instance.collection(
                                                'OfferSlots').doc(doc.id);
                                            CurrentDoc.delete();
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
                                                child: Text('Add Links',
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

  Widget _buildAllOfferSlot() {
    Query<Map<String, dynamic>> query =
    FirebaseFirestore.instance.collection('OfferSlots');

    if (widget.professionFilter != null && widget.professionFilter!.isNotEmpty) {
      query = query.where('profession', isEqualTo: widget.professionFilter);
    }

    if (widget.cityFilter != null && widget.cityFilter!.isNotEmpty) {
      query = query.where('city', isEqualTo: widget.cityFilter);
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
            future: getFavoriteSlots(user.email.toString()),
            builder: (context, favSnap) {
              if (!favSnap.hasData) {
                return const Center(
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final favoriteIds = favSnap.data!;
              final docs = snapshot.data!.docs;

              if (docs.isEmpty) {
                return const Center(child: Text('no Offer available'));
              }

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 150),
                itemCount: docs.length , // Added +1 for extra space
                itemBuilder: (ctx, i) {
                  // Return empty space for the last item
                  if (i == docs.length) {
                    return SizedBox(height: 100); // Adjust height as needed
                  }

                  final doc = docs[i];
                  final isFav = favoriteIds.contains('${user.email}_${doc.id}');
                  final data = doc.data()!;

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(5, 10, 5, 5),
                    child: SizedBox(
                      width: double.infinity,
                      height: 400.0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(27),
                          color: const Color(0xFF171923).withOpacity(.65),
                          border: const Border(
                            left: BorderSide(color: Color(0xFF8EBBFF), width: .5),
                            right: BorderSide(color: Color(0xFF8EBBFF), width: .5),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(2, 0, 0, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              const SizedBox(height: 5),
                              // Center(
                              //   child: Container(
                              //     width: 120,
                              //     height: 30,
                              //     decoration: BoxDecoration(
                              //       color: const Color(0xB20B0C11),
                              //       borderRadius: BorderRadius.circular(15),
                              //       border: const Border(
                              //         left: BorderSide(color: Color(0xFF8EBBFF), width: 1),
                              //         right: BorderSide(color: Color(0xFF8EBBFF), width: 1.5),
                              //       ),
                              //     ),
                              //     // child: Center(
                              //     //   child: data['availability'] == true
                              //     //       ? const Text('Available', style: TextStyle(color: Color(0xFF6DFF88)))
                              //     //       : const Text('Occupied', style: TextStyle(color: Color(0xFFC3133C))),
                              //     // ),
                              //   ),
                              // ),
                              const SizedBox(height: 20),
                              _buildInfoRow('User/Entity :', data['username'], Colors.white, Color(0xFF8EBBFF)),
                              const SizedBox(height: 5),
                              _buildInfoRow('Profession :', data['profession'], Color(0xFFF79E1B), Color(0xFF8EBBFF)),
                              const SizedBox(height: 3),
                              _buildInfoRow('Phone number:', data['phone number'], Colors.white, Color(0xFF8EBBFF)),
                              const SizedBox(height: 3),
                              _buildInfoRow('Establishment :', data['establishment'], Colors.white, Color(0xFF8EBBFF)),
                              const SizedBox(height: 3),
                              _buildInfoRow('Email :', data['offer_email'], Colors.white, Color(0xFF8EBBFF)),
                              const SizedBox(height: 2),
                              _buildInfoRow('City :', data['city'], Colors.white, Color(0xFF8EBBFF)),
                              const SizedBox(height: 3),
                              const Padding(
                                padding: EdgeInsets.only(left: 20),
                                child: Text('Address:', style: TextStyle(color: Color(0xFF8EBBFF),fontSize : 17)),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 20, bottom: 0),
                                child: Text(data['address'], style: const TextStyle(color: Colors.white)),
                              ),
                              const SizedBox(height: 8),
                              const Padding(
                                padding: EdgeInsets.only(left: 20),
                                child: Text('Offer :', style: TextStyle(color: Color(0xFFF79E1B),fontSize : 17)),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 20, bottom: 25,right: 5),
                                child: Text(data['offer_description'], style: const TextStyle(color: Colors.white,fontSize : 17)),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildActionButton('details', () {
                                    showDialog(
                                      context: context,
                                      builder: (ctx) => AlertDialog(

                                        title: const Text('details'),
                                        content: Text(data['details'] ?? 'No details available'),
                                        actions: [

                                          TextButton(

                                            onPressed: () => Navigator.of(ctx).pop(),
                                            child: const Text('Close'),

                                          ),
                                        ],
                                      ),
                                    ) ;
                                  }),
                                  GestureDetector(
                                    onTap: () async {
                                      final favRef = FirebaseFirestore.instance
                                          .collection('favorites')
                                          .doc('${user.email}_${doc.id}');
                                      if (isFav) {
                                        await favRef.delete();
                                      } else {
                                        await favRef.set({
                                          ...data,
                                          'email': user.email,
                                        });
                                      }
                                      setState(() {});
                                    },
                                    child: Container(
                                      width: 100,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(30),
                                        border: Border.all(color: isFav ? Colors.orange : Colors.grey),
                                      ),
                                      child: Center(
                                        child: Icon(Icons.star, color: isFav ? Colors.orange : Colors.grey),
                                      ),
                                    ),
                                  ),
                                  _buildActionButton('Links', () {/*...*/}),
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




// Helper to build a label + value row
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

// Helper to build your circular action buttons
  Widget _buildActionButton(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        height: 40,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), color: const Color(0xFF373C53)),
        child: Center(child: Text(text, style: const TextStyle(color: Colors.white))),
      ),
    );
  }



  bool isFacebookLinkValid(String link) {
    return link.startsWith("https://www.facebook.com/");
  }


  Widget serviceSlotStatus() {
    return Center(
      child: Text(
        '- No Offers Found -',
        style: TextStyle(
          fontSize: 17,
          color: Colors.white, // Change color as needed
        ),
      ),
    );
  }
  void getOfferSlotInfo (){

  }
  void HighlightSelectedPage (){

  }
}
