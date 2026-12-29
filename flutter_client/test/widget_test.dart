import 'package:ccloud_client/app/app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in [const Size(320, 640), const Size(1440, 900)]) {
    testWidgets('CCloud starts at ${size.width} × ${size.height}', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const CCloudApp());

      final title = find.text('CCloud');
      expect(title, findsOneWidget);
      final viewport = Offset.zero & size;
      final bounds = tester.getRect(title);
      expect(viewport.intersect(bounds), bounds);
      expect(tester.takeException(), isNull);
    });
  }
}
