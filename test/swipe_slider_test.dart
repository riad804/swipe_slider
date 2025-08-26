import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:swipe_slider/swipe_slider.dart';

void main() {
  testWidgets('SwipeSlider widget test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SwipeSlider(
            itemCount: 3,
            itemBuilder: (context, index) {
              return Container(
                color: Colors.primaries[index % Colors.primaries.length],
              );
            },
          ),
        ),
      ),
    );

    expect(find.byType(SwipeSlider), findsOneWidget);
    expect(find.byType(Container), findsNWidgets(4));
  });
}
