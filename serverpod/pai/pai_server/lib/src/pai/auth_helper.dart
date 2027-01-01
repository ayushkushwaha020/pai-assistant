import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:serverpod/serverpod.dart';

/// Shared authentication and authorization helpers for PAI ASSISTANT endpoints.
String requireAuthenticatedOrgId(Session session) {
  final auth = session.authenticated;
  if (auth == null) {
    throw Exception('Authentication required. Please sign in first.');
  }
  return 'user-${auth.userIdentifier}';
}

/// Verifies machine-to-machine Desktop <-> Serverpod relay secret.
void verifyRelaySecret(Session session, String relaySecret) {
  final configured = session.passwords['relaySecret'];
  if (configured != null && configured.isNotEmpty) {
    if (relaySecret != configured) {
      throw Exception('Unauthorized Serverpod relay secret.');
    }
    return;
  }
  if (relaySecret.trim().length < 12) {
    throw Exception('Relay secret must be at least 12 characters.');
  }
}

/// Computes a canonical SHA-256 hex digest for EffectProof verification records.
String sha256Hex(String payload) {
  return sha256.convert(utf8.encode(payload)).toString();
}
