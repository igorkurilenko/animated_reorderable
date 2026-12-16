import 'package:animated_reorderable/src/model/model.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _duration = Duration(milliseconds: 300);

Item _item() => Item(
  key: const ValueKey(0),
  builder: ItemBuilder.adaptIndexedWidgetBuilder((_, _) => const SizedBox()),
);

void main() {
  testWidgets('can dispose an item as its entrance completes', (tester) async {
    final item = _item();
    var completions = 0;
    item.entrance.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        completions++;
        item.dispose();
      }
    });

    item.enter(vsync: tester, duration: _duration);
    await tester.pumpAndSettle();

    expect(completions, 1);
  });

  testWidgets('disposing an entering item does not complete its entrance', (
    tester,
  ) async {
    final item = _item();
    item.enter(vsync: tester, duration: _duration);
    await tester.pump();
    await tester.pump(_duration ~/ 2);
    expect(item.entrance.value, closeTo(0.5, 0.01));

    final changes = <Object>[];
    item.entrance.addListener(() => changes.add(item.entrance.value));
    item.entrance.addStatusListener(changes.add);
    item.dispose();
    await tester.pump(_duration);

    expect(changes, isEmpty);
  });

  testWidgets('a queued completion leaves a new entrance running', (
    tester,
  ) async {
    final item = _item();
    addTearDown(item.dispose);
    item.enter(vsync: tester, duration: Duration.zero);
    item.enter(vsync: tester, duration: _duration);
    await tester.pump();
    await tester.pump(_duration ~/ 2);

    expect(item.entrance.status, AnimationStatus.forward);
    expect(item.stopEntrance(), closeTo(0.5, 0.01));
    expect(item.entrance.value, 1);
    expect(item.entrance.status, AnimationStatus.completed);
  });
}
