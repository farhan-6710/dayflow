import 'package:url_launcher/url_launcher.dart';

/// Opens only http, https and mailto links, as SECURITY.md requires on web.
abstract final class SafeLink {
  static const _schemes = {'http', 'https', 'mailto'};

  /// The link as a URI when it is safe to open, otherwise null.
  static Uri? parse(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null || !_schemes.contains(uri.scheme)) return null;
    return uri.scheme == 'mailto' || uri.host.isNotEmpty ? uri : null;
  }

  /// A form validator for a required web address.
  static String? validate(String? value) =>
      parse(value ?? '') == null ? 'Enter a link starting with https://' : null;

  /// Opens the link in the browser or mail app. Returns false if it couldn't.
  static Future<bool> open(String text) async {
    final uri = parse(text);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
