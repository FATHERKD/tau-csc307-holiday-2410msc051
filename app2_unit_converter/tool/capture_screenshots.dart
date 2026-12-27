// Capture the compiled app in a real headless Chrome browser.
// Run `flutter build web --no-web-resources-cdn` first, then
// `dart run tool/capture_screenshots.dart`.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final root = Directory('build/web').absolute;
  if (!File('${root.path}/index.html').existsSync()) {
    throw StateError('Build the web app before capturing screenshots.');
  }
  final chrome =
      Platform.environment['CHROME_EXECUTABLE'] ??
      (Platform.isWindows
          ? r'C:\Program Files\Google\Chrome\Application\chrome.exe'
          : '/usr/bin/google-chrome');
  final profile = await Directory.systemTemp.createTemp(
    'smart-calculator-chrome-',
  );
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    final parts = request.uri.pathSegments;
    if (parts.contains('..')) {
      request.response.statusCode = 403;
      await request.response.close();
      return;
    }
    final path = parts.isEmpty ? 'index.html' : parts.join('/');
    final file = File('${root.path}/$path');
    if (!await file.exists()) {
      request.response.statusCode = 404;
    } else {
      final extension = path.split('.').last;
      final type = switch (extension) {
        'html' => 'text/html',
        'js' => 'text/javascript',
        'json' => 'application/json',
        'wasm' => 'application/wasm',
        'png' => 'image/png',
        'ttf' => 'font/ttf',
        'otf' => 'font/otf',
        _ => 'application/octet-stream',
      };
      request.response.headers.set('Content-Type', type);
      await request.response.addStream(file.openRead());
    }
    await request.response.close();
  });

  final browser = await Process.start(chrome, [
    '--headless=new',
    '--no-first-run',
    '--no-default-browser-check',
    '--remote-debugging-port=0',
    '--user-data-dir=${profile.path}',
    'about:blank',
  ]);
  unawaited(browser.stdout.drain<void>());
  unawaited(browser.stderr.drain<void>());
  final client = HttpClient();
  WebSocket? socket;
  try {
    final portFile = File('${profile.path}/DevToolsActivePort');
    for (var attempt = 0; !portFile.existsSync(); attempt++) {
      if (attempt >= 100) throw StateError('Chrome did not start.');
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    final port = (await portFile.readAsLines()).first;
    final response = await (await client.getUrl(
      Uri.parse('http://127.0.0.1:$port/json/list'),
    )).close();
    final tabs = jsonDecode(await utf8.decodeStream(response)) as List<dynamic>;
    final tab = tabs.firstWhere((dynamic item) => item['type'] == 'page');
    socket = await WebSocket.connect(tab['webSocketDebuggerUrl'] as String);
    final pending = <int, Completer<Map<String, dynamic>>>{};
    var nextId = 0;
    socket.listen((dynamic message) {
      final data = jsonDecode(message as String) as Map<String, dynamic>;
      final completer = pending.remove(data['id']);
      if (completer == null) return;
      if (data.containsKey('error')) {
        completer.completeError(StateError('${data['error']}'));
      } else {
        completer.complete(data['result'] as Map<String, dynamic>);
      }
    });
    Future<Map<String, dynamic>> command(
      String method, [
      Map<String, dynamic> params = const {},
    ]) {
      final id = ++nextId;
      final completer = Completer<Map<String, dynamic>>();
      pending[id] = completer;
      socket!.add(jsonEncode({'id': id, 'method': method, 'params': params}));
      return completer.future.timeout(const Duration(seconds: 30));
    }

    await command('Emulation.setDeviceMetricsOverride', {
      'width': 430,
      'height': 1300,
      'deviceScaleFactor': 1,
      'mobile': false,
    });
    await command('Page.navigate', {'url': 'http://127.0.0.1:${server.port}/'});
    // Allow the Flutter engine, local fonts, and first frame to settle.
    await Future<void>.delayed(const Duration(seconds: 8));
    final ready = await command('Runtime.evaluate', {
      'expression': 'document.querySelector("flutter-view") !== null',
    });
    if ((ready['result'] as Map<String, dynamic>)['value'] != true) {
      throw StateError('Flutter has not mounted; screenshots were not saved.');
    }
    await Directory('screenshots').create();
    Future<void> capture(String name) async {
      final result = await command('Page.captureScreenshot', {'format': 'png'});
      await File(
        'screenshots/$name.png',
      ).writeAsBytes(base64Decode(result['data'] as String));
      stdout.writeln('Captured screenshots/$name.png');
    }

    Future<void> click(int x, int y) async {
      for (final type in ['mousePressed', 'mouseReleased']) {
        await command('Input.dispatchMouseEvent', {
          'type': type,
          'x': x,
          'y': y,
          'button': 'left',
          'clickCount': 1,
        });
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }

    Future<void> enter(int x, int y, String text) async {
      await click(x, y);
      await command('Input.insertText', {'text': text});
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }

    // Use the real inputs and buttons; do not inject calculated results.
    await enter(160, 388, '25');
    await click(215, 452);
    await capture('unit_converter');
    await click(322, 80);
    await enter(160, 520, 'CSC 307');
    await enter(160, 588, '3');
    await click(160, 656);
    await click(160, 656); // A, the first grade in the menu.
    await click(215, 720);
    await enter(160, 520, 'MTH 301');
    await enter(160, 588, '2');
    await click(160, 656);
    await click(160, 752); // C, two rows below A.
    await click(215, 720);
    await click(405, 150); // Remove focus from text fields.
    await capture('cgpa');
  } finally {
    await socket?.close();
    client.close(force: true);
    browser.kill();
    await server.close(force: true);
  }
}
