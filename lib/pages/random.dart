// TextField(
// controller: _emailController,
// keyboardType: TextInputType.emailAddress,
// onChanged: (value) {
// final email = value.trim();
// if (email.isEmpty) {
// setState(() => _errorMessage = null);
// return;
// }
//
// if (!EmailValidator.isValidFormat(email)) {
// setState(() => _errorMessage = 'Invalid email format');
// } else if (EmailValidator.isDisposableEmail(email)) {
// setState(() => _errorMessage = 'Disposable email not allowed');
// } else {
// setState(() => _errorMessage = null);
// }
// },
// decoration: InputDecoration(
// contentPadding: EdgeInsets.fromLTRB(20, 16, 20, 16),
// filled: true,
// fillColor: Colors.white,
// prefixIcon: Icon(
// Icons.email_outlined,
// color: Colors.grey[700],
// ),
// enabledBorder: OutlineInputBorder(
// borderRadius: BorderRadius.all(Radius.circular(25.0)),
// borderSide: BorderSide(color: Colors.transparent),
// ),
// focusedBorder: OutlineInputBorder(
// borderRadius: BorderRadius.all(Radius.circular(25.0)),
// borderSide: BorderSide(
// color: isValidEmail(_emailController.text.trim())
// ? Color(0xFF8EBBFF)
//     : Colors.red,
// width: 2.0
// ),
// ),
// hintText: 'Email',
// errorText: _emailController.text.isNotEmpty &&
// !isValidEmail(_emailController.text.trim())
// ? 'Invalid email format'
// : null,
// ),
// ),