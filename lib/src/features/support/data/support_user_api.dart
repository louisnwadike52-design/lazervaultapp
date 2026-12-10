import 'dart:convert';

import 'package:lazervault/core/services/secure_storage_service.dart';

import 'support_api.dart';
import 'support_desk_api.dart'; // DeskForbidden
import 'support_user_models.dart';

/// Client for the agent USER DIRECTORY — the PII-safe lookup an agent uses to
/// find who they are talking to and open a profile. Calls the same admin-gateway
/// support path as the desk (`/api/v1/admin/support/...`), so it rides the same
/// gateway origin, Authorization header and support-role gate; support-service's
/// gateway re-checks the role on every request.
class SupportUserApi {
  final SupportApi _api;
  SupportUserApi(SecureStorageService storage) : _api = SupportApi(storage);

  /// Search users by name / username / email / phone. An empty [query] browses
  /// the newest users, so the directory is useful before anything is typed.
  /// [page] is 1-based.
  Future<SupportUserPage> search(
    String query, {
    int page = 1,
    int perPage = 25,
  }) async {
    final q = Uri.encodeQueryComponent(query.trim());
    final res = await _api.rawGet(
      '/api/v1/admin/support/users?query=$q&page=$page&per_page=$perPage',
    );
    if (res.statusCode == 403) throw const DeskForbidden();
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Could not search users (${res.statusCode})');
    }
    final body = jsonDecode(res.body);
    return SupportUserPage.fromJson(
        body is Map<String, dynamic> ? body : const {});
  }

  /// One user's safe profile.
  Future<SupportUser> detail(String userId) async {
    final res = await _api.rawGet('/api/v1/admin/support/users/$userId');
    if (res.statusCode == 403) throw const DeskForbidden();
    if (res.statusCode == 404) throw Exception('That user was not found');
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Could not load that user (${res.statusCode})');
    }
    final body = jsonDecode(res.body);
    final u = (body is Map && body['user'] is Map<String, dynamic>)
        ? body['user'] as Map<String, dynamic>
        : <String, dynamic>{};
    return SupportUser.fromJson(u);
  }
}
