import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

enum FieldSalesRole { salesExecutive, manager }

extension FieldSalesRoleLabel on FieldSalesRole {
  String get label => switch (this) {
        FieldSalesRole.salesExecutive => 'Sales Executive',
        FieldSalesRole.manager => 'Manager',
      };
}

class FieldSalesAuthUser {
  const FieldSalesAuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final FieldSalesRole role;
}

class _CredentialRecord {
  const _CredentialRecord({
    required this.user,
    required this.passwordHash,
    required this.salt,
  });

  final FieldSalesAuthUser user;
  final String passwordHash;
  final String salt;
}

class FieldSalesAuthRepository {
  FieldSalesAuthRepository() {
    _records.addAll([
      _CredentialRecord(
        user: const FieldSalesAuthUser(
          id: 'demo-sales',
          name: 'Alex Rivera',
          email: 'alex@fieldsales.demo',
          role: FieldSalesRole.salesExecutive,
        ),
        passwordHash: _hashPassword('Sales@123', 'demo-sales-salt'),
        salt: 'demo-sales-salt',
      ),
      _CredentialRecord(
        user: const FieldSalesAuthUser(
          id: 'demo-manager',
          name: 'Jordan Lee',
          email: 'jordan@fieldsales.demo',
          role: FieldSalesRole.manager,
        ),
        passwordHash: _hashPassword('Manager@123', 'demo-manager-salt'),
        salt: 'demo-manager-salt',
      ),
    ]);
  }

  final List<_CredentialRecord> _records = [];
  final Map<String, int> _failedAttempts = {};
  final Map<String, DateTime> _lockedUntil = {};

  FieldSalesAuthUser? login({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final lockoutEnds = _lockedUntil[normalizedEmail];
    if (lockoutEnds != null && lockoutEnds.isAfter(DateTime.now())) {
      return null;
    }
    if (lockoutEnds != null) {
      _lockedUntil.remove(normalizedEmail);
      _failedAttempts.remove(normalizedEmail);
    }

    for (final record in _records) {
      if (record.user.email == normalizedEmail &&
          record.passwordHash == _hashPassword(password, record.salt)) {
        _failedAttempts.remove(normalizedEmail);
        return record.user;
      }
    }

    final attempts = (_failedAttempts[normalizedEmail] ?? 0) + 1;
    _failedAttempts[normalizedEmail] = attempts;
    if (attempts >= 5) {
      _lockedUntil[normalizedEmail] = DateTime.now().add(
        const Duration(minutes: 5),
      );
    }
    return null;
  }

  String register({
    required String name,
    required String email,
    required String password,
    required FieldSalesRole role,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    if (_records.any((record) => record.user.email == normalizedEmail)) {
      return 'An account already exists for this email.';
    }

    final salt = _newSalt();
    final user = FieldSalesAuthUser(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      role: role,
    );
    _records.add(
      _CredentialRecord(
        user: user,
        passwordHash: _hashPassword(password, salt),
        salt: salt,
      ),
    );
    return '';
  }

  static String _newSalt() {
    final values = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    return base64UrlEncode(values);
  }

  static String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }
}
