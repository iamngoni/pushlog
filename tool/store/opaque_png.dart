//
//  pushlog
//  opaque_png.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Saves a picture without a see-through channel.
///
/// Flutter's own PNGs always have one, and the App Store turns those away
/// even when nothing in them is see-through.
Uint8List opaquePng(ByteData rgba, {required int width, required int height}) {
  final rows = Uint8List((width * 3 + 1) * height);
  var to = 0;
  for (var y = 0; y < height; y++) {
    // Each row is saved as how it differs from the one above it, which
    // leaves almost nothing to save of a flat colour.
    rows[to++] = 2;
    for (var x = 0; x < width; x++) {
      final from = (y * width + x) * 4;
      for (var channel = 0; channel < 3; channel++) {
        final above = y == 0 ? 0 : rgba.getUint8(from + channel - width * 4);
        rows[to++] = rgba.getUint8(from + channel) - above;
      }
    }
  }
  final size = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8)
    ..setUint8(9, 2);
  return (BytesBuilder()
        ..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
        ..add(chunk('IHDR', size.buffer.asUint8List()))
        ..add(chunk('IDAT', ZLibEncoder(level: 9).convert(rows)))
        ..add(chunk('IEND', const [])))
      .takeBytes();
}

Uint8List chunk(String type, List<int> data) {
  final body = [...ascii.encode(type), ...data];
  final length = ByteData(4)..setUint32(0, data.length);
  final check = ByteData(4)..setUint32(0, checksum(body));
  return (BytesBuilder()
        ..add(length.buffer.asUint8List())
        ..add(body)
        ..add(check.buffer.asUint8List()))
      .takeBytes();
}

/// CRC-32, which PNG keeps after every part.
int checksum(List<int> bytes) {
  var sum = 0xFFFFFFFF;
  for (final byte in bytes) {
    sum ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      sum = sum.isOdd ? (sum >> 1) ^ 0xEDB88320 : sum >> 1;
    }
  }
  return sum ^ 0xFFFFFFFF;
}
