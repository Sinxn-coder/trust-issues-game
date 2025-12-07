import 'game_types.dart';

class LevelData {
  final String id;
  final String name;
  final String description;
  final int rows;
  final int cols;
  final Map<String, TimelineData> timelines; // keys: "past", "present", "future"
  final LevelConstraints constraints;

  LevelData({
    required this.id,
    required this.name,
    required this.description,
    required this.rows,
    required this.cols,
    required this.timelines,
    required this.constraints,
  });

  factory LevelData.fromJson(Map<String, dynamic> json) {
    return LevelData(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      rows: json['grid_size']['rows'],
      cols: json['grid_size']['cols'],
      timelines: {
        'past': TimelineData.fromJson(json['timelines']['past']),
        'present': TimelineData.fromJson(json['timelines']['present']),
        'future': TimelineData.fromJson(json['timelines']['future']),
      },
      constraints: LevelConstraints.fromJson(json['constraints']),
    );
  }
}

class TimelineData {
  final Position playerStart;
  final List<TileData> tiles;

  TimelineData({required this.playerStart, required this.tiles});

  factory TimelineData.fromJson(Map<String, dynamic> json) {
    return TimelineData(
      playerStart: Position(json['player_start'][0], json['player_start'][1]),
      tiles: (json['tiles'] as List).map((t) => TileData.fromJson(t)).toList(),
    );
  }
}

class TileData {
  final Position position;
  final String type;
  final Map<String, dynamic>? properties; // e.g., switch target, door id

  TileData({required this.position, required this.type, this.properties});

  factory TileData.fromJson(Map<String, dynamic> json) {
    return TileData(
      position: Position(json['pos'][0], json['pos'][1]),
      type: json['type'],
      properties: json['props'],
    );
  }
}

class LevelConstraints {
  final int maxSteps;
  final List<String> availableCommands;

  LevelConstraints({required this.maxSteps, required this.availableCommands});

  factory LevelConstraints.fromJson(Map<String, dynamic> json) {
    return LevelConstraints(
      maxSteps: json['max_steps'],
      availableCommands: List<String>.from(json['available_commands']),
    );
  }
}
