# Quantum Shift: The Paradox Grid

**Project Status:** Design & Architecture Phase Complete.

This repository contains the full design, data structures, and engine skeleton for "Quantum Shift: The Paradox Grid", an ultra-hard brain puzzle game.

## 📂 Documentation & Assets

*   **[Game Design Document](GAME_DESIGN.md)**: Contains full rules, system logic, tile interactions, paradox definitions, and UI/UX guidelines.
*   **[Level Data (JSON)](assets/levels.json)**: Contains all 25 ultra-hard levels with grid definitions, constraints, and timeline setups.

## 🏗 Project Structure

The codebase is structured to support the 3-timeline simulation engine:

*   `lib/models/`: Data classes for Levels, Tiles, and Game Types.
*   `lib/engine/`: Core logic for the deterministic simulation loop (Past -> Present -> Future).
*   `lib/ui/`: (To be implemented) Visualization of the three timelines.
*   `assets/`: JSON data files.

## 🚀 Getting Started for Developers

1.  Review `GAME_DESIGN.md` to understand the "Ripple Effect" and "Paradox" mechanics.
2.  Check `assets/levels.json` to see how levels are constructed.
3.  The core simulation loop is located in `lib/engine/simulation_engine.dart`.

## 🎮 Game Concept

You control three versions of yourself (Past, Present, Future). You program commands for each timeline. When you hit RUN:
1.  **Past** executes. Changes ripple to Present/Future.
2.  **Present** executes. Changes ripple to Future.
3.  **Future** executes.
4.  If any paradox occurs (e.g., Future needs a block Past destroyed), the timeline collapses.
5.  Success requires all three selves to reach EXITS simultaneously.
