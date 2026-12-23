//
//  pushlog
//  demo_photos.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:mocktail/mocktail.dart';

/// Answers requests for demo portraits with pictures from a folder, and
/// everything else with nothing.
class DemoPhotos extends HttpOverrides {
  DemoPhotos(this.folder);

  /// Null leaves everyone with their initials.
  final String? folder;

  Uint8List? find(Uri url) {
    final path = folder;
    if (path == null) return null;
    final file = File('$path/${url.pathSegments.last}');
    return file.existsSync() ? file.readAsBytesSync() : null;
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = MockHttpClient();
    when(() => client.getUrl(any())).thenAnswer((call) async {
      final bytes = find(call.positionalArguments.first as Uri);
      final request = MockRequest();
      final response = MockResponse();
      when(() => request.headers).thenReturn(MockHeaders());
      when(request.close).thenAnswer((_) async => response);
      when(() => response.statusCode).thenReturn(bytes == null ? 404 : 200);
      when(() => response.contentLength).thenReturn(bytes?.length ?? 0);
      when(
        () => response.compressionState,
      ).thenReturn(HttpClientResponseCompressionState.notCompressed);
      when(
        () => response.listen(
          any(),
          onError: any(named: 'onError'),
          onDone: any(named: 'onDone'),
          cancelOnError: any(named: 'cancelOnError'),
        ),
      ).thenAnswer((call) {
        final onData =
            call.positionalArguments.first as void Function(List<int>)?;
        final onDone = call.namedArguments[#onDone] as void Function()?;
        return Stream<List<int>>.value(
          bytes ?? Uint8List(0),
        ).listen(onData, onDone: onDone);
      });
      return request;
    });
    return client;
  }
}

class MockHttpClient extends Mock implements HttpClient {}

class MockRequest extends Mock implements HttpClientRequest {}

class MockResponse extends Mock implements HttpClientResponse {}

class MockHeaders extends Mock implements HttpHeaders {}
