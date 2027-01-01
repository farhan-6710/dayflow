import 'dart:convert';

import 'package:http/http.dart' as http;

/// One row or answer of the API.
typedef Json = Map<String, dynamic>;

const _somethingWentWrong = 'Something went wrong. Please try again.';

/// A request that failed, with a message the screen can show.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// For a request that got no answer at all.
const serverNotReached = ApiException(
  "Couldn't reach the server. Check your connection and try again.",
);

/// What to show for a failed call: the server's own message when there is one.
String errorMessage(Object error) =>
    error is ApiException ? error.message : _somethingWentWrong;

/// The JSON of an answer. A failed one throws the server's own message.
Object? readAnswer(http.Response answer) {
  final Object? data;
  try {
    data = jsonDecode(utf8.decode(answer.bodyBytes));
  } on FormatException {
    // Not our server, such as a Wi-Fi sign-in page
    throw const ApiException('The server did not answer. Try again.');
  }
  if (answer.statusCode < 400) return data;
  final message = data is Json ? data['error'] : null;
  throw ApiException(message is String ? message : _somethingWentWrong);
}
