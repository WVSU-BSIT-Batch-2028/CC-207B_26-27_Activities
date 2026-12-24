import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/pick.dart';
import 'api_exception.dart';

const cmsSpace = String.fromEnvironment('CMS_SPACE');
const cmsToken = String.fromEnvironment('CMS_TOKEN');

abstract interface class PickSource {
  Future<List<Pick>> fetchPicks();
}

class ContentfulPickSource implements PickSource {
  @override
  Future<List<Pick>> fetchPicks() async {
    final uri = Uri.https(
      'cdn.contentful.com',
      '/spaces/$cmsSpace/environments/master/entries',
      {'content_type': 'pick', 'order': 'sys.createdAt', 'limit': '100'},
    );
    final response = await http
        .get(uri, headers: {'Authorization': 'Bearer $cmsToken'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw ApiException('Contentful answered ${response.statusCode}.');
    }
    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final items = json['items'] as List<dynamic>;
    return [
      for (final item in items)
        Pick.fromJson(
          (item as Map<String, dynamic>)['fields'] as Map<String, dynamic>,
        ),
    ];
  }
}
