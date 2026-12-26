import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class Player extends PositionComponent with HasGameRef {
  Vector2 moveDirection = Vector2.zero();
  double speed = 60; // سرعت نرم‌تر

  Rect? bounds;

  ui.Image? _idleSheet;
  ui.Image? _walkImage;
  ui.Image? _punchImage;
  ui.Image? _kickImage;
  ui.Image? _jumpImage;
  ui.Image? _vipSpinImage;
  ui.Image? _vipSmashImage;

  String _state = 'idle';
  int _row = 0;
  int _frame = 0;
  double _frameTimer = 0;

  double _stateTimer = 0;
  double _jumpHeight = 0;
  double _jumpVelocity = 0;
  bool _isJumping = false;

  static const double _idleFrameTime = 0.50;
  static const double _walkFrameTime = 0.40;
  static const double _punchFrameTime = 0.09;
  static const double _kickFrameTime = 0.10;
  static const double _jumpFrameTime = 0.12;
  static const double _vipSpinFrameTime = 0.07;
  static const double _vipSmashFrameTime = 0.10;

  Player() : super(size: Vector2(80, 100), anchor: Anchor.bottomCenter);

  @override
  Future<void> onLoad() async {
    _idleSheet = await _safeLoad('player_idle_sheet.png');
    _walkImage = await _safeLoad('player_walk_sheet.png');
    _punchImage = await _safeLoad('player_punch_sheet.png');
    _kickImage = await _safeLoad('player_kick_sheet.png');
    _jumpImage = await _safeLoad('player_jump_sheet.png');
    _vipSpinImage = await _safeLoad('player_vip_spin.png');
    _vipSmashImage = await _safeLoad('player_vip_smash.png');
  }

  Future<ui.Image?> _safeLoad(String path) async {
    try {
      return await gameRef.images.load(path);
    } catch (e) {
      debugPrint('LOAD ERROR ($path): $e');
      return null;
    }
  }

  void punch() {
    if (_state == 'punch' ||
        _state == 'kick' ||
        _state == 'vip_spin' ||
        _state == 'vip_smash') return;
    _state = 'punch';
    _frame = 0;
    _frameTimer = 0;
    _stateTimer = 0.35;
    _attack(dmg: 1);
  }

  void kick() {
    if (_state == 'punch' ||
        _state == 'kick' ||
        _state == 'vip_spin' ||
        _state == 'vip_smash') return;
    _state = 'kick';
    _frame = 0;
    _frameTimer = 0;
    _stateTimer = 0.40;
    _attack(dmg: 2);
  }

  void jump() {
    if (_isJumping) return;
    _isJumping = true;
    _jumpVelocity = 300;
    _state = 'jump';
    _frame = 0;
    _frameTimer = 0;
  }

  void vipSpin() {
    if (_state == 'punch' ||
        _state == 'kick' ||
        _state == 'vip_spin' ||
        _state == 'vip_smash') return;
    _state = 'vip_spin';
    _frame = 0;
    _frameTimer = 0;
    _stateTimer = 0.50;
    _attack(dmg: 3);
  }

  void vipSmash() {
    if (_state == 'punch' ||
        _state == 'kick' ||
        _state == 'vip_spin' ||
        _state == 'vip_smash') return;
    _state = 'vip_smash';
    _frame = 0;
    _frameTimer = 0;
    _stateTimer = 0.60;
    _attack(dmg: 5);
  }

  void _attack({required int dmg}) {
    for (final c in gameRef.children) {
      if (c is PositionComponent && c != this) {
        if (c.position.distanceTo(position) < 90) {
          try {
            (c as dynamic).hit(dmg);
          } catch (_) {}
        }
      }
    }
  }

  void takeDamage(int dmg) {
    debugPrint('PLAYER HIT for $dmg');
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (moveDirection != Vector2.zero() &&
        _state != 'punch' &&
        _state != 'kick' &&
        _state != 'vip_spin' &&
        _state != 'vip_smash') {
      position += moveDirection * speed * dt;

      if (moveDirection.y > 0.3) {
        _row = 0;
      } else if (moveDirection.y < -0.3) {
        _row = 1;
      } else if (moveDirection.x < 0) {
        _row = 2;
      } else if (moveDirection.x > 0) {
        _row = 3;
      }

      if (_state != 'jump') {
        if (_state != 'walk') {
          _frame = 0;
          _frameTimer = 0;
        }
        _state = 'walk';
      }
    } else if (_state == 'walk') {
      _state = 'idle';
      _frame = 0;
      _frameTimer = 0;
    }

    if (bounds != null) {
      position.x = position.x.clamp(bounds!.left, bounds!.right);
      position.y = position.y.clamp(bounds!.top, bounds!.bottom);
    }

    if (_isJumping) {
      _jumpHeight += _jumpVelocity * dt;
      _jumpVelocity -= 600 * dt;
      if (_jumpHeight <= 0) {
        _jumpHeight = 0;
        _isJumping = false;
        _state = 'idle';
        _frame = 0;
        _frameTimer = 0;
      }
    }

    if (_stateTimer > 0) {
      _stateTimer -= dt;
      if (_stateTimer <= 0 &&
          (_state == 'punch' ||
              _state == 'kick' ||
              _state == 'vip_spin' ||
              _state == 'vip_smash')) {
        _state = 'idle';
        _frame = 0;
        _frameTimer = 0;
      }
    }

    _frameTimer += dt;
    final frameTime = _frameTimeForState();
    if (_frameTimer >= frameTime) {
      _frameTimer = 0;
      final total = _totalFramesForState();
      _frame = (_frame + 1) % total;
    }
  }

  double _frameTimeForState() {
    switch (_state) {
      case 'idle':
        return _idleFrameTime;
      case 'walk':
        return _walkFrameTime;
      case 'punch':
        return _punchFrameTime;
      case 'kick':
        return _kickFrameTime;
      case 'jump':
        return _jumpFrameTime;
      case 'vip_spin':
        return _vipSpinFrameTime;
      case 'vip_smash':
        return _vipSmashFrameTime;
      default:
        return 1.0;
    }
  }

  int _totalFramesForState() {
    switch (_state) {
      case 'idle':
        return 4;
      case 'walk':
        return 8;
      case 'punch':
        return 8;
      case 'kick':
        return 5;
      case 'jump':
        return 5;
      case 'vip_spin':
      case 'vip_smash':
        return 6;
      default:
        return 1;
    }
  }

  ui.Image? _imageForState() {
    switch (_state) {
      case 'idle':
        return _idleSheet ?? _walkImage;
      case 'walk':
        return _walkImage ?? _idleSheet;
      case 'punch':
        return _punchImage ?? _idleSheet;
      case 'kick':
        return _kickImage ?? _idleSheet;
      case 'jump':
        return _jumpImage ?? _idleSheet;
      case 'vip_spin':
        return _vipSpinImage ?? _idleSheet;
      case 'vip_smash':
        return _vipSmashImage ?? _idleSheet;
      default:
        return _idleSheet;
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    if (_jumpHeight > 0) {
      canvas.translate(0, -_jumpHeight);
    }

    final image = _imageForState();
    if (image == null) {
      canvas.drawRect(size.toRect(), Paint()..color = Colors.green);
    } else {
      final cols = _totalFramesForState();
      _drawFrame(canvas, image, _frame, _row, cols, 4);
    }

    canvas.restore();
  }

  void _drawFrame(
    Canvas canvas,
    ui.Image image,
    int col,
    int row,
    int cols,
    int rows,
  ) {
    final frameW = image.width / cols;
    final frameH = image.height / rows;

    const padding = 0.05;

    final src = Rect.fromLTWH(
      col * frameW + frameW * padding,
      row * frameH + frameH * padding,
      frameW * (1 - 2 * padding),
      frameH * (1 - 2 * padding),
    );

    final dst = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawImageRect(image, src, dst, Paint());
  }
}