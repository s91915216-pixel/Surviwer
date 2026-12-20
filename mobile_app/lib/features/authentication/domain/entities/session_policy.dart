abstract final class SessionPolicy {
  static const offlineLifetime = Duration(hours: 8);
  static bool permitsOffline(
    Map<String, dynamic>? user,
    String? token,
    DateTime now,
  ) {
    if (token == null ||
        token.isEmpty ||
        user == null ||
        user['is_active'] != true ||
        !['user', 'surveyor'].contains(user['role']) ||
        (user['role'] == 'surveyor' && user['approval_status'] != 'approved'))
      return false;
    final validated = DateTime.tryParse(
      user['_validated_at']?.toString() ?? '',
    );
    if (validated == null) return false;
    final age = now.toUtc().difference(validated.toUtc());
    return !age.isNegative && age < offlineLifetime;
  }
}
