import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

import 'package:shivam_electricals/core/config/env.dart';
import 'package:shivam_electricals/features/splash/controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      body: Stack(
        children: [
          // Ambient background
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.15),
                  radius: 1.1,
                  colors: [
                    Color(0xFF142C50),
                    Color(0xFF091629),
                    Color(0xFF050B18),
                  ],
                ),
              ),
            ),
          ),

          const Positioned.fill(child: _BackgroundParticles()),

          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Brand
                const Icon(
                  Icons.bolt_rounded,
                  color: Color(0xFF55C8FF),
                  size: 25,
                ),

                const SizedBox(height: 12),

                Text(
                  Env.appName.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
                ),

                const SizedBox(height: 7),

                const Text(
                  'POWERING A BRIGHTER TOMORROW',
                  style: TextStyle(
                    color: Color(0xFF7894B5),
                    fontSize: 9,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const Spacer(),

                // Interactive 3D energy core
                const _InteractiveEnergyCore(),

                const Spacer(),

                const Text(
                  'ENERGY IN MOTION.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Innovation • Power • Reliability',
                  style: TextStyle(
                    color: Color(0xFF7894B5),
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),

                const Spacer(flex: 2),

                // Loading indicator
                const _EnergyLoader(),

                const SizedBox(height: 18),

                const Text(
                  'ILLUMINATING YOUR WORLD',
                  style: TextStyle(
                    color: Color(0xFF536D8B),
                    fontSize: 9,
                    letterSpacing: 2.5,
                  ),
                ),

                const SizedBox(height: 35),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// INTERACTIVE 3D ENERGY CORE
// ------------------------------------------------------------

class _InteractiveEnergyCore extends StatefulWidget {
  const _InteractiveEnergyCore();

  @override
  State<_InteractiveEnergyCore> createState() => _InteractiveEnergyCoreState();
}

class _InteractiveEnergyCoreState extends State<_InteractiveEnergyCore>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  double _rotationX = 0;
  double _rotationY = 0;
  bool _energized = false;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    setState(() {
      _rotationY += details.delta.dx * 0.008;
      _rotationX -= details.delta.dy * 0.008;

      _rotationX = _rotationX.clamp(-0.8, 0.8).toDouble();
    });
  }

  void _handleTap() {
    HapticFeedback.mediumImpact();

    setState(() {
      _energized = !_energized;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 310,
      height: 330,
      child: GestureDetector(
        onPanUpdate: _handlePanUpdate,
        onTap: _handleTap,
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            final rotation = _animationController.value * math.pi * 2;

            final pulse =
                1 + math.sin(_animationController.value * math.pi * 2) * 0.035;

            final glow = _energized ? 45.0 : 24.0;

            return Stack(
              alignment: Alignment.center,
              children: [
                // Ambient glow
                Container(
                  width: _energized ? 250 : 220,
                  height: _energized ? 250 : 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF168DFF)
                            .withValues(alpha: _energized ? 0.35 : 0.18),
                        blurRadius: glow * 2,
                        spreadRadius: glow / 2,
                      ),
                    ],
                  ),
                ),

                // Outer orbit
                Transform(
                  alignment: Alignment.center,
                  transform: vector.Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(0.85 + _rotationX)
                    ..rotateY(rotation * 0.3 + _rotationY),
                  child: Container(
                    width: 245,
                    height: 245,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF36BFFF).withValues(alpha: 0.65),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF168DFF)
                              .withValues(alpha: 0.12),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                  ),
                ),

                // Second orbit
                Transform(
                  alignment: Alignment.center,
                  transform: vector.Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(1.1 + _rotationY)
                    ..rotateX(-0.55 + rotation),
                  child: Container(
                    width: 270,
                    height: 270,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF69E5FF).withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                  ),
                ),

                // Rotating energy sphere
                Transform(
                  alignment: Alignment.center,
                  transform: vector.Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(_rotationX)
                    ..rotateY(_rotationY + rotation * 0.15)
                    ..scaleByDouble(pulse, pulse, pulse, 1.0),
                  child: Container(
                    width: 172,
                    height: 172,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        center: Alignment(-0.35, -0.4),
                        radius: 0.95,
                        colors: [
                          Color(0xFFB5F5FF),
                          Color(0xFF40BFFF),
                          Color(0xFF0878E8),
                          Color(0xFF052C70),
                          Color(0xFF020C27),
                        ],
                        stops: [0, 0.15, 0.4, 0.72, 1],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF28AFFF)
                              .withValues(alpha: _energized ? 0.8 : 0.4),
                          blurRadius: _energized ? 65 : 35,
                          spreadRadius: _energized ? 8 : 2,
                        ),
                        const BoxShadow(
                          color: Color(0xFF071A3B),
                          blurRadius: 25,
                          offset: Offset(12, 15),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Surface highlight
                        Positioned(
                          top: 22,
                          left: 30,
                          child: Container(
                            width: 50,
                            height: 23,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(50),
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.5),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Energy symbol
                        Icon(
                          Icons.bolt_rounded,
                          color: Colors.white,
                          size: _energized ? 88 : 76,
                          shadows: const [
                            Shadow(color: Color(0xFFB8F6FF), blurRadius: 25),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Orbiting energy particle
                Transform.rotate(
                  angle: rotation,
                  child: Transform.translate(
                    offset: const Offset(0, -137),
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFB8F6FF),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF38BFFF)
                                .withValues(alpha: 0.8),
                            blurRadius: 18,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Interaction hint
                Positioned(
                  bottom: 0,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      _energized
                          ? 'ENERGY ACTIVATED'
                          : 'DRAG OR TAP TO INTERACT',
                      key: ValueKey(_energized),
                      style: TextStyle(
                        color: _energized
                            ? const Color(0xFF6BE7FF)
                            : const Color(0xFF7894B5),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                      ),
                    ),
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

// ------------------------------------------------------------
// BACKGROUND PARTICLES
// ------------------------------------------------------------

class _BackgroundParticles extends StatelessWidget {
  const _BackgroundParticles();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _ParticlePainter(), size: Size.infinite),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);

    final paint = Paint()
      ..color = const Color(0xFF62CFFF).withValues(alpha: 0.35);

    for (int i = 0; i < 65; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5 + 0.3;

      canvas.drawCircle(
        Offset(x, y),
        radius,
        paint
          ..color = const Color(0xFF62CFFF)
              .withValues(alpha: random.nextDouble() * 0.4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ------------------------------------------------------------
// ENERGY LOADER
// ------------------------------------------------------------

class _EnergyLoader extends StatefulWidget {
  const _EnergyLoader();

  @override
  State<_EnergyLoader> createState() => _EnergyLoaderState();
}

class _EnergyLoaderState extends State<_EnergyLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final active = (_controller.value * 5).floor() == index;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 5,
              height: active ? 17 : 5,
              decoration: BoxDecoration(
                color: active
                    ? const Color(0xFF54D5FF)
                    : const Color(0xFF28517A),
                borderRadius: BorderRadius.circular(10),
                boxShadow: active
                    ? [
                        const BoxShadow(
                          color: Color(0xFF168DFF),
                          blurRadius: 10,
                        ),
                      ]
                    : [],
              ),
            );
          }),
        );
      },
    );
  }
}
