import 'package:flutter/material.dart';

class lamp_advanced extends StatefulWidget {
  @override
  State<lamp_advanced> createState() => _lamp_advancedState();
}

class _lamp_advancedState extends State<lamp_advanced> with TickerProviderStateMixin {
  double _brightness = 0.0;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isEmailFocused = false;
  bool _isPasswordFocused = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();

    // Pulse animation for bulb
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Shimmer animation for dialog
    _shimmerController = AnimationController(
      duration: Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();

    _shimmerAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    // Float animation for dialog
    _floatController = AnimationController(
      duration: Duration(milliseconds: 3500),
      vsync: this,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _pulseController.dispose();
    _shimmerController.dispose();
    _floatController.dispose();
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

            // Light Cone - More natural and diffused
            if (_brightness > 0)
              Positioned(
                left: 0,
                right: 0,
                top: screenHeight * 0.17,
                height: screenHeight * 0.65,
                child: CustomPaint(
                  painter: LightConePainter(brightness: _brightness),
                ),
              ),

            // Login Dialog - Enhanced with animations and better design
            Center(
              child: AnimatedBuilder(
                animation: _floatAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _floatAnimation.value * _brightness),
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: screenHeight * 0.04,
                        left: screenWidth * 0.08,
                        right: screenWidth * 0.08,
                      ),
                      child: AnimatedOpacity(
                        duration: Duration(milliseconds: 600),
                        curve: Curves.easeOut,
                        opacity: (_brightness - 0.1).clamp(0.0, 1.0),
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 600),
                          curve: Curves.easeOut,
                          padding: EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFFFFFFF).withOpacity(0.98 * (_brightness - 0.1).clamp(0.0, 1.0)),
                                Color(0xFFFFFBF0).withOpacity(0.95 * (_brightness - 0.1).clamp(0.0, 1.0)),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: _brightness > 0.2
                                ? [
                              // Main depth shadow
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2 * _brightness),
                                blurRadius: 50,
                                offset: Offset(0, 20),
                                spreadRadius: -8,
                              ),
                              // Golden glow
                              BoxShadow(
                                color: Color(0xFFFFE12C).withOpacity(0.3 * _brightness),
                                blurRadius: 40,
                                offset: Offset(0, 10),
                                spreadRadius: -5,
                              ),
                              // Top light reflection
                              BoxShadow(
                                color: Color(0xFFFFE12C).withOpacity(0.2 * _brightness),
                                blurRadius: 30,
                                offset: Offset(0, -8),
                                spreadRadius: -10,
                              ),
                            ]
                                : [],
                            border: Border.all(
                              color: Color(0xFFFFE12C).withOpacity(0.4 * _brightness),
                              width: 2.5,
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Shimmer effect overlay
                              if (_brightness > 0.5)
                                Positioned.fill(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(26),
                                    child: AnimatedBuilder(
                                      animation: _shimmerAnimation,
                                      builder: (context, child) {
                                        return Transform.translate(
                                          offset: Offset(_shimmerAnimation.value * screenWidth * 0.5, 0),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.transparent,
                                                  Color(0xFFFFE12C).withOpacity(0.1 * _brightness),
                                                  Colors.transparent,
                                                ],
                                                stops: [0.0, 0.5, 1.0],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),

                              // Main content
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Header with icon animation
                                  AnimatedOpacity(
                                    duration: Duration(milliseconds: 500),
                                    opacity: (_brightness - 0.15).clamp(0.0, 1.0),
                                    child: Column(
                                      children: [
                                        // Animated icon
                                        AnimatedBuilder(
                                          animation: _pulseAnimation,
                                          builder: (context, child) {
                                            return Transform.scale(
                                              scale: 0.95 + (0.05 * _pulseAnimation.value * _brightness),
                                              child: Container(
                                                padding: EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  gradient: RadialGradient(
                                                    colors: [
                                                      Color(0xFFFFE12C).withOpacity(0.25),
                                                      Color(0xFFFFD700).withOpacity(0.15),
                                                      Color(0xFFFFB612).withOpacity(0.05),
                                                    ],
                                                  ),
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Color(0xFFFFE12C).withOpacity(0.4 * _brightness),
                                                      blurRadius: 25,
                                                      spreadRadius: 4,
                                                    ),
                                                  ],
                                                ),
                                                child: Icon(
                                                  Icons.lightbulb_rounded,
                                                  size: 36,
                                                  color: Color(0xFFFFE12C),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        SizedBox(height: 16),
                                        ShaderMask(
                                          shaderCallback: (bounds) => LinearGradient(
                                            colors: [
                                              Color(0xFF1a1a1a),
                                              Color(0xFF2a2a2a),
                                            ],
                                          ).createShader(bounds),
                                          child: Text(
                                            'Welcome Back',
                                            style: TextStyle(
                                              fontSize: 28,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          'Turn up the lights to sign in',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Color(0xFF666666),
                                            fontWeight: FontWeight.w500,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 24),

                                  // Email Field with focus animation
                                  AnimatedOpacity(
                                    duration: Duration(milliseconds: 500),
                                    opacity: (_brightness - 0.2).clamp(0.0, 1.0),
                                    child: AnimatedContainer(
                                      duration: Duration(milliseconds: 300),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        color: Colors.white.withOpacity(0.8),
                                        border: Border.all(
                                          color: _isEmailFocused && _brightness > 0.4
                                              ? Color(0xFFFFE12C)
                                              : Colors.transparent,
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _isEmailFocused && _brightness > 0.4
                                                ? Color(0xFFFFE12C).withOpacity(0.3)
                                                : Color(0xFFFFE12C).withOpacity(0.1 * _brightness),
                                            blurRadius: _isEmailFocused ? 20 : 12,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: TextField(
                                        controller: _emailController,
                                        enabled: _brightness > 0.4,
                                        onTap: () => setState(() => _isEmailFocused = true),
                                        onTapOutside: (_) => setState(() => _isEmailFocused = false),
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Color(0xFF1a1a1a),
                                          fontWeight: FontWeight.w500,
                                        ),
                                        decoration: InputDecoration(
                                          labelText: 'Email Address',
                                          labelStyle: TextStyle(
                                            color: Color(0xFF666666),
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                          prefixIcon: Container(
                                            margin: EdgeInsets.all(12),
                                            padding: EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Color(0xFFFFE12C).withOpacity(0.25),
                                                  Color(0xFFFFD700).withOpacity(0.15),
                                                ],
                                              ),
                                              borderRadius: BorderRadius.circular(10),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Color(0xFFFFE12C).withOpacity(0.2),
                                                  blurRadius: 8,
                                                  spreadRadius: 1,
                                                ),
                                              ],
                                            ),
                                            child: Icon(
                                              Icons.email_outlined,
                                              color: Color(0xFFFFE12C),
                                              size: 20,
                                            ),
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(16),
                                            borderSide: BorderSide.none,
                                          ),
                                          filled: true,
                                          fillColor: Colors.transparent,
                                          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16),

                                  // Password Field with focus animation
                                  AnimatedOpacity(
                                    duration: Duration(milliseconds: 500),
                                    opacity: (_brightness - 0.25).clamp(0.0, 1.0),
                                    child: AnimatedContainer(
                                      duration: Duration(milliseconds: 300),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        color: Colors.white.withOpacity(0.8),
                                        border: Border.all(
                                          color: _isPasswordFocused && _brightness > 0.4
                                              ? Color(0xFFFFE12C)
                                              : Colors.transparent,
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _isPasswordFocused && _brightness > 0.4
                                                ? Color(0xFFFFE12C).withOpacity(0.3)
                                                : Color(0xFFFFE12C).withOpacity(0.1 * _brightness),
                                            blurRadius: _isPasswordFocused ? 20 : 12,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: TextField(
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        enabled: _brightness > 0.4,
                                        onTap: () => setState(() => _isPasswordFocused = true),
                                        onTapOutside: (_) => setState(() => _isPasswordFocused = false),
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Color(0xFF1a1a1a),
                                          fontWeight: FontWeight.w500,
                                        ),
                                        decoration: InputDecoration(
                                          labelText: 'Password',
                                          labelStyle: TextStyle(
                                            color: Color(0xFF666666),
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                          prefixIcon: Container(
                                            margin: EdgeInsets.all(12),
                                            padding: EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Color(0xFFFFE12C).withOpacity(0.25),
                                                  Color(0xFFFFD700).withOpacity(0.15),
                                                ],
                                              ),
                                              borderRadius: BorderRadius.circular(10),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Color(0xFFFFE12C).withOpacity(0.2),
                                                  blurRadius: 8,
                                                  spreadRadius: 1,
                                                ),
                                              ],
                                            ),
                                            child: Icon(
                                              Icons.lock_outline_rounded,
                                              color: Color(0xFFFFE12C),
                                              size: 20,
                                            ),
                                          ),
                                          suffixIcon: IconButton(
                                            icon: Icon(
                                              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                              color: Color(0xFF666666),
                                              size: 22,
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
                                            borderRadius: BorderRadius.circular(16),
                                            borderSide: BorderSide.none,
                                          ),
                                          filled: true,
                                          fillColor: Colors.transparent,
                                          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10),

                                  // Forgot Password
                                  AnimatedOpacity(
                                    duration: Duration(milliseconds: 500),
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
                                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        ),
                                        child: Text(
                                          'Forgot Password?',
                                          style: TextStyle(
                                            color: Color(0xFFFFE12C),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8),

                                  // Sign In Button with gradient and animation
                                  AnimatedOpacity(
                                    duration: Duration(milliseconds: 500),
                                    opacity: (_brightness - 0.3).clamp(0.0, 1.0),
                                    child: AnimatedContainer(
                                      duration: Duration(milliseconds: 300),
                                      width: double.infinity,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        gradient: _brightness > 0.5
                                            ? LinearGradient(
                                          colors: [
                                            Color(0xFFFFE12C),
                                            Color(0xFFFFD700),
                                            Color(0xFFFFB612),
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
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: _brightness > 0.5
                                            ? [
                                          BoxShadow(
                                            color: Color(0xFFFFE12C).withOpacity(0.5),
                                            blurRadius: 25,
                                            offset: Offset(0, 12),
                                            spreadRadius: -3,
                                          ),
                                          BoxShadow(
                                            color: Color(0xFFFFE12C).withOpacity(0.3),
                                            blurRadius: 15,
                                            offset: Offset(0, 6),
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
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                        ),
                                        child: Text(
                                          'Sign In',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                            color: _brightness > 0.5 ? Color(0xFF1a1a1a) : Color(0xFF666666),
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 18),

                                  // Sign Up Link
                                  AnimatedOpacity(
                                    duration: Duration(milliseconds: 500),
                                    opacity: (_brightness - 0.35).clamp(0.0, 1.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Don't have an account? ",
                                          style: TextStyle(
                                            color: Color(0xFF666666),
                                            fontSize: 14,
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
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Enhanced Brightness Slider with premium design
            Positioned(
              bottom: 40,
              left: screenWidth * 0.08,
              right: screenWidth * 0.08,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 400),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1a1a1a).withOpacity(0.95),
                      Color(0xFF2a2520).withOpacity(0.95),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Color(0xFFFFE12C).withOpacity(0.35 + 0.25 * _brightness),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.6),
                      blurRadius: 40,
                      offset: Offset(0, 15),
                    ),
                    BoxShadow(
                      color: Color(0xFFFFE12C).withOpacity(0.3 * _brightness),
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Slider controls
                    Row(
                      children: [
                        // Left icon
                        AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFF2a2a2a),
                                Color(0xFF3a3a3a),
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.4),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.lightbulb_outline,
                            color: Colors.white.withOpacity(0.5 + 0.3 * _brightness),
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 16),

                        // Slider
                        Expanded(
                          child: SliderTheme(
                            data: SliderThemeData(
                              trackHeight: 8,
                              thumbShape: EnhancedThumbShape(
                                thumbRadius: 14,
                                brightness: _brightness,
                              ),
                              overlayShape: RoundSliderOverlayShape(overlayRadius: 24),
                              activeTrackColor: Color(0xFFFFE12C),
                              inactiveTrackColor: Color(0xFF3a3a3a),
                              overlayColor: Color(0xFFFFE12C).withOpacity(0.25),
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
                        SizedBox(width: 16),

                        // Right animated icon
                        AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: 1.0 + (0.05 * _pulseAnimation.value * _brightness),
                              child: AnimatedContainer(
                                duration: Duration(milliseconds: 300),
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: _brightness > 0.3
                                      ? LinearGradient(
                                    colors: [
                                      Color(0xFFFFE12C).withOpacity(0.4 + 0.6 * _brightness),
                                      Color(0xFFFFD700).withOpacity(0.3 + 0.7 * _brightness),
                                    ],
                                  )
                                      : LinearGradient(
                                    colors: [
                                      Color(0xFF3a3a3a),
                                      Color(0xFF2a2a2a),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: _brightness > 0.3
                                      ? [
                                    BoxShadow(
                                      color: Color(0xFFFFE12C).withOpacity(0.6 * _brightness),
                                      blurRadius: 20,
                                      spreadRadius: 4,
                                    ),
                                    BoxShadow(
                                      color: Color(0xFFFFE12C).withOpacity(0.4 * _brightness),
                                      blurRadius: 35,
                                      spreadRadius: 8,
                                    ),
                                  ]
                                      : [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.4),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.lightbulb,
                                  color: _brightness > 0.5
                                      ? Color(0xFF1a1a1a)
                                      : Colors.white.withOpacity(0.3 + 0.7 * _brightness),
                                  size: 20,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Info row with animated percentage
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFFFFE12C),
                                    Color(0xFFFFD700),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFFFFE12C).withOpacity(0.6 * _brightness),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Brightness Level',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7 + 0.2 * _brightness),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFFFE12C).withOpacity(0.25 + 0.15 * _brightness),
                                Color(0xFFFFD700).withOpacity(0.15 + 0.15 * _brightness),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Color(0xFFFFE12C).withOpacity(0.4 + 0.3 * _brightness),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFFFFE12C).withOpacity(0.3 * _brightness),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.wb_sunny_outlined,
                                size: 14,
                                color: Color(0xFFFFE12C),
                              ),
                              SizedBox(width: 6),
                              Text(
                                '${(_brightness * 100).toInt()}%',
                                style: TextStyle(
                                  color: Color(0xFFFFE12C),
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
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

// Custom Painter for Beautiful Volumetric Light
class LightConePainter extends CustomPainter {
  final double brightness;

  LightConePainter({required this.brightness});

  @override
  void paint(Canvas canvas, Size size) {
    if (brightness <= 0) return;

    final centerX = size.width * 0.5;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Main volumetric light cone with beautiful gradient
    final conePath = Path();
    conePath.moveTo(centerX - 20, 0);

    // Gentle curves for natural light spread
    conePath.cubicTo(
      centerX - size.width * 0.15, size.height * 0.2,
      centerX - size.width * 0.3, size.height * 0.6,
      centerX - size.width * 0.42, size.height,
    );

    conePath.lineTo(centerX + size.width * 0.42, size.height);

    conePath.cubicTo(
      centerX + size.width * 0.3, size.height * 0.6,
      centerX + size.width * 0.15, size.height * 0.2,
      centerX + 20, 0,
    );

    conePath.close();

    // Layer 1: Outer soft glow
    final outerPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Color(0xFFFFE12C).withOpacity(0.08 * brightness),
          Color(0xFFFFD700).withOpacity(0.06 * brightness),
          Color(0xFFFFB612).withOpacity(0.04 * brightness),
          Colors.transparent,
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.4, 0.7, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    // Draw outer glow with expanded path
    final outerPath = Path();
    outerPath.moveTo(centerX - 35, 0);
    outerPath.cubicTo(
      centerX - size.width * 0.18, size.height * 0.2,
      centerX - size.width * 0.35, size.height * 0.6,
      centerX - size.width * 0.48, size.height,
    );
    outerPath.lineTo(centerX + size.width * 0.48, size.height);
    outerPath.cubicTo(
      centerX + size.width * 0.35, size.height * 0.6,
      centerX + size.width * 0.18, size.height * 0.2,
      centerX + 35, 0,
    );
    outerPath.close();
    canvas.drawPath(outerPath, outerPaint);

    // Layer 2: Middle atmospheric layer
    final middlePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Color(0xFFFFE12C).withOpacity(0.18 * brightness),
          Color(0xFFFFE12C).withOpacity(0.14 * brightness),
          Color(0xFFFFD700).withOpacity(0.10 * brightness),
          Color(0xFFFFB612).withOpacity(0.05 * brightness),
          Colors.transparent,
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    canvas.drawPath(conePath, middlePaint);

    // Layer 3: Bright center beam
    final centerBeamPath = Path();
    centerBeamPath.moveTo(centerX - 12, 0);
    centerBeamPath.cubicTo(
      centerX - size.width * 0.08, size.height * 0.25,
      centerX - size.width * 0.15, size.height * 0.65,
      centerX - size.width * 0.22, size.height,
    );
    centerBeamPath.lineTo(centerX + size.width * 0.22, size.height);
    centerBeamPath.cubicTo(
      centerX + size.width * 0.15, size.height * 0.65,
      centerX + size.width * 0.08, size.height * 0.25,
      centerX + 12, 0,
    );
    centerBeamPath.close();

    final centerPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Color(0xFFFFE12C).withOpacity(0.35 * brightness),
          Color(0xFFFFE12C).withOpacity(0.25 * brightness),
          Color(0xFFFFD700).withOpacity(0.18 * brightness),
          Color(0xFFFFD700).withOpacity(0.10 * brightness),
          Color(0xFFFFB612).withOpacity(0.05 * brightness),
          Colors.transparent,
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.15, 0.35, 0.6, 0.8, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    canvas.drawPath(centerBeamPath, centerPaint);

    // Layer 4: Bright core (narrow, intense center)
    final corePath = Path();
    corePath.moveTo(centerX - 6, 0);
    corePath.cubicTo(
      centerX - 30, size.height * 0.3,
      centerX - 60, size.height * 0.7,
      centerX - 90, size.height,
    );
    corePath.lineTo(centerX + 90, size.height);
    corePath.cubicTo(
      centerX + 60, size.height * 0.7,
      centerX + 30, size.height * 0.3,
      centerX + 6, 0,
    );
    corePath.close();

    final corePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Color(0xFFFFE12C).withOpacity(0.5 * brightness),
          Color(0xFFFFE12C).withOpacity(0.35 * brightness),
          Color(0xFFFFD700).withOpacity(0.25 * brightness),
          Color(0xFFFFD700).withOpacity(0.15 * brightness),
          Colors.transparent,
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.2, 0.45, 0.7, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    canvas.drawPath(corePath, corePaint);

    // Layer 5: Soft edge highlights for depth
    if (brightness > 0.3) {
      final leftEdge = Paint()
        ..shader = LinearGradient(
          colors: [
            Color(0xFFFFE12C).withOpacity(0.12 * brightness),
            Color(0xFFFFD700).withOpacity(0.06 * brightness),
            Colors.transparent,
          ],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ).createShader(Rect.fromLTWH(0, 0, size.width * 0.3, size.height))
        ..style = PaintingStyle.fill;

      final leftPath = Path();
      leftPath.moveTo(centerX - 20, 0);
      leftPath.cubicTo(
        centerX - size.width * 0.15, size.height * 0.2,
        centerX - size.width * 0.3, size.height * 0.6,
        centerX - size.width * 0.42, size.height,
      );
      leftPath.lineTo(centerX - size.width * 0.38, size.height);
      leftPath.cubicTo(
        centerX - size.width * 0.28, size.height * 0.6,
        centerX - size.width * 0.14, size.height * 0.2,
        centerX - 18, 0,
      );
      leftPath.close();
      canvas.drawPath(leftPath, leftEdge);

      final rightEdge = Paint()
        ..shader = LinearGradient(
          colors: [
            Color(0xFFFFE12C).withOpacity(0.12 * brightness),
            Color(0xFFFFD700).withOpacity(0.06 * brightness),
            Colors.transparent,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(Rect.fromLTWH(size.width * 0.7, 0, size.width * 0.3, size.height))
        ..style = PaintingStyle.fill;

      final rightPath = Path();
      rightPath.moveTo(centerX + 20, 0);
      rightPath.cubicTo(
        centerX + size.width * 0.15, size.height * 0.2,
        centerX + size.width * 0.3, size.height * 0.6,
        centerX + size.width * 0.42, size.height,
      );
      rightPath.lineTo(centerX + size.width * 0.38, size.height);
      rightPath.cubicTo(
        centerX + size.width * 0.28, size.height * 0.6,
        centerX + size.width * 0.14, size.height * 0.2,
        centerX + 18, 0,
      );
      rightPath.close();
      canvas.drawPath(rightPath, rightEdge);
    }

    // Layer 6: Atmospheric scatter at the top (soft diffusion near lamp)
    if (brightness > 0.2) {
      final topGlowPaint = Paint()
        ..shader = RadialGradient(
          center: Alignment(0, 0),
          radius: 0.4,
          colors: [
            Color(0xFFFFE12C).withOpacity(0.25 * brightness),
            Color(0xFFFFE12C).withOpacity(0.15 * brightness),
            Color(0xFFFFD700).withOpacity(0.08 * brightness),
            Colors.transparent,
          ],
          stops: [0.0, 0.3, 0.6, 1.0],
        ).createShader(Rect.fromLTWH(centerX - 100, 0, 200, 150))
        ..style = PaintingStyle.fill;

      canvas.drawOval(
        Rect.fromLTWH(centerX - 100, -20, 200, 120),
        topGlowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(LightConePainter oldDelegate) =>
      oldDelegate.brightness != brightness;
}

// Remove the old clipper - not needed anymore

// Enhanced Custom Thumb Shape for Slider
class EnhancedThumbShape extends SliderComponentShape {
  final double thumbRadius;
  final double brightness;

  const EnhancedThumbShape({
    required this.thumbRadius,
    required this.brightness,
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(thumbRadius + 4);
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

    // Outer glow rings
    if (brightness > 0.2) {
      // Outer ring
      final outerGlowPaint = Paint()
        ..color = Color(0xFFFFE12C).withOpacity(0.2 * brightness)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 15);
      canvas.drawCircle(center, thumbRadius + 14, outerGlowPaint);

      // Middle ring
      final middleGlowPaint = Paint()
        ..color = Color(0xFFFFE12C).withOpacity(0.35 * brightness)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(center, thumbRadius + 8, middleGlowPaint);
    }

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(
      Offset(center.dx, center.dy + 2),
      thumbRadius,
      shadowPaint,
    );

    // Main gradient thumb
    final rect = Rect.fromCircle(center: center, radius: thumbRadius);
    final gradient = LinearGradient(
      colors: [
        Color(0xFFFFE12C),
        Color(0xFFFFD700),
        Color(0xFFFFB612),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, thumbRadius, paint);

    // Inner highlight
    final highlightPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.6),
          Colors.white.withOpacity(0.2),
          Colors.transparent,
        ],
        stops: [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(center.dx - thumbRadius * 0.3, center.dy - thumbRadius * 0.3),
        radius: thumbRadius * 0.6,
      ))
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(center.dx - thumbRadius * 0.25, center.dy - thumbRadius * 0.25),
      thumbRadius * 0.4,
      highlightPaint,
    );

    // Border
    final borderPaint = Paint()
      ..color = Color(0xFF1a1a1a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(center, thumbRadius, borderPaint);

    // Inner border for depth
    final innerBorderPaint = Paint()
      ..color = Color(0xFFFFFFFF).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, thumbRadius - 2, innerBorderPaint);
  }
}