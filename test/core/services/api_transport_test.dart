//
//  pushlog
//  api_transport_test.dart
//
//  Created by Ngonidzashe Mangudya on 2026/12/24.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pushlog/core/services/pushlog_api_client.dart';

/// The way out of the phone, against a real server on this computer.
void main() {
  late HttpServer server;

  /// Long enough for a busy computer, short enough to wait for.
  const patience = Duration(seconds: 1);

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  });

  tearDown(() => server.close(force: true));

  Future<PushlogApiResponse> send({String? body}) => ioPushlogApiTransport(
    method: 'PUT',
    uri: Uri.parse('http://127.0.0.1:${server.port}/v1/workout-snapshot'),
    headers: const {'content-type': 'application/json'},
    body: body,
    patience: patience,
  );

  test('what is sent arrives whole, and so does the answer', () async {
    server.listen((request) async {
      final text = await utf8.decoder.bind(request).join();
      request.response
        ..statusCode = 201
        ..write(
          jsonEncode({
            'method': request.method,
            'type': request.headers.value('content-type'),
            'length': request.contentLength,
            'text': text,
          }),
        );
      await request.response.close();
    });

    final answer = await send(body: '{"name": "Zoë"}');

    expect(answer.statusCode, 201);
    expect(jsonDecode(answer.body), {
      'method': 'PUT',
      'type': 'application/json',
      // In bytes. The letter with dots on it takes two.
      'length': 16,
      'text': '{"name": "Zoë"}',
    });
  });

  test('a long history gets the time it needs to go up', () async {
    server.listen((request) async {
      await request.drain<void>();
      await Future<void>.delayed(patience * 2);
      await request.response.close();
    });

    // At the slowest that is worth waiting for, this takes four seconds.
    final answer = await send(body: 'x' * slowestUpload * 4);
    expect(answer.statusCode, 200);

    // And this none at all, so the wait is for nothing.
    await expectLater(send(body: 'x'), throwsA(isA<TimeoutException>()));
  });

  test('an answer that keeps coming is read to its end', () async {
    server.listen((request) async {
      request.response.bufferOutput = false;
      for (var part = 0; part < 6; part++) {
        request.response.write('$part');
        await request.response.flush();
        await Future<void>.delayed(patience * 0.3);
      }
      await request.response.close();
    });

    final answer = await send();
    expect(answer.body, '012345');
  });

  test('one that stops half way is given up, and let go of', () async {
    final isLetGo = Completer<void>();
    server.listen((request) async {
      final socket = await request.response.detachSocket(writeHeaders: false);
      socket
        ..write('HTTP/1.1 200 OK\r\nContent-Length: 100\r\n\r\nhalf')
        ..listen(
          (_) {},
          onDone: isLetGo.complete,
          onError: (Object _) => isLetGo.complete(),
        );
    });

    await expectLater(send(), throwsA(isA<TimeoutException>()));
    await isLetGo.future.timeout(const Duration(seconds: 10));
  });
}
