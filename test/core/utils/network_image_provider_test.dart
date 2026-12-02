import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gapino_chat/core/utils/network_image_provider.dart';

void main() {
  group('networkImageProvider', () {
    test('returns null for empty and non-network URLs', () {
      expect(networkImageProvider(null), isNull);
      expect(networkImageProvider('  '), isNull);
      expect(networkImageProvider('file:///'), isNull);
    });

    test('returns a network image for an HTTP URL', () {
      expect(
        networkImageProvider('https://example.com/avatar.jpg'),
        isA<NetworkImage>(),
      );
    });
  });
}
