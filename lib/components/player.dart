import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';

enum PlayerState { idle, walk, punch, kick, hurt, dead, jump }

class Player extends SpriteComponent with HasGameRef {
  Vector2 moveDirection = Vector2.zero();
  double speed = 200;

  int maxHealth = 10;
  int health = 10;

  PlayerState state = PlayerState.idle;
  int facingRow = 0; // 0=جلو, 1=عقب, 2=چپ, 3=راست

  // انیمیشن‌ها
  late SpriteAnimation walkAnim;
  late SpriteAnimation punchAnim;
  late SpriteAnimation kickAnim;
  late SpriteAnimation hurtAnim;
  late SpriteAnimation deathAnim;
  late SpriteAnimation jumpAnim;
  late Sprite idleSprite;

  // تایمرها
  double _stateTimer = 0;
  double _damageCooldown = 0;
  double _jumpHeight = 0;
  bool _isJumping = false;
  double _jumpVelocity = 0;

  Player() : super(size: Vector2(120, 150), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    idleSprite = await gameRef.loadSprite('assets/images/player_idle.png');

    walkAnim = await _loadSheet('player_walk_sheet.png', cols: 4);
    punchAnim = await _loadSheet('player_punch_sheet.png', cols: 3);
    kickAnim = await _loadSheet('player_kick_sheet.png', cols: 3);
    hurtAnim = await _loadSheet('player_hurt_sheet.png', cols: 2);
    deathAnim = await _loadSheet('player_death_sheet.png', cols: 3);
    jumpAnim = await _loadSheet('player_jump_sheet.png', cols: 3);

    sprite = idleSprite;
  }

  Future<SpriteAnimation> _loadSheet(String path, {required int cols}) async {
    final image = await gameRef.images.load(path);
    final sheet = SpriteSheet(image: image, srcSize: Vector2(image.width / cols, image.height / 4));
    final frames = <SpriteAnimationFrame>[];
    for (int col = 0; col < cols; col++) {
      frames.add(SpriteAnimationFrame(sheet.getSprite(col, facingRow), 0.12));
    }
    return SpriteAnimation(frames, loop: true);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (state == PlayerState.dead) return;

    if (_damageCooldown > 0) _damageCooldown -= dt;
    if (_stateTimer > 0) _stateTimer -= dt;

    // حرکت
    if (moveDirection != Vector2.zero() && state != PlayerState.punch && state != PlayerState.kick && state != PlayerState.hurt) {
      position += moveDirection * speed * dt;
      facingRow = _rowFromDirection(moveDirection);
      if (state != PlayerState.jump) {
        state = PlayerState.walk;
      }
    } else if (state == PlayerState.walk) {
      state = PlayerState.idle;
    }

    // پرش
    if (_isJumping) {
      _jumpHeight += _jumpVelocity * dt;
      _jumpVelocity -= 600 * dt; // جاذبه
      if (_jumpHeight <= 0) {
        _jumpHeight = 0;
        _isJumping = false;
        state = PlayerState.idle;
      }
    }

    // برگشت به حالت عادی بعد از ضربه/آسیب
    if (_stateTimer <= 0) {
      if (state == PlayerState.punch ||
          state == PlayerState.kick ||
          state == PlayerState.hurt ||
          state == PlayerState.jump) {
        state = PlayerState.idle;
      }
    }

    _updateAnimation();
  }

  void _updateAnimation() {
    // افست عمودی پرش
    final baseY = position.y;
    position.y = baseY - _jumpHeight;

    switch (state) {
      case PlayerState.idle:
        sprite = idleSprite;
        break;
      case PlayerState.walk:
        animation = _rebuildAnim(walkAnim, 0.12);
        break;
      case PlayerState.punch:
        animation = _rebuildAnim(punchAnim, 0.08, loop: false);
        break;
      case PlayerState.kick:
        animation = _rebuildAnim(kickAnim, 0.08, loop: false);
        break;
      case PlayerState.hurt:
        animation = _rebuildAnim(hurtAnim, 0.15, loop: false);
        break;
      case PlayerState.death:
        animation = _rebuildAnim(deathAnim, 0.2, loop: false);
        break;
      case PlayerState.jump:
        animation = _rebuildAnim(jumpAnim, 0.15, loop: true);
        break;
    }
  }

  SpriteAnimation _rebuildAnim(SpriteAnimation anim, double stepTime, {bool loop = true}) {
    final frames = <SpriteAnimationFrame>[];
    for (final f in anim.frames) {
      frames.add(SpriteAnimationFrame(f.sprite, stepTime));
    }
    return SpriteAnimation(frames, loop: loop);
  }

  int _rowFromDirection(Vector2 dir) {
    if (dir.y < -0.3) return 1; // بالا (عقب)
    if (dir.y > 0.3) return 0;  // پایین (جلو)
    if (dir.x < 0) return 2;    // چپ
    if (dir.x > 0) return 3;    // راست
    return facingRow;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // نوار جان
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
  }

  void punch() {
    if (state == PlayerState.punch || state == PlayerState.kick || state == PlayerState.dead) return;
    state = PlayerState.punch;
    _stateTimer = 0.3;
    _attack(dmg: 1);
  }

  void kick() {
    if (state == PlayerState.punch || state == PlayerState.kick || state == PlayerState.dead) return;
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
      return;
    }

    state = PlayerState.hurt;
    _stateTimer = 0.3;
  }
}