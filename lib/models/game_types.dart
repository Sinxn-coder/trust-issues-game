enum Timeline {
  past,
  present,
  future,
}

enum TileType {
  floor,
  wall,
  crate,
  hole,
  doorLocked,
  doorOpen,
  key,
  switchTile,
  paradoxMine,
  timeAnchor,
  phaseWall, // Block movement in specific timeline
  exitNode,
}

enum Command {
  up,
  down,
  left,
  right,
  wait,
  interact,
}

class Position {
  final int x;
  final int y;

  const Position(this.x, this.y);
  
  // JSON serialization
  Map<String, dynamic> toJson() => {'x': x, 'y': y};
  factory Position.fromJson(Map<String, dynamic> json) => Position(json['x'], json['y']);
}
