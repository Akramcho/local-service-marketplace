import 'dart:async';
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

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final user = FirebaseAuth.instance.currentUser!;

  List<String> professionList = [];
  List<String> cityList = [];
  String? _selectedProfession;
  String? _selectedCity;

  final _usernameController = TextEditingController();
  final _phonenumberController = TextEditingController();

  bool _isEditable = true;

  @override
  void initState() {
    super.initState();
    _loadProfessions();
    _loadCities();
    _loadProfile();
  }

  Future<void> _loadProfessions() async {
    final doc = await FirebaseFirestore.instance
        .collection('list_of_professions')
        .doc('G2FpMCN7RRR4SXYLcwn7')
        .get();
    if (doc.exists) {
      professionList = List<String>.from(doc.data()!['profession'] ?? []);
      setState(() {});
    }
  }

  Future<void> _loadCities() async {
    final doc = await FirebaseFirestore.instance
        .collection('list_of_cities')
        .doc('KapKzNlvZ3mViMFr000h')
        .get();
    if (doc.exists) {
      cityList = List<String>.from(doc.data()!['city'] ?? []);
      setState(() {});
    }
  }

  Future<void> _loadProfile() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    if (doc.exists) {
      final data = doc.data()!;
      _usernameController.text = data['username'] ?? '';
      _phonenumberController.text = data['phone'] ?? '';
      _selectedProfession = (data['profession'] as String?)?.isNotEmpty == true
          ? data['profession']
          : null;
      _selectedCity = (data['city'] as String?)?.isNotEmpty == true
          ? data['city']
          : null;
      _isEditable = false;
      setState(() {});
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final data = {
      'username': _usernameController.text.trim(),
      'profession': _selectedProfession ?? '',
      'city': _selectedCity ?? '',
      'phone': _phonenumberController.text.trim(),
    };
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set(data, SetOptions(merge: true));
    _isEditable = false;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved successfully')),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _phonenumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fillColor = _isEditable ? const Color(0xFF212432) : Colors.grey.shade800;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('Profile', style: TextStyle(color: Colors.white)),
        leading: const BackButton(color: Colors.white),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF212432), Color(0xFF0B0C11)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(16, kToolbarHeight + 40, 16, 16),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              children: [
                ProfilePicture(),
                const SizedBox(height: 20),
                ProfileName(),
                const SizedBox(height: 30),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _usernameController,
                        enabled: _isEditable,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Username',
                          filled: true,
                          fillColor: fillColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        validator: (v) => v?.trim().isEmpty == true
                            ? 'Enter username'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownSearch<String>(
                        enabled: _isEditable,
                        items: professionList,
                        selectedItem: _selectedProfession,
                        popupProps: PopupProps.menu(
                          constraints:
                          const BoxConstraints(maxHeight: 200),
                          itemBuilder: (context, item, isSelected) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF212432),
                              child: Text(item,
                                  style: const TextStyle(color: Colors.white)),
                            );
                          },
                        ),
                        dropdownDecoratorProps:
                        DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: 'Profession',
                            filled: true,
                            fillColor: fillColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          baseStyle: const TextStyle(color: Colors.white),
                        ),
                        onChanged: (v) => _selectedProfession = v,
                        validator: (v) => _isEditable && (v == null)
                            ? 'Choose a profession'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownSearch<String>(
                        enabled: _isEditable,
                        items: cityList,
                        selectedItem: _selectedCity,
                        popupProps: PopupProps.menu(
                          constraints:
                          const BoxConstraints(maxHeight: 200),
                          itemBuilder: (context, item, isSelected) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF212432),
                              child: Text(item,
                                  style: const TextStyle(color: Colors.white)),
                            );
                          },
                        ),
                        dropdownDecoratorProps:
                        DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: 'City',
                            filled: true,
                            fillColor: fillColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          baseStyle: const TextStyle(color: Colors.white),
                        ),
                        onChanged: (v) => _selectedCity = v,
                        validator: (v) => _isEditable && (v == null)
                            ? 'Choose a city'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phonenumberController,
                        enabled: _isEditable,
                        keyboardType: TextInputType.number,
                        maxLength: 10,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Phone Number',
                          filled: true,
                          fillColor: fillColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: (v) => _isEditable && v?.trim().isEmpty == true
                            ? 'Enter phone number'
                            : null,
                      ),
                      const SizedBox(height: 30),
                      if (_isEditable)
                        ElevatedButton(
                          onPressed: _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8EBBFF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 32),
                          ),
                          child: const Text('Save Profile'),
                        )
                      else
                        ElevatedButton(
                          onPressed: () {
                            _isEditable = true;
                            setState(() {});
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 32),
                          ),
                          child: const Text('Modify Profile'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
