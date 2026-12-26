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
      _state = 'walk';
      _frame = 0;
      _frameTimer = 0;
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