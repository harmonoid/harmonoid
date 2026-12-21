import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import 'package:harmonoid/features/update/models/github_release.dart';

/// {@template release_get}
///
/// ReleaseGet
/// ----------
///
/// {@endtemplate}
class ReleaseGet {
  static const String kLatest = 'latest';

  Future<GithubRelease?> call({String tagName = kLatest}) async {
    try {
      final response = await http.get(Uri.https('api.github.com', '/repos/harmonoid/harmonoid/releases/${tagName == kLatest ? kLatest : 'tags/$tagName'}'));
      if (response.statusCode == 404) throw const ReleaseGetNotFoundException();
      if (response.statusCode != 200) return null;
      final body = json.decode(utf8.decode(response.bodyBytes));
      return GithubRelease.fromJson(body);
    } on ReleaseGetNotFoundException {
      rethrow;
    } catch (exception, stacktrace) {
      debugPrint(exception.toString());
      debugPrint(stacktrace.toString());
    }
    return null;
  }
}

class ReleaseGetNotFoundException implements Exception {
  const ReleaseGetNotFoundException();
}
