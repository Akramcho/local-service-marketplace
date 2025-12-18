import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Add this import
import 'package:servicespot/pages/favorites_page.dart';
// import 'package:servicespot/pages/notifications_page.dart';
import 'package:servicespot/pages/profile_page.dart';
import 'package:servicespot/pages/services_page.dart';
import 'package:servicespot/pages/profile_page.dart';
import 'filter_page.dart';
import 'offers_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/services.dart';

import '../secondary_scripts/profile_picture.dart';
import '../secondary_scripts/profile_name.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProfilePage());
}

class LeadPage extends StatefulWidget {
  const LeadPage({super.key});

  @override
  State<LeadPage> createState() => _LeadPageState();
}

class _LeadPageState extends State<LeadPage> {
  final _formKey = GlobalKey<FormState>();
  final user = FirebaseAuth.instance.currentUser!;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;
  List<String> professionList = [];
  List<String> cityList       = [];
  String? _selectedProfession;
  String? _selectedCity;

  final _usernameController   = TextEditingController();
  final _phonenumberController = TextEditingController();

  bool _isEditable = true;

  @override
  void initState() {
    super.initState();
    _loadProfessions();
    _loadCities();
    _loadProfile();
    // Hide the system navigation bar when the page initializes
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }
  Future<void> _loadProfessions() async {
    final doc = await FirebaseFirestore.instance
        .collection('list_of_professions')
        .doc('G2FpMCN7RRR4SXYLcwn7')
        .get();
    if (doc.exists) {
      setState(() {
        professionList = List<String>.from(doc.data()!['profession'] ?? []);
      });
    }
  }
  Future<void> _loadCities() async {
    final doc = await FirebaseFirestore.instance
        .collection('list_of_cities').doc('KapKzNlvZ3mViMFr000h').get();
    if (doc.exists) {
      setState(() {
        cityList = List<String>.from(doc.data()!['city'] ?? []);
      });
    }
  }
  Future<void> _loadProfile() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        _usernameController.text    = data['username'] ?? '';
        _phonenumberController.text = data['phone']    ?? '';
        _selectedProfession         = (data['profession'] as String?)?.isNotEmpty == true
            ? data['profession']
            : null;
        _selectedCity               = (data['city'] as String?)?.isNotEmpty == true
            ? data['city']
            : null;
        _isEditable = false;
      });
    }
  }
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final data = {
      'username'  : _usernameController.text.trim(),
      'profession': _selectedProfession ?? '',
      'city'      : _selectedCity       ?? '',
      'phone'     : _phonenumberController.text.trim(),
    };
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set(data, SetOptions(merge: true));
    setState(() {
      _isEditable = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('saved successfully')),
    );
  }
  @override
  void dispose() {
    // Restore system UI when the page is disposed
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _usernameController.dispose();
    _phonenumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fillColor = _isEditable ? const Color(0xFF212432) : Colors.grey.shade800;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Color(0xFF0A0C10),
        appBar: AppBar(
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFFFFFFF),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          backgroundColor: Color(0xFF1E232F),
          title: Text('Service Spot', style: TextStyle(color: Colors.black)),
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.menu, color: Colors.grey),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          actions: [
            // IconButton(
            //   icon: Icon(Icons.notifications_none, color: Colors.white),
            //   onPressed: () => print('Notifications opened'),
            // ),
            IconButton(
                icon: Icon(Icons.search, color: Colors.grey),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FilterPage()),
                  );
                }
            ),
          ],
          bottom: TabBar(
            indicatorColor: Color(0xFF8EBBFF),
            indicatorWeight: 3,
            labelColor: Color(0xFF8EBBFF),
            unselectedLabelColor: Colors.white,
            tabs: [



              Tab(icon: Icon(Icons.star_border, color: Colors.grey,),child: Text('Favorite',style: TextStyle(
          color: Colors.blue,),),),
              Tab(icon: Icon(Icons.home_repair_service, color: Colors.grey,),child: Text('Service',style: TextStyle(
                color: Colors.blue,),),),
              Tab(icon: Icon(Icons.handshake_outlined,color: Colors.grey,), child: Text('Offer',style: TextStyle(
                color: Colors.blue,),),),
              Tab(icon: Icon(Icons.notifications_none,color: Colors.grey,),child: Text('Notifs',style: TextStyle(
                color: Colors.blue,),),),
            ],
          ),
          elevation: 20,
          titleSpacing: 20,
        ),
        drawer: _buildDrawer(),
        body: TabBarView(
          children: [
            FavoritesPage(),
            ServicesPage(),
            OffersPage(),
            ProfilePage(),

          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    final user = FirebaseAuth.instance.currentUser!;
    final displayName = _usernameController.text.isNotEmpty
        ? _usernameController.text
        : 'username';

    return Drawer(
      width: 280,
      backgroundColor: const Color(0xFF0B0C11),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // <-- replace DrawerHeader with a shorter Container
          Container(
            height: 200, // shrink this until it no longer overflows
            color: const Color(0xFF1A1C22),
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfilePicture(),
                  const SizedBox(height: 12),
                  Text(
                    displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email ?? '',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12), // a little breathing room

          ListTile(
            leading: const Icon(Icons.person, color: Colors.white),
            title: const Text('Profile', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const ProfilePage(),
              ));
            },
          ),

          // Settings
          ListTile(
            leading: const Icon(Icons.settings, color: Colors.white),
            title: const Text('Settings', style: TextStyle(color: Colors.white)),
            onTap: () {
              // …your settings action…
            },
          ),

          // Help & Feedback
          ListTile(
            leading: const Icon(Icons.help_outline, color: Colors.white),
            title: const Text('Help & Feedback', style: TextStyle(color: Colors.white)),
            onTap: () {
              // …your feedback action…
            },
          ),

          const Spacer(),

          // Log out
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white),
            title: const Text('Log Out', style: TextStyle(color: Colors.white)),
            onTap: () async {
              FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
    );
  }

  Widget _createDrawerItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(text, style: TextStyle(color: Colors.white)),
      onTap: () {
        Navigator.pop(context); // Close drawer
        onTap();
      },
    );
  }

  void _navigateToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
    // If you need to control the TabBarView programmatically:
    // You might need to use a TabController instead of DefaultTabController
  }
}
class AppData with ChangeNotifier {
  String _sharedValue = '';

  String get sharedValue => _sharedValue;

  void updateCity(String newValue) {
    _sharedValue = newValue;
    notifyListeners();
  }
}