import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_llm_chat/main.dart';

void main() {
  testWidgets('App starts and shows chat screen', (WidgetTester tester) async {
    await tester.pumpWidget(const OfflineLLMApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
