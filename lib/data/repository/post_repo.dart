import 'dart:convert';

import 'package:arimac_assignment/data/models/post_model.dart';
import 'package:http/http.dart' as http;

class PostRepo {
  static const String _url = 'https://jsonplaceholder.typicode.com';
  static const int _limit = 15;

  Future<List<PostModel>> getPosts() async {
    final uri = Uri.parse('$_url/posts?_limit=$_limit');
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      List<dynamic> responseData = json.decode(response.body);
      return responseData
          .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw HttpException('Error retreviing data: ${response.statusCode}');
    }
  }
}

class HttpException implements Exception {
  final String message;
  const HttpException(this.message);

  @override
  String toString() => 'HttpClient: $message';
}
