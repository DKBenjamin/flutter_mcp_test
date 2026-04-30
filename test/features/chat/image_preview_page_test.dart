import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_mcp_test/features/chat/presentation/image_preview_page.dart';

void main() {
  group('ImagePreviewPage', () {
    testWidgets('structure contains InteractiveViewer and AppBar', (tester) async {
      FlutterError.onError = (details) {};

      await tester.pumpWidget(
        const MaterialApp(
          home: ImagePreviewPage(
            imageUrl: 'https://example.com/photo.jpg',
          ),
        ),
      );

      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });
  });
}
