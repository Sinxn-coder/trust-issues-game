import 'package:flutter/material.dart';
import '../models/level_data.dart';
import '../models/game_types.dart';
import '../engine/simulation_engine.dart';
import '../engine/grid.dart';

class GameScreen extends StatefulWidget {
  final LevelData level;

  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // Commands for each timeline
  List<Command> pastCommands = [];
  List<Command> presentCommands = [];
  List<Command> futureCommands = [];

  // Selected timeline for editing
  Timeline selectedTimeline = Timeline.past;

  // Simulation result
  SimulationReport? report;
  int playbackTick = 0;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
  }

  void _runSimulation() {
    final engine = SimulationEngine(widget.level);
    setState(() {
      report = engine.run(pastCommands, presentCommands, futureCommands);
      playbackTick = 0;
      isPlaying = true;
    });
    _startPlayback();
  }

  void _startPlayback() async {
    if (report == null) return;
    
    // Simple loop to advance ticks
    for (int i = 0; i < report!.history.length; i++) {
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        playbackTick = i;
      });
    }
    setState(() {
      isPlaying = false;
    });
    
    // Show result dialog
    if (mounted) {
      if (report!.status == SimulationStatus.success) {
        _showDialog("SUCCESS", "You have synchronized the timelines!");
      } else if (report!.status == SimulationStatus.paradoxGrandfather) {
        _showDialog("PARADOX DETECTED", "Grandfather Paradox! Causality violation.");
      } else {
        _showDialog("FAILURE", "Mission failed. Resetting simulation.");
      }
    }
  }
  
  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
    );
  }

  void _addCommand(Command cmd) {
    setState(() {
      switch (selectedTimeline) {
        case Timeline.past:
          if (pastCommands.length < widget.level.constraints.maxSteps) pastCommands.add(cmd);
          break;
        case Timeline.present:
          if (presentCommands.length < widget.level.constraints.maxSteps) presentCommands.add(cmd);
          break;
        case Timeline.future:
          if (futureCommands.length < widget.level.constraints.maxSteps) futureCommands.add(cmd);
          break;
      }
    });
  }
  
  void _clearCommands() {
      setState(() {
      switch (selectedTimeline) {
        case Timeline.past: pastCommands.clear(); break;
        case Timeline.present: presentCommands.clear(); break;
        case Timeline.future: futureCommands.clear(); break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get current state to display
    SimulationState displayState;
    if (report != null && report!.history.isNotEmpty) {
      displayState = report!.history[playbackTick < report!.history.length ? playbackTick : report!.history.length - 1];
    } else {
      // Initial state
      displayState = SimulationState(
        Grid.fromTimeline(widget.level.timelines['past']!, widget.level.rows, widget.level.cols),
        Grid.fromTimeline(widget.level.timelines['present']!, widget.level.rows, widget.level.cols),
        Grid.fromTimeline(widget.level.timelines['future']!, widget.level.rows, widget.level.cols),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.level.name)),
      body: Column(
        children: [
          // Timelines View
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Expanded(child: _buildGridView(displayState.past, "PAST", Colors.amber)),
                Expanded(child: _buildGridView(displayState.present, "PRESENT", Colors.cyan)),
                Expanded(child: _buildGridView(displayState.future, "FUTURE", Colors.purpleAccent)),
              ],
            ),
          ),
          
          // Controls
          Expanded(
            flex: 2,
            child: Column(
              children: [
                // Timeline Selector
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTimelineButton(Timeline.past, "PAST", Colors.amber),
                    _buildTimelineButton(Timeline.present, "PRESENT", Colors.cyan),
                    _buildTimelineButton(Timeline.future, "FUTURE", Colors.purpleAccent),
                  ],
                ),
                
                const Divider(),
                
                // Command List Display
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _getCurrentCommands().map((c) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Chip(label: Text(c.name.toUpperCase())),
                    )).toList(),
                  ),
                ),
                
                // Command Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(onPressed: () => _addCommand(Command.left), icon: const Icon(Icons.arrow_back)),
                    IconButton(onPressed: () => _addCommand(Command.up), icon: const Icon(Icons.arrow_upward)),
                    IconButton(onPressed: () => _addCommand(Command.down), icon: const Icon(Icons.arrow_downward)),
                    IconButton(onPressed: () => _addCommand(Command.right), icon: const Icon(Icons.arrow_forward)),
                    IconButton(onPressed: () => _addCommand(Command.wait), icon: const Icon(Icons.timer)),
                    const SizedBox(width: 20),
                    ElevatedButton(onPressed: _clearCommands, child: const Text("CLEAR")),
                    const SizedBox(width: 20),
                    ElevatedButton(
                      onPressed: isPlaying ? null : _runSimulation,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                      child: const Text("RUN SIMULATION"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Command> _getCurrentCommands() {
    switch (selectedTimeline) {
      case Timeline.past: return pastCommands;
      case Timeline.present: return presentCommands;
      case Timeline.future: return futureCommands;
    }
  }

  Widget _buildTimelineButton(Timeline t, String label, Color color) {
    bool isSelected = selectedTimeline == t;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ElevatedButton(
        onPressed: () => setState(() => selectedTimeline = t),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? color : Colors.grey[300],
          foregroundColor: isSelected ? Colors.black : Colors.grey[700],
        ),
        child: Text(label),
      ),
    );
  }

  Widget _buildGridView(Grid grid, String title, Color accentColor) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8.0),
          color: accentColor.withOpacity(0.2),
          width: double.infinity,
          child: Text(title, textAlign: TextAlign.center, style: TextStyle(color: accentColor, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              border: Border.all(color: accentColor),
              color: Colors.black87,
            ),
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                // Determine cell size
                double cellSize = constraints.maxWidth / grid.cols;
                if (cellSize * grid.rows > constraints.maxHeight) {
                  cellSize = constraints.maxHeight / grid.rows;
                }
                
                return Center(
                  child: SizedBox(
                    width: cellSize * grid.cols,
                    height: cellSize * grid.rows,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: grid.rows * grid.cols,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: grid.cols,
                      ),
                      itemBuilder: (context, index) {
                        int r = index ~/ grid.cols;
                        int c = index % grid.cols;
                        return _buildTile(grid, r, c);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTile(Grid grid, int r, int c) {
    TileData? tile = grid.getTileAt(Position(c, r));
    bool isPlayer = grid.playerPos.x == c && grid.playerPos.y == r;
    
    Color color = Colors.transparent;
    Widget? icon;

    if (tile != null) {
      switch (tile.type) {
        case 'WALL': color = Colors.grey; break;
        case 'EXIT': color = Colors.green.withOpacity(0.5); icon = const Icon(Icons.door_back_door, color: Colors.greenAccent, size: 16); break;
        case 'CRATE': color = Colors.brown; icon = const Icon(Icons.check_box_outline_blank, color: Colors.orangeAccent, size: 16); break;
        case 'HOLE': color = Colors.black; break;
        case 'KEY': icon = const Icon(Icons.vpn_key, color: Colors.yellow, size: 16); break;
        case 'DOOR_LOCKED': color = Colors.red.withOpacity(0.5); icon = const Icon(Icons.lock, color: Colors.white, size: 16); break;
        case 'SWITCH': icon = const Icon(Icons.radio_button_checked, color: Colors.purple, size: 16); break;
        case 'PARADOX_MINE': icon = const Icon(Icons.dangerous, color: Colors.red, size: 16); break;
      }
    }

    if (isPlayer) {
      icon = const Icon(Icons.person, color: Colors.white, size: 20);
    }
    
    // Grid lines
    return Container(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.white12, width: 0.5),
      ),
      child: Center(child: icon),
    );
  }
}
