import '../models/game_types.dart';
import '../models/level_data.dart';

class Grid {
  final int rows;
  final int cols;
  List<TileData> tiles;
  Position playerPos;
  bool isAlive = true;

  Grid({
    required this.rows,
    required this.cols,
    required this.tiles,
    required this.playerPos,
  });

  Grid.fromTimeline(TimelineData data, int r, int c)
      : rows = r,
        cols = c,
        tiles = List.from(data.tiles.map((t) => TileData(
              position: t.position,
              type: t.type,
              properties: t.properties == null ? null : Map.from(t.properties!),
            ))),
        playerPos = data.playerStart;

  Grid clone() {
    return Grid(
      rows: rows,
      cols: cols,
      tiles: tiles.map((t) => TileData(
        position: t.position,
        type: t.type,
        properties: t.properties == null ? null : Map.from(t.properties!),
      )).toList(),
      playerPos: playerPos,
    )..isAlive = isAlive;
  }

  TileData? getTileAt(Position pos) {
    try {
      return tiles.firstWhere((t) => t.position.x == pos.x && t.position.y == pos.y);
    } catch (e) {
      return null;
    }
  }

  bool isWalkable(Position pos) {
    if (pos.x < 0 || pos.x >= cols || pos.y < 0 || pos.y >= rows) return false;
    final tile = getTileAt(pos);
    if (tile == null) return true; // Floor
    
    switch (tile.type) {
      case 'WALL':
      case 'CRATE': // Cannot walk into crate, must push
      case 'DOOR_LOCKED':
      case 'PHASE_WALL':
        return false;
      default:
        return true;
    }
  }

  void removeTileAt(Position pos) {
    tiles.removeWhere((t) => t.position.x == pos.x && t.position.y == pos.y);
  }

  void addTile(TileData tile) {
    // Remove existing if any
    removeTileAt(tile.position);
    tiles.add(tile);
  }
}
