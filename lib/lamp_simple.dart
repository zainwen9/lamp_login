import 'package:flutter/material.dart';

class LampControlPage extends StatefulWidget {
  @override
  State<LampControlPage> createState() => _LampControlPageState();
}

class _LampControlPageState extends State<LampControlPage> with SingleTickerProviderStateMixin {
  double _brightness = 0.0;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Color get _backgroundColor {
    return Color.lerp(
      Color(0xFF0a0a0a),
      Color(0xFF2a2a2a),
      _brightness * 0.5,
    )!;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: AnimatedContainer(
        duration: Duration(milliseconds: 400),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _backgroundColor,
              Color.lerp(_backgroundColor, Color(0xFF1a1a1a), 0.3)!,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Lamp Rope/Wire
            Positioned(
              left: screenWidth * 0.5 - 2,
              top: 0,
              child: Container(
                width: 4,
                height: screenHeight * 0.08,
                decoration: BoxDecoration(
                  color: Color(0xFF3a3a3a),
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 4,
                      offset: Offset(2, 0),
                    ),
                  ],
                ),
              ),
            ),

            // LED Bulb (Edison/vintage style - screw base at top, glass hangs down)
            Positioned(
              left: screenWidth * 0.5 - 30,
              top: screenHeight * 0.10,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                width: 60,
                height: 90,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Bulb glow effect (centered on glass part)
                    if (_brightness > 0.1)
                      Positioned(
                        bottom: 0,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFFFFE12C).withOpacity(0.6 * _brightness),
                                blurRadius: 50 * _brightness,
                                spreadRadius: 15 * _brightness,
                              ),
                              BoxShadow(
                                color: Color(0xFFFFE12C).withOpacity(0.4 * _brightness),
                                blurRadius: 80 * _brightness,
                                spreadRadius: 25 * _brightness,
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Bulb shape
                    CustomPaint(
                      size: Size(60, 90),
                      painter: BulbPainter(brightness: _brightness),
                    ),
                    // Pulse animation (centered on glass part)
                    if (_brightness > 0.3)
                      Positioned(
                        bottom: 0,
                        child: AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            return Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFFFFE12C).withOpacity(0.3 * _brightness * _pulseAnimation.value),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Lamp Shade (Black metal cover) - Drawn AFTER bulb so it appears in front
            Positioned(
              left: screenWidth * 0.5 - 70,
              top: screenHeight * 0.08,
              child: Container(
                width: 140,
                height: 60,
                child: CustomPaint(
                  painter: LampShadePainter(),
                ),
              ),
            ),

            // Light Cone
            Positioned(
              left: screenWidth * 0.5 - screenWidth * 0.8,
              width: screenWidth * 1.6,
              top: screenHeight * 0.17,
              child: ClipPath(
                clipper: LightConeClipper(),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  height: screenHeight * 0.65,
                  decoration: BoxDecoration(
                    gradient: _brightness > 0
                        ? LinearGradient(
                      colors: [
                        Color(0xFFFFE12C).withOpacity(0.4 * _brightness),
                        Color(0xFFFFE12C).withOpacity(0.25 * _brightness),
                        Color(0xFFFFE12C).withOpacity(0.1 * _brightness),
                        Colors.transparent,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.3, 0.6, 1.0],
                    )
                        : null,
                  ),
                ),
              ),
            ),

            // Login Dialog - Made more compact
            Center(
              child: Padding(
                padding: EdgeInsets.only(
                  top: screenHeight * 0.04,
                  left: screenWidth * 0.08,
                  right: screenWidth * 0.08,
                ),
                child: AnimatedOpacity(
                  duration: Duration(milliseconds: 400),
                  opacity: (_brightness - 0.1).clamp(0.0, 1.0),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 400),
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFFFFFF).withOpacity(0.95 * (_brightness - 0.1).clamp(0.0, 1.0)),
                          Color(0xFFFFF8E1).withOpacity(0.9 * (_brightness - 0.1).clamp(0.0, 1.0)),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: _brightness > 0.3
                          ? [
                        BoxShadow(
                          color: Color(0xFFFFE12C).withOpacity(0.2 * _brightness),
                          blurRadius: 40,
                          offset: Offset(0, 20),
                          spreadRadius: -5,
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15 * _brightness),
                          blurRadius: 60,
                          offset: Offset(0, 30),
                          spreadRadius: -10,
                        ),
                      ]
                          : [],
                      border: Border.all(
                        color: Color(0xFFFFE12C).withOpacity(0.3 * _brightness),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header - More compact
                        AnimatedOpacity(
                          duration: Duration(milliseconds: 400),
                          opacity: (_brightness - 0.15).clamp(0.0, 1.0),
                          child: Column(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFFFFE12C).withOpacity(0.2),
                                      Color(0xFFFFD700).withOpacity(0.1),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFFFFE12C).withOpacity(0.3 * _brightness),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.lightbulb_rounded,
                                  size: 32,
                                  color: Color(0xFFFFE12C),
                                ),
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Welcome Back',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1a1a1a),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Turn up the lights to sign in',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF666666),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),

                        // Email Field - More compact
                        AnimatedOpacity(
                          duration: Duration(milliseconds: 400),
                          opacity: (_brightness - 0.2).clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: Colors.white.withOpacity(0.7),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFFFFE12C).withOpacity(0.1 * _brightness),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _emailController,
                              enabled: _brightness > 0.4,
                              style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF1a1a1a),
                              ),
                              decoration: InputDecoration(
                                labelText: 'Email Address',
                                labelStyle: TextStyle(
                                  color: Color(0xFF666666),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                                prefixIcon: Container(
                                  margin: EdgeInsets.all(10),
                                  padding: EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFFFFE12C).withOpacity(0.2),
                                        Color(0xFFFFD700).withOpacity(0.1),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.email_outlined,
                                    color: Color(0xFFFFE12C),
                                    size: 18,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: Colors.transparent,
                                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 14),

                        // Password Field - More compact
                        AnimatedOpacity(
                          duration: Duration(milliseconds: 400),
                          opacity: (_brightness - 0.25).clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: Colors.white.withOpacity(0.7),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFFFFE12C).withOpacity(0.1 * _brightness),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              enabled: _brightness > 0.4,
                              style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF1a1a1a),
                              ),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                labelStyle: TextStyle(
                                  color: Color(0xFF666666),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                                prefixIcon: Container(
                                  margin: EdgeInsets.all(10),
                                  padding: EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFFFFE12C).withOpacity(0.2),
                                        Color(0xFFFFD700).withOpacity(0.1),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.lock_outline_rounded,
                                    color: Color(0xFFFFE12C),
                                    size: 18,
                                  ),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    color: Color(0xFF666666),
                                    size: 20,
                                  ),
                                  onPressed: _brightness > 0.4
                                      ? () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  }
                                      : null,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: Colors.transparent,
                                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 8),

                        // Forgot Password
                        AnimatedOpacity(
                          duration: Duration(milliseconds: 400),
                          opacity: (_brightness - 0.3).clamp(0.0, 1.0),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _brightness > 0.5
                                  ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Forgot password clicked'),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: Color(0xFFFFE12C),
                                  ),
                                );
                              }
                                  : null,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              ),
                              child: Text(
                                'Forgot Password?',
                                style: TextStyle(
                                  color: Color(0xFFFFE12C),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 8),

                        // Sign In Button
                        AnimatedOpacity(
                          duration: Duration(milliseconds: 400),
                          opacity: (_brightness - 0.3).clamp(0.0, 1.0),
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: _brightness > 0.5
                                  ? LinearGradient(
                                colors: [
                                  Color(0xFFFFE12C),
                                  Color(0xFFFFD700),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                                  : LinearGradient(
                                colors: [
                                  Color(0xFFCCCCCC),
                                  Color(0xFFAAAAAA),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: _brightness > 0.5
                                  ? [
                                BoxShadow(
                                  color: Color(0xFFFFE12C).withOpacity(0.4),
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                  spreadRadius: -5,
                                ),
                              ]
                                  : [],
                            ),
                            child: ElevatedButton(
                              onPressed: _brightness > 0.5
                                  ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        Icon(Icons.check_circle, color: Colors.white),
                                        SizedBox(width: 12),
                                        Text('Signed in successfully!'),
                                      ],
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: Color(0xFF4CAF50),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                'Sign In',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: _brightness > 0.5 ? Color(0xFF1a1a1a) : Color(0xFF666666),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 16),

                        // Sign Up Link
                        AnimatedOpacity(
                          duration: Duration(milliseconds: 400),
                          opacity: (_brightness - 0.35).clamp(0.0, 1.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Don't have an account? ",
                                style: TextStyle(
                                  color: Color(0xFF666666),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              GestureDetector(
                                onTap: _brightness > 0.5
                                    ? () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Sign up clicked'),
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: Color(0xFFFFE12C),
                                    ),
                                  );
                                }
                                    : null,
                                child: Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    color: Color(0xFFFFE12C),
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Brightness Slider - Positioned with proper spacing
            Positioned(
              bottom: 40,
              left: screenWidth * 0.08,
              right: screenWidth * 0.08,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF1a1a1a).withOpacity(0.9),
                      Color(0xFF2a2a2a).withOpacity(0.9),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Color(0xFFFFE12C).withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 30,
                      offset: Offset(0, 10),
                    ),
                    BoxShadow(
                      color: Color(0xFFFFE12C).withOpacity(0.2 * _brightness),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Color(0xFF3a3a3a),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.lightbulb_outline,
                            color: Colors.white.withOpacity(0.5),
                            size: 18,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: SliderTheme(
                            data: SliderThemeData(
                              trackHeight: 6,
                              thumbShape: CustomThumbShape(
                                thumbRadius: 12,
                                brightness: _brightness,
                              ),
                              overlayShape: RoundSliderOverlayShape(overlayRadius: 20),
                              activeTrackColor: Color(0xFFFFE12C),
                              inactiveTrackColor: Color(0xFF3a3a3a),
                              overlayColor: Color(0xFFFFE12C).withOpacity(0.2),
                            ),
                            child: Slider(
                              value: _brightness,
                              min: 0.0,
                              max: 1.0,
                              onChanged: (value) {
                                setState(() {
                                  _brightness = value;
                                });
                              },
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFFFE12C).withOpacity(_brightness),
                                Color(0xFFFFD700).withOpacity(_brightness),
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: _brightness > 0.3
                                ? [
                              BoxShadow(
                                color: Color(0xFFFFE12C).withOpacity(0.5 * _brightness),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ]
                                : [],
                          ),
                          child: Icon(
                            Icons.lightbulb,
                            color: _brightness > 0.5 ? Color(0xFF1a1a1a) : Colors.white.withOpacity(_brightness),
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Brightness',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFFFE12C).withOpacity(0.2),
                                Color(0xFFFFD700).withOpacity(0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Color(0xFFFFE12C).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            '${(_brightness * 100).toInt()}%',
                            style: TextStyle(
                              color: Color(0xFFFFE12C),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom Painter for Lamp Shade
class LampShadePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        colors: [
          Color(0xFF1a1a1a),
          Color(0xFF2a2a2a),
          Color(0xFF1a1a1a),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    Path path = Path();

    // Top cap
    path.moveTo(size.width * 0.42, 0);
    path.lineTo(size.width * 0.58, 0);
    path.lineTo(size.width * 0.56, size.height * 0.15);
    path.lineTo(size.width * 0.44, size.height * 0.15);
    path.close();

    // Main shade cone
    path.moveTo(size.width * 0.44, size.height * 0.15);
    path.lineTo(size.width * 0.56, size.height * 0.15);
    path.lineTo(size.width * 0.85, size.height);
    path.lineTo(size.width * 0.15, size.height);
    path.close();

    canvas.drawPath(path, paint);

    // Highlight on shade
    final highlightPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.15),
          Colors.transparent,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, size.height * 0.15, size.width * 0.4, size.height * 0.5));

    Path highlightPath = Path();
    highlightPath.moveTo(size.width * 0.15, size.height);
    highlightPath.lineTo(size.width * 0.44, size.height * 0.15);
    highlightPath.lineTo(size.width * 0.5, size.height * 0.15);
    highlightPath.lineTo(size.width * 0.35, size.height);
    highlightPath.close();

    canvas.drawPath(highlightPath, highlightPaint);

    // Inner rim shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..shader = LinearGradient(
        colors: [
          Colors.black.withOpacity(0.6),
          Colors.black.withOpacity(0.3),
        ],
      ).createShader(Rect.fromLTWH(0, size.height * 0.9, size.width, size.height * 0.1));

    canvas.drawLine(
      Offset(size.width * 0.15, size.height),
      Offset(size.width * 0.85, size.height),
      shadowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom Painter for Edison Bulb (Upside down - screw base at top)
class BulbPainter extends CustomPainter {
  final double brightness;

  BulbPainter({required this.brightness});

  @override
  void paint(Canvas canvas, Size size) {
    final bulbPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Color.lerp(
        Color(0xFF4a4a4a),
        Color(0xFFFFE12C),
        brightness,
      )!;

    // Bulb base at TOP (metal screw threads)
    final basePaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        colors: [
          Color(0xFF3a3a3a),
          Color(0xFF5a5a5a),
          Color(0xFF3a3a3a),
        ],
      ).createShader(Rect.fromLTWH(size.width * 0.25, 0, size.width * 0.5, size.height * 0.25));

    // Top contact (inside lampshade)
    final contactPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Color(0xFF2a2a2a);

    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.05),
      size.width * 0.15,
      contactPaint,
    );

    // Screw base threads
    final basePath = Path();
    basePath.moveTo(size.width * 0.3, size.height * 0.12);
    basePath.lineTo(size.width * 0.7, size.height * 0.12);
    basePath.lineTo(size.width * 0.68, size.height * 0.22);
    basePath.lineTo(size.width * 0.32, size.height * 0.22);
    basePath.close();

    canvas.drawPath(basePath, basePaint);

    // Thread lines
    final threadPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Color(0xFF2a2a2a);

    for (double i = 0.13; i < 0.21; i += 0.02) {
      canvas.drawLine(
        Offset(size.width * 0.3, size.height * i),
        Offset(size.width * 0.7, size.height * i),
        threadPaint,
      );
    }

    // Main glass bulb body hanging DOWN (rounded rectangle shape)
    final bulbPath = Path();
    final bulbRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(size.width * 0.2, size.height * 0.22, size.width * 0.6, size.height * 0.65),
      topLeft: Radius.circular(size.width * 0.15),
      topRight: Radius.circular(size.width * 0.15),
      bottomLeft: Radius.circular(size.width * 0.3),
      bottomRight: Radius.circular(size.width * 0.3),
    );
    bulbPath.addRRect(bulbRect);

    canvas.drawPath(bulbPath, bulbPaint);

    // Filament inside bulb (visible when lit) - in the middle of glass part
    if (brightness > 0.2) {
      final filamentPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Color(0xFFFFE12C).withOpacity(brightness * 0.8);

      final filamentPath = Path();
      filamentPath.moveTo(size.width * 0.5, size.height * 0.4);
      filamentPath.quadraticBezierTo(
        size.width * 0.4, size.height * 0.5,
        size.width * 0.5, size.height * 0.6,
      );
      filamentPath.quadraticBezierTo(
        size.width * 0.6, size.height * 0.5,
        size.width * 0.5, size.height * 0.4,
      );

      canvas.drawPath(filamentPath, filamentPaint);
    }

    // Glass reflection on the bulb
    final reflectionPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.3),
          Colors.transparent,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(size.width * 0.25, size.height * 0.35, size.width * 0.2, size.height * 0.3));

    final reflectionPath = Path();
    reflectionPath.moveTo(size.width * 0.28, size.height * 0.38);
    reflectionPath.quadraticBezierTo(
      size.width * 0.32, size.height * 0.4,
      size.width * 0.3, size.height * 0.55,
    );
    reflectionPath.lineTo(size.width * 0.26, size.height * 0.52);
    reflectionPath.close();

    canvas.drawPath(reflectionPath, reflectionPaint);
  }

  @override
  bool shouldRepaint(BulbPainter oldDelegate) => oldDelegate.brightness != brightness;
}

// Custom Clipper for Light Cone
class LightConeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(size.width * 0.45, 0);
    path.lineTo(size.width * 0.15, size.height);
    path.lineTo(size.width * 0.85, size.height);
    path.lineTo(size.width * 0.55, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}

// Custom Thumb Shape for Slider
class CustomThumbShape extends SliderComponentShape {
  final double thumbRadius;
  final double brightness;

  const CustomThumbShape({
    required this.thumbRadius,
    required this.brightness,
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(thumbRadius);
  }

  @override
  void paint(
      PaintingContext context,
      Offset center, {
        required Animation<double> activationAnimation,
        required Animation<double> enableAnimation,
        required bool isDiscrete,
        required TextPainter labelPainter,
        required RenderBox parentBox,
        required SliderThemeData sliderTheme,
        required TextDirection textDirection,
        required double value,
        required double textScaleFactor,
        required Size sizeWithOverflow,
      }) {
    final Canvas canvas = context.canvas;

    // Outer glow
    if (brightness > 0.3) {
      final glowPaint = Paint()
        ..color = Color(0xFFFFE12C).withOpacity(0.3 * brightness)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(center, thumbRadius + 8, glowPaint);
    }

    // Gradient fill
    final rect = Rect.fromCircle(center: center, radius: thumbRadius);
    final gradient = LinearGradient(
      colors: [
        Color(0xFFFFE12C),
        Color(0xFFFFD700),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, thumbRadius, paint);

    // Border
    final borderPaint = Paint()
      ..color = Color(0xFF1a1a1a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawCircle(center, thumbRadius, borderPaint);
  }
}