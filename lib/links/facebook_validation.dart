import 'package:flutter/material.dart';

class FacebookDomainValidator {
  static bool isValidFacebookDomain(String url) {
    url = url.trim().toLowerCase();

    // Check if the URL starts with facebook domain (with or without https/www)
    return url.startsWith('https://www.facebook.com/') ||
        url.startsWith('http://www.facebook.com/') ||
        url.startsWith('www.facebook.com/') ||
        url.startsWith('facebook.com/') ||
        url.startsWith('https://facebook.com/') ||
        url.startsWith('http://facebook.com/');
  }
}

class FacebookDomainForm extends StatefulWidget {
  @override
  _FacebookDomainFormState createState() => _FacebookDomainFormState();
}

class _FacebookDomainFormState extends State<FacebookDomainForm> {
  final _linkController = TextEditingController();
  bool _isValid = false;

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
    Padding(
    padding: EdgeInsets.symmetric(horizontal: 5.0),
    child: TextFormField(
    controller: _linkController,
    style: TextStyle(color: Colors.white),
    decoration: InputDecoration(
    labelText: 'Facebook Link',
    hintText: 'https://www.facebook.com/...',
    hintStyle: TextStyle(color: Colors.white54),
    labelStyle: TextStyle(color: Colors.white54),
    prefixIcon: Icon(Icons.link, color: Colors.white),
    filled: true,
    fillColor: Color(0xFF212432),
    border: OutlineInputBorder(),
    enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(25.0)),),
    focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(25.0)),
    borderSide: BorderSide(color: Color(0xFF8EBBFF), width: 1.0),
    ),
    floatingLabelStyle: TextStyle(color: Color(0xFF8EBBFF)),
    /*suffixIcon:  Icon(Icons.check_circle, color: Colors.green)
        : _linkController.text.isNotEmpty
    ? Icon(Icons.error, color: Colors.red)
        : null,*/
    ),
    keyboardType: TextInputType.url,
    onChanged: (value) {
    final isValid = FacebookDomainValidator.isValidFacebookDomain(value);
    setState(() => _isValid = isValid);
    },
    ),
    ),
    SizedBox(height: 20),
    ],
    );
    }

}