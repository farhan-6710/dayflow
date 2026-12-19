import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:dayflow/services/api_exception.dart';
import 'package:dayflow/services/session_store.dart';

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
  throw ApiException(
    message is String ? message : 'Something went wrong. Please try again.',
  );
}
