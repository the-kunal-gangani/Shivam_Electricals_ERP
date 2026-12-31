import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:shivam_electricals/app/routes/app_routes.dart';
import 'package:shivam_electricals/core/config/env.dart';
import 'package:shivam_electricals/features/auth/controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  static const Color _background = Color(0xFF050B18);
  static const Color _blue = Color(0xFF168DFF);
  static const Color _cyan = Color(0xFF62DFFF);
  static const Color _muted = Color(0xFF8CA5C3);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        children: [
          // Background gradient
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.7),
                  radius: 1.3,
                  colors: [Color(0xFF17375C), Color(0xFF0A1A30), _background],
                ),
              ),
            ),
          ),

          // Background ambient lighting
          Positioned(top: -100, right: -100, child: _AmbientGlow(size: 280)),
          Positioned(bottom: -120, left: -100, child: _AmbientGlow(size: 300)),

          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _LoginParticlesPainter()),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 28,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 56,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: Form(
                          key: controller.formKey,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 15),

                              // 3D energy core
                              const Center(child: _LoginEnergyCore()),

                              const SizedBox(height: 14),

                              // Brand name
                              Text(
                                Env.appName.toUpperCase(),
                                textAlign: TextAlign.center,
                                style: textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 3,
                                ),
                              ),

                              const SizedBox(height: 9),

                              const Text(
                                'POWERING A BRIGHTER TOMORROW',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 2.5,
                                ),
                              ),

                              const SizedBox(height: 35),

                              // Glass login panel
                              _GlassPanel(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const Text(
                                      'Welcome back',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 25,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    const Text(
                                      'Sign in to access your account.',
                                      style: TextStyle(
                                        color: _muted,
                                        fontSize: 13,
                                      ),
                                    ),

                                    const SizedBox(height: 30),

                                    // Email / phone
                                    const _FieldLabel(label: 'EMAIL OR PHONE'),

                                    const SizedBox(height: 10),

                                    TextFormField(
                                      controller:
                                          controller.identifierController,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                      cursorColor: _cyan,
                                      decoration: _inputDecoration(
                                        hint: 'Enter email or phone number',
                                        icon: Icons.person_outline_rounded,
                                      ),
                                      validator: controller.validateIdentifier,
                                    ),

                                    const SizedBox(height: 22),

                                    // Password
                                    const _FieldLabel(label: 'PASSWORD'),

                                    const SizedBox(height: 10),

                                    Obx(
                                      () => TextFormField(
                                        controller:
                                            controller.passwordController,
                                        obscureText: controller.obscure.value,
                                        textInputAction: TextInputAction.done,
                                        onFieldSubmitted: (_) =>
                                            controller.submit(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                        cursorColor: _cyan,
                                        decoration: _inputDecoration(
                                          hint: 'Enter your password',
                                          icon: Icons.lock_outline_rounded,
                                          suffix: IconButton(
                                            onPressed: controller.toggleObscure,
                                            icon: Icon(
                                              controller.obscure.value
                                                  ? Icons
                                                        .visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                              color: _muted,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                        validator: controller.validatePassword,
                                      ),
                                    ),

                                    const SizedBox(height: 30),

                                    // Sign in button
                                    Obx(
                                      () => SizedBox(
                                        height: 54,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFF39B9FF),
                                                Color(0xFF1269E8),
                                              ],
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: _blue.withValues(
                                                  alpha: 0.3,
                                                ),
                                                blurRadius: 20,
                                                offset: const Offset(0, 7),
                                              ),
                                            ],
                                          ),
                                          child: FilledButton(
                                            onPressed: controller.busy.value
                                                ? null
                                                : controller.submit,
                                            style: FilledButton.styleFrom(
                                              backgroundColor:
                                                  Colors.transparent,
                                              disabledBackgroundColor:
                                                  Colors.transparent,
                                              shadowColor: Colors.transparent,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                            child: controller.busy.value
                                                ? const SizedBox(
                                                    height: 22,
                                                    width: 22,
                                                    child:
                                                        CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color: Colors.white,
                                                        ),
                                                  )
                                                : const Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        'Sign in',
                                                        style: TextStyle(
                                                          fontSize: 15,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          letterSpacing: 0.5,
                                                        ),
                                                      ),
                                                      SizedBox(width: 10),
                                                      Icon(
                                                        Icons
                                                            .arrow_forward_rounded,
                                                        size: 19,
                                                      ),
                                                    ],
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 22),

                                    const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.verified_user_outlined,
                                          color: Color(0xFF65BFFF),
                                          size: 14,
                                        ),
                                        SizedBox(width: 7),
                                        Text(
                                          'Your account is protected',
                                          style: TextStyle(
                                            color: _muted,
                                            fontSize: 11,
                                            letterSpacing: 0.3,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 8),

                                    TextButton(
                                      onPressed: () => Get.toNamed<void>(
                                        AppRoutes.staffRegister,
                                      ),
                                      style: TextButton.styleFrom(
                                        foregroundColor: _cyan,
                                      ),
                                      child: const Text(
                                        'Request staff access',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 32),

                              // Footer
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.bolt_rounded,
                                    color: _cyan,
                                    size: 15,
                                  ),
                                  SizedBox(width: 7),
                                  Text(
                                    'ILLUMINATING YOUR WORLD',
                                    style: TextStyle(
                                      color: _muted,
                                      fontSize: 9,
                                      letterSpacing: 2,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              const Text(
                                'Reliable power. Reliable connections.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF536D8B),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF657E9B), fontSize: 12),
      prefixIcon: Icon(icon, color: const Color(0xFF78BFFF), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFF07172A).withValues(alpha: 0.8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFF234362)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFF234362)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFF36BFFF), width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFFFF647C)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFFFF647C), width: 1.4),
      ),
    );
  }
}

// ------------------------------------------------------------
// GLASS LOGIN PANEL
// ------------------------------------------------------------

class _GlassPanel extends StatelessWidget {
  final Widget child;

  const _GlassPanel({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: const Color(0xFF11243A).withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFF6ACBFF).withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// FIELD LABEL
// ------------------------------------------------------------

class _FieldLabel extends StatelessWidget {
  final String label;

  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF9AB4D0),
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      ),
    );
  }
}

// ------------------------------------------------------------
// AMBIENT GLOW
// ------------------------------------------------------------

class _AmbientGlow extends StatelessWidget {
  final double size;

  const _AmbientGlow({required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF168DFF).withValues(alpha: 0.12),
              blurRadius: 100,
              spreadRadius: 35,
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// INTERACTIVE ENERGY CORE
// ------------------------------------------------------------

class _LoginEnergyCore extends StatefulWidget {
  const _LoginEnergyCore();

  @override
  State<_LoginEnergyCore> createState() => _LoginEnergyCoreState();
}

class _LoginEnergyCoreState extends State<_LoginEnergyCore>
    with SingleTickerProviderStateMixin {
  late AnimationController _animation;

  double _rotationX = 0;
  double _rotationY = 0;

  @override
  void initState() {
    super.initState();

    _animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 205,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _rotationY += details.delta.dx * 0.008;
            _rotationX -= details.delta.dy * 0.008;
            _rotationX = _rotationX.clamp(-0.8, 0.8).toDouble();
          });
        },
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            final angle = _animation.value * math.pi * 2;
            final pulse = 1 + math.sin(angle) * 0.035;

            return Stack(
              alignment: Alignment.center,
              children: [
                // Main ambient glow
                Container(
                  width: 135,
                  height: 135,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF168DFF).withValues(alpha: 0.25),
                        blurRadius: 50,
                        spreadRadius: 20,
                      ),
                    ],
                  ),
                ),

                // First orbit
                Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(0.9 + _rotationX)
                    ..rotateY(angle * 0.3 + _rotationY),
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF43C7FF).withValues(alpha: 0.6),
                        width: 1,
                      ),
                    ),
                  ),
                ),

                // Second orbit
                Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(angle)
                    ..rotateY(1.1 + _rotationY),
                  child: Container(
                    width: 188,
                    height: 188,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF168DFF).withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                  ),
                ),

                // Energy sphere
                Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(_rotationX)
                    ..rotateY(_rotationY + angle * 0.15)
                    ..scaleByDouble(pulse, pulse, pulse, 1.0),
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        center: Alignment(-0.35, -0.4),
                        radius: 0.95,
                        colors: [
                          Color(0xFFD8FAFF),
                          Color(0xFF58D4FF),
                          Color(0xFF1384EC),
                          Color(0xFF041C49),
                        ],
                        stops: [0, 0.2, 0.58, 1],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF168DFF).withValues(alpha: 0.5),
                          blurRadius: 30,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.bolt_rounded,
                      size: 58,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: Color(0xFFB8F6FF), blurRadius: 25),
                      ],
                    ),
                  ),
                ),

                // Orbiting particle
                Transform.rotate(
                  angle: angle,
                  child: Transform.translate(
                    offset: const Offset(0, -96),
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: const Color(0xFFB8F6FF),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF38BFFF)
                                .withValues(alpha: 0.8),
                            blurRadius: 14,
                            spreadRadius: 3,
                          ),
                        ],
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

class _LoginParticlesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);

    for (int i = 0; i < 65; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.4 + 0.3;

      final paint = Paint()
        ..color = const Color(0xFF62CFFF)
            .withValues(alpha: random.nextDouble() * 0.35);

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
