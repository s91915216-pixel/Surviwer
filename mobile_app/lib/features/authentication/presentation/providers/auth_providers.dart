import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../../../../core/network/api_client.dart';
import '../../data/repositories/api_auth_repository.dart';
import '../../domain/entities/authenticated_user.dart';

final authRepositoryProvider = Provider<ApiAuthRepository>(
  (ref) => ApiAuthRepository(ref.watch(apiClientProvider)),
);
final authStateProvider = StreamProvider<AuthenticatedUser?>((ref) {
  final api = ref.watch(apiClientProvider);
  final stream = StreamController<AuthenticatedUser?>();
  Future<void> refresh() async {
    final user = await api.readCachedUser();
    final token = await api.readAccessToken();
    if (stream.isClosed) return;
    stream.add(
      user == null || token == null
          ? null
          : AuthenticatedUser(
              id: user['id'].toString(),
              email: user['email']?.toString() ?? '',
              displayName: user['name']?.toString(),
            ),
    );
  }

  sessionRevision.addListener(refresh);
  ref.onDispose(() {
    sessionRevision.removeListener(refresh);
    stream.close();
  });
  refresh();
  return stream.stream;
});
