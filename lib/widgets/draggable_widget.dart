import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

enum SlideDirection { right, left, top }

class DraggableWidget extends StatefulWidget {
  const DraggableWidget({
    super.key,
    required this.child,
    this.onSlideOut,
    required this.onPressed,
    required this.isEnableDrag,
  });

  final Widget child;
  final ValueChanged<SlideDirection>? onSlideOut;
  final VoidCallback onPressed;
  final bool isEnableDrag;

  @override
  State<DraggableWidget> createState() => _DraggableWidgetState();
}

class _DraggableWidgetState extends State<DraggableWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController restoreController;
  late Size screenSize;
  final _widgetKey = GlobalKey();

  Offset startOffset = Offset.zero;
  final BehaviorSubject<Offset> _panOffsetSubject = BehaviorSubject.seeded(
    Offset.zero,
  );

  Size size = Size.zero;
  bool itWasMadeSlide = false;

  double get outSizeLimit => size.width * 0.65;

  Offset get panOffset => _panOffsetSubject.value;

  void onPanStart(DragStartDetails details) {
    if (!restoreController.isAnimating) {
      startOffset = details.globalPosition;
    }
  }

  void onPanUpdate(DragUpdateDetails details) {
    if (!restoreController.isAnimating) {
      _panOffsetSubject.add(details.globalPosition - startOffset);
    }
  }

  void onPanEnd(DragEndDetails details) {
    if (restoreController.isAnimating) {
      return;
    }
    final velocityX = details.velocity.pixelsPerSecond.dx;
    final positionX = currentPosition.dx;

    final velocityY = details.velocity.pixelsPerSecond.dy;
    final positionY = currentPosition.dy;

    if (velocityX < -1000 || positionX < -outSizeLimit) {
      itWasMadeSlide = widget.onSlideOut != null;
      widget.onSlideOut?.call(SlideDirection.left);
    }
    if (velocityX > 1000 || positionX > (screenSize.width - outSizeLimit)) {
      itWasMadeSlide = widget.onSlideOut != null;
      widget.onSlideOut?.call(SlideDirection.right);
    }

    if (velocityY < -1000 || positionY < -8) {
      itWasMadeSlide = widget.onSlideOut != null;
      widget.onSlideOut?.call(SlideDirection.top);
    }
    restoreController.forward();
  }

  void restoreAnimationListener() {
    if (restoreController.isCompleted) {
      restoreController.reset();
      _panOffsetSubject.add(Offset.zero);
      itWasMadeSlide = false;
    }
  }

  Offset get currentPosition {
    final renderBox =
        _widgetKey.currentContext?.findRenderObject() as RenderBox?;
    return renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;
  }

  void getChildSize() {
    size =
        (_widgetKey.currentContext?.findRenderObject() as RenderBox?)?.size ??
        Size.zero;
  }

  @override
  void initState() {
    restoreController = AnimationController(
      vsync: this,
      duration: kThemeAnimationDuration,
    )..addListener(restoreAnimationListener);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      screenSize = MediaQuery.of(context).size;
      getChildSize();
    });
    super.initState();
  }

  @override
  void dispose() {
    restoreController
      ..removeListener(restoreAnimationListener)
      ..dispose();
    _panOffsetSubject.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = RepaintBoundary(key: _widgetKey, child: widget.child);
    if (!widget.isEnableDrag) return child;

    return GestureDetector(
      onPanStart: onPanStart,
      onPanUpdate: onPanUpdate,
      onPanEnd: onPanEnd,
      child: StreamBuilder<Offset>(
        stream: _panOffsetSubject.stream,
        initialData: _panOffsetSubject.value,
        builder: (context, snapshot) {
          final panOffset = snapshot.data ?? Offset.zero;
          final value = 1 - restoreController.value;
          return AnimatedBuilder(
            animation: restoreController,
            builder: (context, _) {
              return Transform.translate(
                offset: panOffset * value,
                child: child,
              );
            },
          );
        },
      ),
    );
  }
}
