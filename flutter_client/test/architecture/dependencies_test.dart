import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

// Paths are relative to lib/ and use Dart URI separators on every host.
const _inward = {
  'domain': {'domain'},
  'services': {'domain', 'services'},
  'data': {'domain', 'data', 'services'},
  'presentation': {'domain', 'presentation', 'services'},
};

({String owner, String layer}) _location(String path) {
  return switch (path.split('/')) {
    ['main.dart'] || ['app', ...] => (owner: 'app', layer: 'app'),
    ['core', final layer, ...] when layer != 'data' => (
      owner: 'core',
      layer: layer,
    ),
    ['features', final name, final layer, ...] when layer != 'services' => (
      owner: 'features/$name',
      layer: layer,
    ),
    _ => (owner: '', layer: ''),
  };
}

bool _isWebAdapter(String path) => switch (path.split('/')) {
  ['features', _, 'data', 'adapters', 'web', ...] ||
  ['core', 'services', 'web', ...] => true,
  _ => false,
};

bool _allowed(String from, String uri) {
  final source = _location(from);
  if (uri.startsWith('dart:')) {
    if (const {
      'dart:async',
      'dart:collection',
      'dart:core',
      'dart:math',
      'dart:convert',
      'dart:typed_data',
    }.contains(uri)) {
      return true;
    }
    if (uri == 'dart:ui') {
      return source.layer == 'presentation' || source.layer == 'app';
    }
    return _isWebAdapter(from) && uri == 'dart:js_interop';
  }

  const prefix = 'package:ccloud_client/';
  if (uri.startsWith('package:') && !uri.startsWith(prefix)) {
    final package = uri.split('/').first;
    return switch (package) {
      'package:bloc' => source.layer == 'presentation',
      'package:get_it' => from.startsWith('app/di/'),
      'package:flutter' || 'package:flutter_bloc' =>
        source.layer == 'presentation' || source.layer == 'app',
      'package:go_router' => source.layer == 'app',
      'package:web' => _isWebAdapter(from),
      _ => false,
    };
  }

  final path = p.posix.normalize(
    uri.startsWith(prefix)
        ? uri.substring(prefix.length)
        : p.posix.join(p.posix.dirname(from), uri),
  );
  final target = _location(path);
  if (target.owner.isEmpty) return false;
  if (from.startsWith('app/routing/')) return path.startsWith('app/routing/');
  if (source.layer == 'app') return true;
  if (_isWebAdapter(path) && !_isWebAdapter(from)) return false;
  if (target.owner != source.owner && target.owner != 'core') return false;
  return _inward[source.layer]?.contains(target.layer) ?? false;
}

Iterable<String> _dependencies(String content) sync* {
  final unit = parseString(content: content).unit;
  for (final directive in unit.directives.whereType<UriBasedDirective>()) {
    yield directive.uri.stringValue!;
    if (directive is NamespaceDirective) {
      for (final alternative in directive.configurations) {
        yield alternative.uri.stringValue!;
      }
    }
  }
}

void main() {
  test(
    'production dependencies point inward and stay within their feature',
    () {
      final violations = <String>[];
      final files = Directory('lib')
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      expect(files, isNotEmpty);

      for (final file in files) {
        final path = p.split(p.relative(file.path, from: 'lib')).join('/');
        final location = _location(path);
        if (location.owner != 'app' && !_inward.containsKey(location.layer)) {
          violations.add('Unclassified layer: $path');
        }
        for (final uri in _dependencies(file.readAsStringSync())) {
          if (!_allowed(path, uri)) violations.add('$path -> $uri');
        }
      }
      expect(violations, isEmpty, reason: violations.join('\n'));
    },
  );

  test('detects relative, package, exported and conditional dependencies', () {
    const from = 'features/catalog/domain/model.dart';
    final uris = _dependencies("""
      import 'package:flutter/widgets.dart';
      import 'dart:ui';
      import 'dart:async' if (dart.library.js_interop) 'package:web/web.dart';
      export '../data/mapper.dart';
      export 'package:ccloud_client/features/catalog/presentation/cubits/catalog_cubit.dart';
      part '../presentation/view.dart';
    """);
    expect(uris.where((uri) => !_allowed(from, uri)), hasLength(6));
    expect(_allowed(from, 'dart:async'), isTrue);
    expect(_allowed(from, '../../../core/domain/result.dart'), isTrue);
  });

  test('keeps feature layers and shared services separate', () {
    const cubit = 'features/catalog/presentation/cubits/catalog_cubit.dart';
    expect(_allowed(cubit, 'package:bloc/bloc.dart'), isTrue);
    expect(
      _allowed(cubit, '../../domain/repositories/catalog_repository.dart'),
      isTrue,
    );
    expect(
      _allowed(cubit, '../../data/repositories/catalog_repository_impl.dart'),
      isFalse,
    );
    expect(
      _allowed(
        cubit,
        '../../../search/domain/repositories/search_repository.dart',
      ),
      isFalse,
    );
    expect(
      _allowed(cubit, '../../../../core/services/download_service.dart'),
      isTrue,
    );
    expect(
      _allowed(
        'features/catalog/data/dtos/item.dart',
        '../../presentation/pages/catalog_page.dart',
      ),
      isFalse,
    );
    expect(
      _allowed(
        'core/domain/result.dart',
        '../../features/search/domain/repositories/search_repository.dart',
      ),
      isFalse,
    );
    expect(
      _allowed(
        'core/services/download_service.dart',
        '../presentation/widgets/failure_view.dart',
      ),
      isFalse,
    );
    expect(_location('core/data/storage.dart').owner, isEmpty);
    expect(
      _location('features/catalog/application/catalog_cubit.dart').layer,
      isNot(isIn(_inward.keys)),
    );
  });

  test('only adapter implementations may import browser APIs', () {
    const web = 'package:web/web.dart';
    expect(_allowed('core/services/download_service.dart', web), isFalse);
    expect(_allowed('core/services/web/download.dart', web), isTrue);
    expect(
      _allowed('features/playback/data/adapters/web/player.dart', web),
      isTrue,
    );
    expect(
      _allowed(
        'features/playback/data/source.dart',
        'adapters/web/player.dart',
      ),
      isFalse,
    );
    expect(
      _allowed(
        'features/catalog/presentation/page.dart',
        '../../../core/services/web/download.dart',
      ),
      isFalse,
    );
  });

  test('keeps service lookup in DI and feature wiring out of the router', () {
    const locator = 'package:get_it/get_it.dart';
    expect(_allowed('app/di/injection.dart', locator), isTrue);
    for (final from in [
      'features/catalog/domain/model.dart',
      'features/catalog/data/source.dart',
      'features/catalog/presentation/cubits/catalog_cubit.dart',
      'core/services/preference_service.dart',
      'app/pages/home_page.dart',
      'app/routing/app_router.dart',
    ]) {
      expect(_allowed(from, locator), isFalse, reason: from);
    }
    const router = 'app/routing/app_router.dart';
    expect(_allowed(router, 'app_paths.dart'), isTrue);
    expect(_allowed(router, '../di/injection.dart'), isFalse);
    expect(
      _allowed(
        router,
        '../../features/catalog/domain/repositories/catalog_repository.dart',
      ),
      isFalse,
    );
  });
}
