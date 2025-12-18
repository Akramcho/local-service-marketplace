import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:servicespot/pages/services_page.dart';
import 'package:servicespot/pages/offers_page.dart';
import 'package:dropdown_search/dropdown_search.dart';

class FilterPage extends StatefulWidget {
  const FilterPage({Key? key}) : super(key: key);

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  String _searchType = 'ServiceSlots';
  List<String> _professions = [];
  List<String> _cities = [];
  String? _selectedProfession;
  String? _selectedCity;

  @override
  void initState() {
    super.initState();
    _loadFilters();
  }

  Future<void> _loadFilters() async {
    final profDoc = await FirebaseFirestore.instance
        .collection('list_of_professions')
        .doc('G2FpMCN7RRR4SXYLcwn7')
        .get();
    final cityDoc = await FirebaseFirestore.instance
        .collection('list_of_cities')
        .doc('KapKzNlvZ3mViMFr000h')
        .get();

    setState(() {
      if (profDoc.exists) {
        _professions = List<String>.from(profDoc.data()!['profession'] ?? []);
      }
      if (cityDoc.exists) {
        _cities = List<String>.from(cityDoc.data()!['city'] ?? []);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool canFilter = (_selectedProfession != null) || (_selectedCity != null);
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C10),
      appBar: AppBar(
        title: const Text(
          'Search & Filter',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF212432),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Type Dropdown
            DropdownButtonFormField<String>(
              value: _searchType,
              decoration: InputDecoration(
                labelText: '',
                filled: true,
                fillColor: const Color(0xFF212432),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: const BorderSide(color: Colors.grey, width: 1.0), // Grey border
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: const BorderSide(color: Colors.grey, width: 1.0), // Grey border
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: const BorderSide(color: Colors.grey, width: 1.0), // Grey border
                ),
              ),
              dropdownColor: const Color(0xFF212432), // Dark background for dropdown
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white), // Yellow arrow
              items: const [
                DropdownMenuItem(
                  value: 'ServiceSlots',
                  child: Text('Services', style: TextStyle(color: Colors.white)),
                ),
                DropdownMenuItem(
                  value: 'OfferSlots',
                  child: Text('Offers', style: TextStyle(color: Colors.white)),
                ),
              ],
              onChanged: (v) => setState(() => _searchType = v!),
            ),

            const SizedBox(height: 16),

            // Profession Dropdown
            DropdownSearch<String>(
              items: _professions,
              selectedItem: _selectedProfession,
              dropdownDecoratorProps: DropDownDecoratorProps(
                dropdownSearchDecoration: InputDecoration(
                  labelText: 'Profession',
                  filled: true,
                  fillColor: const Color(0xFF212432),
                  labelStyle: TextStyle(color: Colors.white),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: const BorderSide(color: Colors.grey), // Grey border
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: const BorderSide(color: Colors.grey), // Grey border
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: const BorderSide(color: Colors.grey), // Grey border
                  ),
                ),
                baseStyle: const TextStyle(color: Colors.white),
              ),
              popupProps: PopupProps.menu(
                constraints: const BoxConstraints(maxHeight: 200),
                menuProps: MenuProps(
                  backgroundColor: const Color(0xFF212432), // Dark background
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: Colors.grey), // Grey border
                  ),
                ),
                itemBuilder: (context, item, isSelected) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    color: isSelected ? const Color(0xFF8EBBFF) : Colors.transparent,
                    child: Text(
                      item,
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                },
              ),
              dropdownButtonProps: const DropdownButtonProps(
                icon: Icon(Icons.arrow_drop_down, color: Colors.white), // Yellow arrow
              ),
              onChanged: (v) => setState(() => _selectedProfession = v),
            ),

            const SizedBox(height: 12),

            // City Dropdown
            DropdownSearch<String>(
              items: _cities,
              selectedItem: _selectedCity,
              dropdownDecoratorProps: DropDownDecoratorProps(
                dropdownSearchDecoration: InputDecoration(
                  labelText: 'City',
                  labelStyle: TextStyle(color: Colors.white),
                  filled: true,
                  fillColor: const Color(0xFF212432),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: const BorderSide(color: Colors.grey), // Grey border
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: const BorderSide(color: Colors.grey), // Grey border
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: const BorderSide(color: Colors.grey), // Grey border
                  ),
                ),
                baseStyle: const TextStyle(color: Colors.white),
              ),
              popupProps: PopupProps.menu(
                constraints: const BoxConstraints(maxHeight: 200),
                menuProps: MenuProps(
                  backgroundColor: const Color(0xFF212432), // Dark background
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: Colors.grey), // Grey border
                  ),
                ),
                itemBuilder: (context, item, isSelected) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    color: isSelected ? const Color(0xFF8EBBFF) : Colors.transparent,
                    child: Text(
                      item,
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                },
              ),
              dropdownButtonProps: const DropdownButtonProps(
                icon: Icon(Icons.arrow_drop_down, color: Colors.white), // Yellow arrow
              ),
              onChanged: (v) => setState(() => _selectedCity = v),
            ),

            const SizedBox(height: 24),

            // Filter Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: canFilter ? const Color(0xFF8EBBFF) : Colors.grey,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                foregroundColor: canFilter ? Colors.black : Colors.white, // Text color changes based on state
              ),
              onPressed: canFilter
                  ? () {
                if (_searchType == 'ServiceSlots') {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ServicesPage(
                        professionFilter: _selectedProfession,
                        cityFilter: _selectedCity,
                      ),
                    ),
                  );
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => OffersPage(
                        professionFilter: _selectedProfession,
                        cityFilter: _selectedCity,
                      ),
                    ),
                  );
                }
              }
                  : null,
              child: const Text('Filter & Go'),
            ),
          ],
        ),
      ),
    );
  }
}