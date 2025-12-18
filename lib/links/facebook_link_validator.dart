class LinkValidator {
  /// Validates that the URL contains a valid Facebook domain
  /// (https://www.facebook.com/ or its variations)
  static bool isValidFacebookDomain(String url) {
    url = url.trim().toLowerCase();
    final domainPattern = r'^(https?:\/\/)?(www\.)?(facebook|fb)\.com\/';

    return RegExp(domainPattern, caseSensitive: false).hasMatch(url);
  }
}