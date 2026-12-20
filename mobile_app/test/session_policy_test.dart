import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/features/authentication/domain/entities/session_policy.dart';

void main() {
  final now = DateTime.utc(2026, 12, 20, 12);
  Map<String, dynamic> user({
    String role = 'user',
    bool active = true,
    String approval = 'approved',
    Duration age = const Duration(hours: 1),
  }) => {
    'role': role,
    'is_active': active,
    'approval_status': approval,
    '_validated_at': now.subtract(age).toIso8601String(),
  };
  test(
    'offline access requires a token, active known role and recent server validation',
    () {
      expect(SessionPolicy.permitsOffline(user(), 'token', now), isTrue);
      expect(
        SessionPolicy.permitsOffline(user(role: 'surveyor'), 'token', now),
        isTrue,
      );
      expect(SessionPolicy.permitsOffline(user(), null, now), isFalse);
      expect(SessionPolicy.permitsOffline(user(), '', now), isFalse);
      expect(SessionPolicy.permitsOffline(null, 'token', now), isFalse);
      expect(
        SessionPolicy.permitsOffline(user(active: false), 'token', now),
        isFalse,
      );
      expect(
        SessionPolicy.permitsOffline(user(role: 'admin'), 'token', now),
        isFalse,
      );
      expect(
        SessionPolicy.permitsOffline(user(role: 'unknown'), 'token', now),
        isFalse,
      );
      expect(
        SessionPolicy.permitsOffline(
          user(role: 'surveyor', approval: 'pending'),
          'token',
          now,
        ),
        isFalse,
      );
    },
  );
  test(
    'expiry and future timestamps cannot extend the offline authorization window',
    () {
      expect(
        SessionPolicy.permitsOffline(
          user(age: const Duration(hours: 8)),
          'token',
          now,
        ),
        isFalse,
      );
      expect(
        SessionPolicy.permitsOffline(
          user(age: const Duration(hours: 7, minutes: 59)),
          'token',
          now,
        ),
        isTrue,
      );
      expect(
        SessionPolicy.permitsOffline(
          user(age: const Duration(seconds: -1)),
          'token',
          now,
        ),
        isFalse,
      );
      expect(
        SessionPolicy.permitsOffline(
          {'role': 'user', 'is_active': true},
          'token',
          now,
        ),
        isFalse,
      );
    },
  );
}
