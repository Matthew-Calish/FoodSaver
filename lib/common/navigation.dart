import 'package:flutter/material.dart';

class FadeIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  final Duration duration;

  const FadeIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 300),
  });

  @override
  State<FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<FadeIndexedStack>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(FadeIndexedStack oldWidget) {
    if (widget.index != oldWidget.index) {
      // Resetuje i odpala animację na nowo przy każdej zmianie indexu
      _controller.forward(from: 0.0);
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: IndexedStack(
        index: widget.index,
        children: widget.children,
      ),
    );
  }
}


void slideScreenNavigation(BuildContext context, Widget screen, void Function() onDispose){
  Navigator.push(
      context,
      PageRouteBuilder(

        pageBuilder: (context, animation, secondaryAnimation) {
          return screen;
        },

        transitionDuration: const Duration(milliseconds: 300),

        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;

          var curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );

          var slideTween = Tween(begin: begin, end: end);

          return FadeTransition(
            opacity: curvedAnimation,
            child: SlideTransition(
              position: slideTween.animate(curvedAnimation),
              child: child,
            ),
          );
        },
      )
  ).then((_) {
    onDispose();
  });
}