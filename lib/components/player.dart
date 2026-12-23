import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

enum PlayerState { idle, walk, punch, kick, hurt, dead, jump }

class Player extends SpriteAnimationComponent with HasGameRef {
  Vector2 moveDirection = Vector2.zero();
  double speed = 200;

  int maxHealth = 10;
  int health = 10;

  PlayerState state = PlayerState.idle;
  int facingRow = 0;

  SpriteAnimation? idleAnim;
  SpriteSheet? walkSheet;
  SpriteSheet? punchSheet;
  SpriteSheet? kickSheet;
  SpriteSheet? hurtSheet;
  SpriteSheet? deathSheet;
  SpriteSheet? jumpSheet;

  final List<String> _errors = [];

  double _stateTimer = 0;
  double _damageCooldown = 0;
  double _jumpHeight = 0;
  bool _isJumping = false;
  double _jumpVelocity = 0;

  Player() : super(size: Vector2(120, 150), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    idleAnim = await _tryLoadIdle();
    walkSheet = await _tryLoadSheet('player_walk_sheet.png', cols: 4);
    punchSheet = await _tryLoadSheet('player_punch_sheet.png', cols: 3);
    kickSheet = await _tryLoadSheet('player_kick_sheet.png', cols: 3);
    hurtSheet = await _tryLoadSheet('player_hurt_sheet.png', cols: 2);
    deathSheet = await _tryLoadSheet('player_death_sheet.png', cols: 3);
    jumpSheet = await _tryLoadSheet('player_jump_sheet.png', cols: 3);

    if (idleAnim != null) {
      animation = idleAnim;
    } else if (walkSheet != null) {
      animation = _animFromSheet(walkSheet!, 0, 1.0);
    }
  }

  Future<SpriteAnimation?> _tryLoadIdle() async {
    const path = 'assets/images/player_idle.png';
    try {
      final image = await gameRef.images.load(path);
      final sprite = Sprite(image);
      return SpriteAnimation.spriteList([sprite], stepTime: 1.0);
    } catch (e) {
      _errors.add('IDLE [$path]: $e');
      return null;
    }
  }

  Future<SpriteSheet?> _tryLoadSheet(String path, {required int cols}) async {
    final fullPath = 'assets/images/$path';
    try {
      final image = await gameRef.images.load(fullPath);
      return SpriteSheet(
        image: image,
        srcSize: Vector2(image.width / cols, image.height / 4),
      );
    } catch (e) {
      _errors.add('$path: $e');
      return null;
    }
  }

  SpriteAnimation _animFromSheet(
    SpriteSheet sheet,
    int row,
    double step, {
    bool loop = true,
  }) {
    final frames = <SpriteAnimationFrame>[];
    for (int col = 0; col < sheet.columns; col++) {
      frames.add(SpriteAnimationFrame(sheet.getSprite(col, row), step));
    }
    return SpriteAnimation(frames, loop: loop);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (state == PlayerState.dead) return;

    if (_damageCooldown > 0) _damageCooldown -= dt;
    if (_stateTimer > 0) _stateTimer -= dt;

    if (moveDirection != Vector2.zero() &&
        state != PlayerState.punch &&
        state != PlayerState.kick &&
        state != PlayerState.hurt) {
      position += moveDirection * speed * dt;
      facingRow = _rowFromDirection(moveDirection);
      if (state != PlayerState.jump) {
        state = PlayerState.walk;
      }
    } else if (state == PlayerState.walk) {
      state = PlayerState.idle;
    }

    if (_isJumping) {
      _jumpHeight += _jumpVelocity * dt;
      _jumpVelocity -= 600 * dt;
      if (_jumpHeight <= 0) {
        _jumpHeight = 0;
        _isJumping = false;
        state = PlayerState.idle;
      }
    }

    if (_stateTimer <= 0) {
      if (state == PlayerState.punch ||
          state == PlayerState.kick ||
          state == PlayerState.hurt ||
          state == PlayerState.jump) {
        state = PlayerState.idle;
      }
    }

    _applyState();
  }

  void _applyState() {
    switch (state) {
      case PlayerState.idle:
        if (idleAnim != null) {
          animation = idleAnim;
        } else if (walkSheet != null) {
          animation = _animFromSheet(walkSheet!, facingRow, 1.0);
        }
        break;
      case PlayerState.walk:
        if (walkSheet != null) {
          animation = _animFromSheet(walkSheet!, facingRow, 0.12);
        }
        break;
      case PlayerState.punch:
        if (punchSheet != null) {
          animation = _animFromSheet(punchSheet!, facingRow, 0.08, loop: false);
        }
        break;
      case PlayerState.kick:
        if (kickSheet != null) {
          animation = _animFromSheet(kickSheet!, facingRow, 0.08, loop: false);
        }
        break;
      case PlayerState.hurt:
        if (hurtSheet != null) {
          animation = _animFromSheet(hurtSheet!, facingRow, 0.15, loop: false);
        }
        break;
      case PlayerState.dead:
        if (deathSheet != null) {
          animation = _animFromSheet(deathSheet!, facingRow, 0.2, loop: false);
        }
        break;
      case PlayerState.jump:
        if (jumpSheet != null) {
          animation = _animFromSheet(jumpSheet!, facingRow, 0.15, loop: true);
        }
        break;
    }
  }

  int _rowFromDirection(Vector2 dir) {
    if (dir.y < -0.3) return 1;
    if (dir.y > 0.3) return 0;
    if (dir.x < 0) return 2;
    if (dir.x > 0) return 3;
    return facingRow;
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    if (_jumpHeight > 0) {
      canvas.translate(0, -_jumpHeight);
    }
    super.render(canvas);
    canvas.restore();

    if (animation == null) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..color = Colors.green,
      );
    }

    final w = size.x;
    const barHeight = 6.0;
    const barTop = -20.0;

    canvas.drawRect(
      Rect.fromLTWH(0, barTop, w, barHeight),
      Paint()..color = Colors.black54,
    );

    final ratio = (health / maxHealth).clamp(0.0, 1.0);
    final hpPaint = Paint()
      ..color = ratio > 0.5
          ? Colors.green
          : (ratio > 0.25 ? Colors.orange : Colors.red);
    canvas.drawRect(Rect.fromLTWH(0, barTop, w * ratio, barHeight), hpPaint);

    if (_errors.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(
          text: _errors.join('\n'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            backgroundColor: Colors.black,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 600);
      tp.paint(canvas, const Offset(0, -60));
    }
  }

  void punch() {
    if (state == PlayerState.punch ||
        state == PlayerState.kick ||
        state == PlayerState.dead) return;
    state = PlayerState.punch;
    _stateTimer = 0.3;
    _attack(dmg: 1);
  }

  void kick() {
    if (state == PlayerState.punch ||
        state == PlayerState.kick ||
        state == PlayerState.dead) return;
    state = PlayerState.kick;
    _stateTimer = 0.35;
    _attack(dmg: 2);
  }

  void jump() {
    if (_isJumping || state == PlayerState.dead) return;
    _isJumping = true;
    _jumpVelocity = 300;
    state = PlayerState.jump;
  }

  void _attack({required int dmg}) {
    for (final c in gameRef.children) {
      if (c is PositionComponent && c != this) {
        if (c.position.distanceTo(position) < 100) {
          try {
            (c as dynamic).hit(dmg);
          } catch (_) {}
        }
      }
    }
  }

  void takeDamage(int dmg) {
    if (_damageCooldown > 0 || state == PlayerState.dead) return;

    health -= dmg;
    if (health < 0) health = 0;
    _damageCooldown = 1.0;

    if (health <= 0) {
      state = PlayerState.dead;
      _applyState();
      return;
    }

    state = PlayerState.hurt;
    _stateTimer = 0.3;
    _applyState();
  }
}