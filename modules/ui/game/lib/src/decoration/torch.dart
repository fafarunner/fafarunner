import 'package:material_ui/material_ui.dart';

import 'package:bonfire/bonfire.dart';

import '../constants/constants.dart';
import '../util/game_sprite_sheet.dart';

class Torch extends GameDecoration {
  Torch(Vector2 position, {this.empty = false})
    : super.withAnimation(
        animation: GameSpriteSheet.torch(),
        position: position,
        size: Vector2.all(tileSize),
      ) {
    setupLighting(
      LightingConfig(
        radius: width * 2.5,
        blurBorder: width,
        color: Colors.deepOrangeAccent.withValues(alpha: 0.2),
      ),
    );
  }

  bool empty = false;

  @override
  void render(Canvas canvas) {
    if (!empty) {
      super.render(canvas);
    }
  }
}
