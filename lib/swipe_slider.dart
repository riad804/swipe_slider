import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

import 'widgets/draggable_widget.dart';

class SwipeSlider extends StatefulWidget {
  const SwipeSlider({
    super.key,
    required this.itemBuilder,
    required this.itemCount,
    this.index = 0,
  });

  final Function(BuildContext context, int index) itemBuilder;
  final int itemCount;
  final int index;

  @override
  State<SwipeSlider> createState() => _SwipeSliderState();
}

class _SwipeSliderState extends State<SwipeSlider>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late BehaviorSubject<int> _indexSubject;
  late int index = 0;

  SlideDirection slideDirection = SlideDirection.left;

  Offset getOffset(int index) {
    return {
          0: Offset(lerpDouble(50, -50, controller.value)!, 0),
          1: Offset(lerpDouble(-50, 50, controller.value)!, 0),
          2: Offset(0, 0) * (1 - controller.value),
        }[index] ??
        Offset(
          MediaQuery.of(context).size.width *
              controller.value *
              (slideDirection == SlideDirection.left ? -1 : 1),
          0,
        );
  }

  double getScale(int index) {
    return {0: 0.7, 1: 0.7, 2: 0.8}[index] ?? 0.8;
  }

  void onSlideOut(SlideDirection direction) {
    slideDirection = direction;
    controller.forward();
  }

  void animationListener() {
    if (controller.isCompleted) {
      int newIndex = _indexSubject.value + 1;
      if (widget.itemCount == newIndex) {
        newIndex = 0;
      }
      controller.reset();
      _indexSubject.add(newIndex);
    }
  }

  @override
  void initState() {
    controller = AnimationController(
      vsync: this,
      duration: kThemeAnimationDuration,
    )..addListener(animationListener);
    _indexSubject = BehaviorSubject<int>.seeded(widget.index);
    super.initState();
  }

  @override
  void dispose() {
    controller
      ..removeListener(animationListener)
      ..dispose();
    _indexSubject.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _indexSubject.stream,
      initialData: _indexSubject.value,
      builder: (context, snapshot) {
        final currentIndex = snapshot.data ?? 0;
        return AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            return Stack(
              children: List.generate(4, (stackIndex) {
                final modIndex =
                    (currentIndex + 3 - stackIndex) % widget.itemCount;
                return Transform.translate(
                  offset: getOffset(stackIndex),
                  child: Transform.scale(
                    scale: getScale(stackIndex),
                    child: DraggableWidget(
                      isEnableDrag: stackIndex == 3,
                      onPressed: () {},
                      onSlideOut: onSlideOut,
                      child: widget.itemBuilder(context, modIndex),
                    ),
                  ),
                );
              }),
            );
          },
        );
      },
    );
  }
}
