# GAME DESIGN DOCUMENT: "TRUST ISSUES"

## 1. GAME IDENTITY

**Title:** TRUST ISSUES  
**Theme:** Dark Humor, Troll Logic, Psychological Platformer  
**Vibe:** Minimalist, chaotic, "fake safety", meme-fueled frustration.  
**Tagline:** "It's not a bug, it's a feature. And it hates you."

### Core Philosophy
The game is a conversation between the developer and the player. The developer is a troll. The game actively tries to deceive the player using their own habits against them (e.g., muscle memory, trust in standard platformer tropes).

**Difficulty Curve:**
*   **Levels 1-5:** "Haha, that's funny." (Introduction to mechanics)
*   **Levels 6-15:** "Okay, stop it." (Complex traps)
*   **Levels 16-24:** "I hate this game." (Precision + Puzzle)
*   **Level 25:** "WHY." (The Boss)

---

## 2. CORE GAME MECHANICS

### Player Controller
*   **Movement:** Tight, responsive acceleration. No slippery physics unless specified by a "Troll Zone".
*   **Jump:** Variable height based on button hold.
*   **"Coyote Time":** Generous (5 frames) to encourage risky jumps, which we will punish later.

### The "Devil Trick" System (Troll Mechanics)
1.  **Fake Platforms:** Look solid, but you fall through.
2.  **Solid Air:** Invisible blocks that block paths or jumps.
3.  **Late Spikes:** Spikes that extend *after* you land near them.
4.  **Moving Goals:** The goal flag runs away or teleports when approached.
5.  **Input Inversion:** Zones where Left is Right, Jump is Duck.
6.  **"Helpful" Arrows:** Signs that point to death.
7.  **Button Baits:** Switches that destroy the floor instead of opening doors.

---

## 3. TILE & OBJECT TYPES

| Object Name | Visual Style | Behavior | Troll Variant |
| :--- | :--- | :--- | :--- |
| **Solid Block** | Dark Grey Square | Standard ground. | **Fake Block:** Collapses on touch. |
| **Spike** | Red Triangle | Kills on touch. | **Seeker Spike:** Slides towards player when close. |
| **Goal Flag** | Yellow/Checkered | End level. | **Mimic Flag:** Eats player. Real one spawns elsewhere. |
| **Coin/Key** | Gold Circle | Collectible. | **Heavy Key:** Makes player move 50% slower. |
| **Spring** | Green Pad | Bounces player up. | **Rocket Spring:** Launches player into ceiling spikes. |
| **Door** | Wooden/Metal | Blocks path. | **Fake Door:** Painted on the wall. |
| **Checkpoint** | Blue Flag | Save spot. | **Taxing Checkpoint:** Takes away a life/coin to activate. |
| **Text Hint** | White Text | "Jump here!" | Lying Text. Always lies. |

---

## 4. VISUAL & AUDIO STYLE

### Visuals
*   **Style:** Minimalist Vector Art / Flat Design.
*   **Palette:**
    *   Background: Muted Beige (#F5F5DC) or Dark Blue (#1A1A2E).
    *   Hazards: Bright Red (#FF4136).
    *   Player: Stark White or Black cube with expressive eyes.
    *   Safe: Muted Green (#2ECC40).
*   **Animation:** Snappy, squash-and-stretch. The player character should look "nervous".

### Audio
*   **Music:** Jaunty, 8-bit ragtime that gets distorted or slows down when the player dies repeatedly.
*   **SFX:**
    *   Jump: "Boop"
    *   Death: Comical "Splat", "Crunch", or a sad trombone.
    *   Trap Trigger: A "Click" followed by a manic laugh.
    *   Winning: Over-the-top fanfare that gets cut off abruptly.

---

## 5. LEVEL OVERVIEW (25 LEVELS)

*See `assets/levels.json` for exact data definitions.*

1.  **"Welcome"**: Simple jump. The floor right before the goal falls.
2.  **"Mind the Gap"**: A pit you can jump over. Invisible ceiling blocks the jump.
3.  **"Trust Fall"**: A long drop. Spikes at bottom. Must steer mid-air to a safe invisible ledge.
4.  **"Speed Run"**: Timer ticking down. It's fake. Taking your time is safe; rushing kills you.
5.  **"Double Trouble"**: Two paths. Both look trapped. The "spikes" on the left are holograms.
6.  **"Heavy Rain"**: Spikes fall from the sky, but only when you jump.
7.  **"The Button"**: A button opens the door. It also releases a homing missile.
8.  **"Fragile"**: The entire level is made of crumbling blocks. Keep moving.
9.  **"Mirror Match"**: An evil twin mimics your moves on the ceiling (gravity flipped). Don't let him touch spikes.
10. **"Lag"**: Inputs are delayed by 0.5 seconds.
11. **"Safety First"**: Covered in checkpoints. Most are mines.
12. **"Don't Move"**: An eye watches. Move while it's open -> Death. (Squid Game style).
13. **"Math Class"**: Numbered platforms. Must jump in order 1-2-3. 4 explodes.
14. **"Upside Down"**: Gravity flips every 3 seconds.
15. **"Darkness"**: Lights out. Only eyes and spikes glow.
16. **"The Chase"**: A wall of spikes moves right. The obstacles require patience, but you have no time.
17. **"Ping Pong"**: You are the ball. Paddles bounce you around. Avoid the "out of bounds".
18. **"Glitch"**: The level graphics "glitch" out, hiding traps.
19. **"Instructions"**: Big text says "DONT JUMP". You must walk off the edge to land on a hidden platform.
20. **"The Box"**: A single room. You must find the invisible exit by bumping into walls.
21. **"Kaizo"**: Precision jumping between 1-tile blocks with spikes everywhere.
22. **"Rewind"**: When you die, you don't reset, you rewind. You must use your past dead body as a platform.
23. **"RNG?"**: Three doors. The correct one changes every attempt. (Actually, there's a subtle visual cue).
24. **"Credits"**: Fake credit roll. The text crushes you. Climb the credits to win.
25. **"BOSS: THE DEVELOPER"**
    *   **Phase 1:** Giant hand cursor tries to click/drag you into trash.
    *   **Phase 2:** The UI attacks (Health bar falls on you).
    *   **Phase 3:** "Blue Screen of Death" - platforming on error messages.
    *   **Final Twist:** The goal flag breaks. You must jump into the "Recycle Bin" to escape.

---

## 8. ASSET LIST & REQUIREMENTS

### Sprites (2D Vector/Pixel Art)
1.  **Player:** Idle, Run, Jump, Fall, Splat, Panic (eyes wide).
2.  **Tiles:** Ground, Wall, Ceiling, Corner.
3.  **Hazards:** Spike, Sawblade, Falling Block, Laser Beam.
4.  **Interactive:** Button (Up/Down), Door (Open/Closed), Spring (Up/Compressed), Key.
5.  **UI:** Heart, Coin, Pause Menu, "Troll Face" icon, Cursor Hand (Boss).

### Audio (SFX)
1.  `sfx_jump.wav`
2.  `sfx_land.wav`
3.  `sfx_die_splat.wav`
4.  `sfx_die_funny.wav` (e.g., "oops")
5.  `sfx_trap_activate.wav` (mechanical latch)
6.  `sfx_win_fake.wav` (fanfare cut short)
7.  `sfx_win_real.wav`
8.  `bgm_level_1.mp3` (Cheery)
9.  `bgm_boss.mp3` (Intense, chaotic)

### Animations
*   **Spike Trap:** Hidden -> Extend (fast) -> Retract (slow).
*   **Fake Block:** Stable -> Shake -> Crumble.
*   **Goal:** Idle waving -> Run away (legs pop out).

---
