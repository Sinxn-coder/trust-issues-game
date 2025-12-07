import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Force Landscape for a better gaming experience
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  // Hide status bar
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const TrustIssuesGame());
}

class TrustIssuesGame extends StatelessWidget {
  const TrustIssuesGame({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trust Issues',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        fontFamily: 'Courier', // Monospace font fits the theme
      ),
      home: const MainMenuScreen(),
    );
  }
}

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2C3E50), Color(0xFF000000)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ----------------------------------------------------------------
              // 1. DYNAMIC ICON RENDERER (Used for visual continuity in menu)
              // ----------------------------------------------------------------
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.redAccent, width: 4),
                  boxShadow: [
                    BoxShadow(color: Colors.redAccent.withOpacity(0.4), blurRadius: 20, spreadRadius: 5)
                  ]
                ),
                child: Stack(
                  children: [
                    // Troll face eyes (simple geometric)
                    Positioned(
                       top: 30, left: 20,
                       child: Container(width: 20, height: 20, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                    ),
                    Positioned(
                       top: 30, right: 20,
                       child: Container(width: 20, height: 20, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                    ),
                    Positioned(
                      bottom: 20, left: 20, right: 20,
                      child: Container(
                        height: 10, 
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10))
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              // Title with a glitch effect vibe
              const Text(
                "TRUST ISSUES",
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w900,
                  color: Colors.redAccent,
                  shadows: [
                    Shadow(offset: Offset(4, 4), color: Colors.black, blurRadius: 0),
                    Shadow(offset: Offset(-2, -2), color: Colors.white10, blurRadius: 10),
                  ],
                  letterSpacing: 4.0,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Use Landscape Mode for Best Experience",
                style: TextStyle(color: Colors.white.withOpacity(0.5)),
              ),
              const SizedBox(height: 50),
              _MenuButton(
                label: "START GAME",
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => const GameScreen(levelId: 1),
                      transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _MenuButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(color: Colors.redAccent.withOpacity(0.5), blurRadius: 20, spreadRadius: 2)
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// GAME ENGINE
// ---------------------------------------------------------------------------

class GameScreen extends StatefulWidget {
  final int levelId;

  const GameScreen({super.key, required this.levelId});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  // Game Loop
  late Ticker _ticker;
  Duration _lastTime = Duration.zero;

  // Physics Constants
  static const double gravity = 0.6;
  static const double jumpForce = -11.0;
  static const double moveSpeed = 5.0;
  static const double terminalVelocity = 15.0;
  
  // Game State
  bool _isLoading = true;
  Map<String, dynamic>? _levelData;
  
  // Player
  double _playerX = 100;
  double _playerY = 300;
  double _playerW = 32;
  double _playerH = 32;
  double _velocityX = 0;
  double _velocityY = 0;
  bool _isGrounded = false;
  bool _isDead = false;
  bool _isFinished = false;
  int _deathCount = 0;

  // Input
  bool _leftPressed = false;
  bool _rightPressed = false;

  // World
  List<Rect> _platforms = [];
  List<Rect> _spikes = [];
  Rect? _goal;
  
  // Visual Effects
  double _cameraShake = 0;
  
  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _loadLevel(widget.levelId);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (_lastTime == Duration.zero) _lastTime = elapsed;
    // Calculate delta time in seconds (limit to avoid huge jumps on lag)
    double dt = (elapsed - _lastTime).inMilliseconds / 1000.0;
    if (dt > 0.05) dt = 0.05; 
    _lastTime = elapsed;

    if (!_isLoading && !_isDead && !_isFinished) {
      // We run physics at a fixed step or simply per frame for this style
      _updatePhysics();
    }
    
    // Decrease shake
    if (_cameraShake > 0) {
      setState(() {
        _cameraShake = max(0, _cameraShake - 1);
      });
    }
  }

  Future<void> _loadLevel(int id) async {
    setState(() => _isLoading = true);
    
    // Simulate loading delay for effect
    await Future.delayed(const Duration(milliseconds: 500));

    // Hardcoded level data for reliability
    if (id == 1) {
      _levelData = {
        "name": "Level 1: Trust Issues",
        "hint": "Jump to the flag.",
        "start": const Offset(50, 200),
        "goal": const Rect.fromLTWH(700, 200, 40, 40),
        "platforms": [
          const Rect.fromLTWH(0, 300, 850, 50), // Ground
          const Rect.fromLTWH(200, 200, 100, 20),
          const Rect.fromLTWH(400, 150, 100, 20),
        ],
        "spikes": [
           // A spike pit
           const Rect.fromLTWH(550, 270, 80, 30),
        ],
        "traps": [
          // Falling platform right before goal
          {"type": "falling", "rect": const Rect.fromLTWH(600, 300, 150, 50)} 
        ]
      };
    } else {
      _levelData = {
        "name": "Level $id: Good Luck",
        "hint": "Don't die.",
        "start": const Offset(50, 100),
        "goal": const Rect.fromLTWH(750, 250, 40, 40),
        "platforms": [
           const Rect.fromLTWH(0, 350, 200, 50),
           const Rect.fromLTWH(300, 350, 200, 50),
           const Rect.fromLTWH(600, 350, 250, 50),
        ],
        "spikes": [
           const Rect.fromLTWH(200, 350, 100, 50), // Spike floor gap
           const Rect.fromLTWH(500, 350, 100, 50),
        ],
        "traps": []
      };
    }

    _resetLevelState();
    _ticker.start();
  }

  void _resetLevelState() {
    final data = _levelData!;
    final start = data['start'] as Offset;
    
    _playerX = start.dx;
    _playerY = start.dy;
    _velocityX = 0;
    _velocityY = 0;
    
    _platforms = List<Rect>.from(data['platforms']);
    _spikes = List<Rect>.from(data['spikes']);
    _goal = data['goal'];
    
    // Process traps into initial state
    final traps = data['traps'] as List;
    for(var t in traps) {
      if (t['type'] == 'falling') {
        _platforms.add(t['rect']);
      }
    }

    setState(() {
      _isLoading = false;
      _isDead = false;
      _isFinished = false;
      _cameraShake = 0;
    });
  }

  void _updatePhysics() {
    // 1. Apply Forces
    if (_leftPressed) _velocityX = -moveSpeed;
    else if (_rightPressed) _velocityX = moveSpeed;
    else _velocityX = 0;

    _velocityY += gravity;
    if (_velocityY > terminalVelocity) _velocityY = terminalVelocity;

    // 2. Move X
    double nextX = _playerX + _velocityX;
    Rect pRectX = Rect.fromLTWH(nextX, _playerY, _playerW, _playerH);
    
    // Wall Collisions
    for (var plat in _platforms) {
      if (pRectX.overlaps(plat)) {
        if (_velocityX > 0) {
          nextX = plat.left - _playerW;
        } else if (_velocityX < 0) {
          nextX = plat.right;
        }
        _velocityX = 0;
        break; // Stop checking
      }
    }
    _playerX = nextX;

    // 3. Move Y
    double nextY = _playerY + _velocityY;
    Rect pRectY = Rect.fromLTWH(_playerX, nextY, _playerW, _playerH);
    _isGrounded = false;

    // Floor/Ceiling Collisions
    for (var plat in _platforms) {
      if (pRectY.overlaps(plat)) {
        if (_velocityY > 0) {
          // Landing
          nextY = plat.top - _playerH;
          _isGrounded = true;
          _velocityY = 0;
        } else if (_velocityY < 0) {
          // Bonking head
          nextY = plat.bottom;
          _velocityY = 0;
        }
        break; 
      }
    }
    _playerY = nextY;

    // 4. Check Interactions (Spikes, Goal, Death Plane)
    Rect finalRect = Rect.fromLTWH(_playerX, _playerY, _playerW, _playerH);

    for (var spike in _spikes) {
      // Shrink hitbox slightly for fairness
      if (finalRect.deflate(5).overlaps(spike)) {
        _die("Spiked!");
        return;
      }
    }

    if (_goal != null && finalRect.overlaps(_goal!)) {
      _win();
      return;
    }

    if (_playerY > 800) {
      _die("You fell off.");
      return;
    }
    
    // Trigger traps (Simple distance check for falling platforms)
    // In a real implementation, we'd map traps to platform indices
    if (_isGrounded) {
       final traps = _levelData!['traps'] as List;
       for (var t in traps) {
         if (t['type'] == 'falling') {
           Rect r = t['rect'];
           // If standing on this trap
           if ((_playerX + _playerW/2) >= r.left && (_playerX + _playerW/2) <= r.right && (_playerY + _playerH) == r.top) {
             // It's the one. Schedule removal.
             if (!_platforms.contains(r)) continue; // Already processed
             
             // Trigger shake
             setState(() => _cameraShake = 5);
             
             Future.delayed(const Duration(milliseconds: 250), () {
               if(mounted) {
                 setState(() {
                   _platforms.remove(r); // Floor disappears
                 });
               }
             });
           }
         }
       }
    }

    setState(() {});
  }

  void _jump() {
    if (_isGrounded) {
      _velocityY = jumpForce;
    }
  }

  void _die(String reason) {
    if (_isDead) return;
    _isDead = true;
    _deathCount++;
    _cameraShake = 20;
    setState(() {});

    // Restart delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _resetLevelState();
    });
  }

  void _win() {
    if (_isFinished) return;
    _isFinished = true;
    setState(() {});
    
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => GameScreen(levelId: widget.levelId + 1))
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Stack(
        children: [
          // 1. GAME WORLD LAYER
          if (!_isLoading && _levelData != null)
            Positioned.fill(
              child: Transform.translate(
                offset: Offset(Random().nextDouble() * _cameraShake - (_cameraShake/2), Random().nextDouble() * _cameraShake - (_cameraShake/2)),
                child: CustomPaint(
                  painter: GameWorldPainter(
                    platforms: _platforms,
                    spikes: _spikes,
                    goal: _goal,
                    playerRect: Rect.fromLTWH(_playerX, _playerY, _playerW, _playerH),
                    playerVel: Offset(_velocityX, _velocityY),
                    isDead: _isDead,
                  ),
                ),
              ),
            ),

          // 2. HUD LAYER
          Positioned(
            top: 20,
            left: 20,
            child: Text(
              _levelData?['name'] ?? "",
              style: const TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          
          if (_levelData?['hint'] != null)
             Positioned(
               top: 60,
               left: 0, 
               right: 0,
               child: Center(
                 child: Text(
                   _levelData!['hint'],
                   style: TextStyle(
                     color: Colors.white.withOpacity(0.2), 
                     fontSize: 40, 
                     fontWeight: FontWeight.w900
                   ),
                 ),
               ),
             ),

          // 3. UI OVERLAYS (Win/Die)
          if (_isDead)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("WASTED", style: TextStyle(color: Colors.red, fontSize: 60, fontWeight: FontWeight.w900)),
                  Text("Retry $_deathCount", style: const TextStyle(color: Colors.white, fontSize: 20)),
                ],
              ),
            ),
            
          if (_isFinished)
            const Center(
              child: Text("LEVEL CLEARED", style: TextStyle(color: Colors.greenAccent, fontSize: 50, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 20, color: Colors.green)])),
            ),

          // 4. CONTROLS LAYER (Transparent)
          // Jump Button (Right Area)
          Positioned(
            right: 20,
            bottom: 20,
            child: _GlassButton(
              icon: Icons.arrow_upward_rounded,
              onTapDown: _jump,
            ),
          ),
          
          // Move Buttons (Left Area)
          Positioned(
            left: 20,
            bottom: 20,
            child: Row(
              children: [
                _GlassButton(
                  icon: Icons.arrow_back_rounded,
                  onTapDown: () => _leftPressed = true,
                  onTapUp: () => _leftPressed = false,
                ),
                const SizedBox(width: 20),
                _GlassButton(
                  icon: Icons.arrow_forward_rounded,
                  onTapDown: () => _rightPressed = true,
                  onTapUp: () => _rightPressed = false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CUSTOM PAINTERS (The "Real Images" Engine)
// ---------------------------------------------------------------------------

class GameWorldPainter extends CustomPainter {
  final List<Rect> platforms;
  final List<Rect> spikes;
  final Rect? goal;
  final Rect playerRect;
  final Offset playerVel;
  final bool isDead;

  GameWorldPainter({
    required this.platforms,
    required this.spikes,
    this.goal,
    required this.playerRect,
    required this.playerVel,
    required this.isDead,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Background Grid
    final Paint gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1;
    for (double i = 0; i < size.width; i += 50) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double i = 0; i < size.height; i += 50) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }

    // 2. Draw Platforms (Tech Style)
    final Paint platPaint = Paint()..color = const Color(0xFF4A69BD);
    final Paint platBorder = Paint()
      ..color = const Color(0xFF6A89CC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var r in platforms) {
      // Main block
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), platPaint);
      // Tech details
      canvas.drawRRect(RRect.fromRectAndRadius(r.deflate(2), const Radius.circular(2)), platBorder);
      // Diagonal lines texture
      canvas.save();
      canvas.clipRect(r);
      final pLine = Paint()..color = Colors.black12..strokeWidth=2;
      for(double k = -r.height; k < r.width; k+=20) {
        canvas.drawLine(Offset(r.left + k, r.bottom), Offset(r.left + k + 20, r.top), pLine);
      }
      canvas.restore();
    }

    // 3. Draw Spikes (Menacing Red Triangles)
    final Paint spikePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE55039), Color(0xFFB33939)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)); // simplified shader bounds

    for (var r in spikes) {
      // Draw multiple triangles per rect
      double spikeWidth = 20.0;
      int count = (r.width / spikeWidth).ceil();
      Path path = Path();
      for (int i = 0; i < count; i++) {
        double baseX = r.left + (i * spikeWidth);
        path.moveTo(baseX, r.bottom);
        path.lineTo(baseX + spikeWidth / 2, r.top);
        path.lineTo(baseX + spikeWidth, r.bottom);
      }
      path.close();
      canvas.drawPath(path, spikePaint);
    }

    // 4. Draw Goal (Golden Flag)
    if (goal != null) {
      final Paint polePaint = Paint()..color = Colors.grey;
      canvas.drawRect(Rect.fromLTWH(goal!.left + 2, goal!.top, 4, goal!.height), polePaint);
      
      final Paint flagPaint = Paint()..color = const Color(0xFFF1C40F);
      Path flag = Path();
      flag.moveTo(goal!.left + 6, goal!.top);
      flag.lineTo(goal!.right, goal!.top + 15);
      flag.lineTo(goal!.left + 6, goal!.top + 30);
      flag.close();
      canvas.drawPath(flag, flagPaint);
    }

    // 5. Draw Player (Cute Cube)
    _drawPlayer(canvas);
  }

  void _drawPlayer(Canvas canvas) {
    if (isDead) {
      // Splat effect
      final Paint splatPaint = Paint()..color = Colors.red;
      canvas.drawCircle(playerRect.center, playerRect.width, splatPaint);
      return;
    }

    // Body
    final Paint bodyPaint = Paint()..color = Colors.white;
    // Stretch based on velocity
    double stretchX = 0;
    double stretchY = 0;
    if (playerVel.dy.abs() > 2) {
      stretchY = 4;
      stretchX = -4;
    }
    
    Rect drawRect = playerRect.inflate(stretchX); // simplified squash
    canvas.drawRRect(RRect.fromRectAndRadius(drawRect, const Radius.circular(8)), bodyPaint);

    // Eyes
    final Paint eyeWhite = Paint()..color = Colors.black;
    double eyeOffsetX = playerVel.dx.clamp(-4, 4);
    
    // Left Eye
    canvas.drawOval(Rect.fromLTWH(drawRect.left + 6 + eyeOffsetX, drawRect.top + 8, 8, 10), eyeWhite);
    // Right Eye
    canvas.drawOval(Rect.fromLTWH(drawRect.right - 14 + eyeOffsetX, drawRect.top + 8, 8, 10), eyeWhite);
    
    // Pupils
    final Paint pupil = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(drawRect.left + 10 + eyeOffsetX, drawRect.top + 12), 2, pupil);
    canvas.drawCircle(Offset(drawRect.right - 10 + eyeOffsetX, drawRect.top + 12), 2, pupil);
  }

  @override
  bool shouldRepaint(covariant GameWorldPainter oldDelegate) {
    return true; // Always repaint for 60fps game
  }
}

// ---------------------------------------------------------------------------
// WIDGETS
// ---------------------------------------------------------------------------

class _GlassButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTapDown;
  final VoidCallback? onTapUp;

  const _GlassButton({required this.icon, required this.onTapDown, this.onTapUp});

  @override
  State<_GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<_GlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        widget.onTapDown();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTapUp?.call();
      },
      onTapCancel: () {
        setState(() => _pressed = false);
        widget.onTapUp?.call();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: _pressed ? Colors.white.withOpacity(0.3) : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
          boxShadow: _pressed ? [BoxShadow(color: Colors.white.withOpacity(0.2), blurRadius: 10)] : [],
        ),
        child: Icon(
          widget.icon,
          color: Colors.white,
          size: 40,
        ),
      ),
    );
  }
}
