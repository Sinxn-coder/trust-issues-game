import '../models/game_types.dart';
import '../models/level_data.dart';
import 'grid.dart';

enum SimulationStatus {
  success,
  failure,
  paradoxGrandfather,
  paradoxOccupancy,
  running, // For intermediate states if needed
}

class SimulationState {
  final Grid past;
  final Grid present;
  final Grid future;

  SimulationState(this.past, this.present, this.future);
  
  // Create a deep copy for history
  SimulationState clone() {
    return SimulationState(past.clone(), present.clone(), future.clone());
  }
}

class SimulationReport {
  final SimulationStatus status;
  final List<SimulationState> history;

  SimulationReport(this.status, this.history);
}

class SimulationEngine {
  final LevelData level;
  
  SimulationEngine(this.level);

  SimulationReport run(List<Command> movesPast, List<Command> movesPresent, List<Command> movesFuture) {
    // 1. Initialize State
    var currentState = SimulationState(
      Grid.fromTimeline(level.timelines['past']!, level.rows, level.cols),
      Grid.fromTimeline(level.timelines['present']!, level.rows, level.cols),
      Grid.fromTimeline(level.timelines['future']!, level.rows, level.cols),
    );

    List<SimulationState> history = [];
    history.add(currentState.clone());

    int maxSteps = [movesPast.length, movesPresent.length, movesFuture.length].reduce((curr, next) => curr > next ? curr : next);

    for (int tick = 0; tick < maxSteps; tick++) {
      // Execute Past
      if (tick < movesPast.length) {
        if (!_executeStep(currentState.past, movesPast[tick])) return SimulationReport(SimulationStatus.failure, history);
        _propagateRipples(currentState.past, currentState.present, currentState.future);
      }
      
      // Execute Present
      if (tick < movesPresent.length) {
        if (_checkParadox(currentState.past, currentState.present)) return SimulationReport(SimulationStatus.paradoxGrandfather, history);
        
        if (!_executeStep(currentState.present, movesPresent[tick])) return SimulationReport(SimulationStatus.failure, history);
        _propagateRipples(currentState.present, currentState.future, null);
      }

      // Execute Future
      if (tick < movesFuture.length) {
        if (_checkParadox(currentState.present, currentState.future)) return SimulationReport(SimulationStatus.paradoxGrandfather, history);

        if (!_executeStep(currentState.future, movesFuture[tick])) return SimulationReport(SimulationStatus.failure, history);
      }
      
      // Save state
      history.add(currentState.clone());

      if (!currentState.past.isAlive || !currentState.present.isAlive || !currentState.future.isAlive) {
        return SimulationReport(SimulationStatus.failure, history);
      }
    }

    // Check Win Condition
    if (_isWin(currentState)) return SimulationReport(SimulationStatus.success, history);

    return SimulationReport(SimulationStatus.failure, history);
  }

  bool _executeStep(Grid grid, Command cmd) {
    if (cmd == Command.wait) return true;

    int dx = 0;
    int dy = 0;
    switch (cmd) {
      case Command.up: dy = -1; break;
      case Command.down: dy = 1; break;
      case Command.left: dx = -1; break;
      case Command.right: dx = 1; break;
      default: break;
    }

    Position newPos = Position(grid.playerPos.x + dx, grid.playerPos.y + dy);

    // Collision Check
    if (!grid.isWalkable(newPos)) {
      // Handle pushing crate
      TileData? tile = grid.getTileAt(newPos);
      if (tile != null && tile.type == 'CRATE') {
        Position crateDest = Position(newPos.x + dx, newPos.y + dy);
        if (grid.isWalkable(crateDest)) {
          // Move Crate
          grid.removeTileAt(newPos);
          grid.addTile(TileData(position: crateDest, type: 'CRATE'));
          
          // Move Player
          grid.playerPos = newPos;
          return true;
        }
      }
      return false; // Hit wall
    }

    grid.playerPos = newPos;
    
    // Check Hazards
    TileData? tile = grid.getTileAt(newPos);
    if (tile != null) {
      if (tile.type == 'HOLE') {
        grid.isAlive = false;
      } else if (tile.type == 'KEY') {
        grid.removeTileAt(newPos);
        // Note: Key collection logic would need inventory state
      }
    }

    return true;
  }

  void _propagateRipples(Grid source, Grid target1, Grid? target2) {
    // Basic Ripple: Update tiles in future timelines to match past if they haven't been modified locally
    // In this MVP, we will just sync Crate positions if they were pushed.
    // A full implementation requires tracking "modified" flags per tile.
  }

  bool _checkParadox(Grid prevTimeline, Grid currentTimeline) {
    // Basic Paradox Check: Did a wall appear where the player is standing?
    TileData? tile = currentTimeline.getTileAt(currentTimeline.playerPos);
    if (tile != null && (tile.type == 'WALL' || tile.type == 'HOLE')) {
       // If the player is on a tile that is now deadly or blocking due to previous timeline changes
       return true;
    }
    return false; 
  }

  bool _isWin(SimulationState state) {
    return _onExit(state.past) && _onExit(state.present) && _onExit(state.future);
  }

  bool _onExit(Grid grid) {
    TileData? t = grid.getTileAt(grid.playerPos);
    return t != null && t.type == 'EXIT';
  }
}
