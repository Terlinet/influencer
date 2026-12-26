import 'dart:math' as math;

import 'package:flutter/material.dart';

enum _ReactionKind { like, heart, happy, heartEyes, surprised }

class _Reaction {
  const _Reaction({
    required this.kind,
    required this.x,
    required this.y,
    required this.size,
    required this.phase,
    required this.amplitude,
  });

  final _ReactionKind kind;
  final double x;
  final double y;
  final double size;
  final double phase;
  final double amplitude;
}

class FloatingReactions extends StatefulWidget {
  const FloatingReactions({super.key});

  @override
  State<FloatingReactions> createState() => _FloatingReactionsState();
}

class _FloatingReactionsState extends State<FloatingReactions>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  static const _reactions = [
    _Reaction(
      kind: _ReactionKind.heart,
      x: 0.04,
      y: 0.16,
      size: 44,
      phase: 0,
      amplitude: 10,
    ),
    _Reaction(
      kind: _ReactionKind.happy,
      x: 0.19,
      y: 0.24,
      size: 42,
      phase: 0.8,
      amplitude: 12,
    ),
    _Reaction(
      kind: _ReactionKind.like,
      x: 0.39,
      y: 0.12,
      size: 48,
      phase: 1.5,
      amplitude: 9,
    ),
    _Reaction(
      kind: _ReactionKind.heart,
      x: 0.64,
      y: 0.19,
      size: 40,
      phase: 2.2,
      amplitude: 13,
    ),
    _Reaction(
      kind: _ReactionKind.heartEyes,
      x: 0.83,
      y: 0.1,
      size: 44,
      phase: 0.5,
      amplitude: 11,
    ),
    _Reaction(
      kind: _ReactionKind.like,
      x: 0.1,
      y: 0.41,
      size: 42,
      phase: 2.8,
      amplitude: 8,
    ),
    _Reaction(
      kind: _ReactionKind.surprised,
      x: 0.29,
      y: 0.46,
      size: 40,
      phase: 1.1,
      amplitude: 12,
    ),
    _Reaction(
      kind: _ReactionKind.heart,
      x: 0.53,
      y: 0.38,
      size: 46,
      phase: 3.4,
      amplitude: 10,
    ),
    _Reaction(
      kind: _ReactionKind.happy,
      x: 0.72,
      y: 0.47,
      size: 42,
      phase: 2.5,
      amplitude: 14,
    ),
    _Reaction(
      kind: _ReactionKind.like,
      x: 0.9,
      y: 0.37,
      size: 40,
      phase: 4.1,
      amplitude: 9,
    ),
    _Reaction(
      kind: _ReactionKind.heartEyes,
      x: 0.02,
      y: 0.68,
      size: 38,
      phase: 3.7,
      amplitude: 12,
    ),
    _Reaction(
      kind: _ReactionKind.like,
      x: 0.84,
      y: 0.67,
      size: 44,
      phase: 1.8,
      amplitude: 10,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                for (final reaction in _reactions)
                  Positioned(
                    left:
                        reaction.x *
                        math.max(0.0, constraints.maxWidth - reaction.size),
                    top:
                        reaction.y *
                        math.max(0.0, constraints.maxHeight - reaction.size),
                    child: AnimatedBuilder(
                      animation: _animationController,
                      child: _ReactionBubble(reaction: reaction),
                      builder: (context, child) {
                        final movement = math.sin(
                          _animationController.value * 2 * math.pi +
                              reaction.phase,
                        );
                        return Transform.translate(
                          offset: Offset(0, movement * reaction.amplitude),
                          child: Transform.rotate(
                            angle: movement * 0.04,
                            child: child,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ReactionBubble extends StatelessWidget {
  const _ReactionBubble({required this.reaction});

  final _Reaction reaction;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: reaction.size,
      height: reaction.size,
      child: switch (reaction.kind) {
        _ReactionKind.like => _circle(
          const Color(0xFF2AA5D5),
          Icons.thumb_up_rounded,
        ),
        _ReactionKind.heart => _circle(
          const Color(0xFFF34F59),
          Icons.favorite_rounded,
        ),
        _ReactionKind.happy => const Center(
          child: Text('😄', style: TextStyle(fontSize: 36)),
        ),
        _ReactionKind.heartEyes => const Center(
          child: Text('😍', style: TextStyle(fontSize: 36)),
        ),
        _ReactionKind.surprised => const Center(
          child: Text('😮', style: TextStyle(fontSize: 36)),
        ),
      },
    );
  }

  Widget _circle(Color color, IconData icon) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(icon, color: Colors.white, size: reaction.size * 0.54),
      ),
    );
  }
}
