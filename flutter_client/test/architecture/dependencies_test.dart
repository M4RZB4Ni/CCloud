import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

// Paths are relative to lib/ and use Dart URI separators on every host.
const _inward = {
  'domain': {'domain'},
  'data': {'domain', 'data'},
  'application': {'domain', 'application'},
  'presentation': {'domain', 'application', 'presentation'},
};

({String owner, String layer}) _location(String path) {
  return switch (path.split('/')) {
    ['main.dart'] || ['app', ...] => (owner: 'app', layer: 'app'),
    ['core', final layer, ...] => (owner: 'core', layer: layer),
    ['features', final name, final layer, ...] => (
      owner: 'features/$name',
      layer: layer,
    ),
    _ => (owner: '', layer: ''),
  };
}

bool _isWebAdapter(String path) => switch (path.split('/')) {
  ['features', _, 'data', 'adapters', 'web', ...] => true,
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
      'package:bloc' => source.layer == 'application',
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
      export 'package:ccloud_client/features/catalog/application/catalog_cubit.dart';
      part '../presentation/view.dart';
    """);
    expect(uris.where((uri) => !_allowed(from, uri)), hasLength(6));
    expect(_allowed(from, 'dart:async'), isTrue);
    expect(_allowed(from, '../../../core/domain/result.dart'), isTrue);
  });

  test('blocks layer leaks and cross-feature dependencies', () {
    const application = 'features/catalog/application/catalog_cubit.dart';
    expect(_allowed(application, '../data/repository.dart'), isFalse);
    expect(
      _allowed(application, '../../search/domain/search_repository.dart'),
      isFalse,
    );
    expect(
      _allowed('features/catalog/presentation/page.dart', '../data/dto.dart'),
      isFalse,
    );
    expect(
      _allowed('features/catalog/data/source.dart', 'package:web/web.dart'),
      isFalse,
    );
    expect(
      _allowed(
        'features/downloads/data/repository.dart',
        'adapters/web/save.dart',
      ),
      isFalse,
    );
    expect(
      _allowed(
        'features/downloads/data/adapters/web/save.dart',
        'package:web/web.dart',
      ),
      isTrue,
    );
    expect(
      _allowed(
        'core/domain/model.dart',
        '../../features/search/domain/search_repository.dart',
      ),
      isFalse,
    );
  });
}
