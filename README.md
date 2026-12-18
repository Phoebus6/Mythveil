# Mythveil

A modular 2D roguelike action game prototype built with **Godot Engine** and **GDScript**, centered on an event-driven architecture, decoupled system managers, and data-driven progression.

---

## Key Features & Architecture

- **Event-Driven Communication (`game_events.gd`):** Decouples gameplay systems (combat, UI, progression, shrines) via a centralized signal/event bus alongside shared enums (`game_enums.gd`) and global state (`global.gd`).
- **Modular Progression & Managers:**
  - `experience_manager.gd` & `upgrade_manager.gd` for XP tracking and dynamic upgrade selection.
  - `structure_ui_manager.gd`, `shrine_base.gd`, and `shrine_of_blood.gd` for interactive world structures.
- **Data-Driven Content (`Gods/`):** Modular deity/blessing definitions (`zeus_data.gd`, `ares_data.gd`, `hera_data.gd`) separated from core gameplay logic.
- **Combat & Weapon Modules:** Independent weapon and passive item scripts (`aegis.gd`, `thunderbolt_weapon.gd`, `ice_spear.gd`, `silver_bow_weapon.gd`, `bident_weapon.gd`, `tornado_weapon.gd`, `passive_items.gd`, etc.).
- **Menu & Flow:** `main_menu.gd`, `character_select.gd`, player/enemy scenes, and world management under `Player/`, `Enemy/`, and `World/`.

---

## Project Structure

```text
Mythveil/
├── Gods/            # Data-driven god/blessing definitions
├── Player/          # Player controller & stats
├── Enemy/           # Enemy entities & behavior
├── Structures/      # Shrines and structure UI manager
├── World/           # Arena/world setup
├── game_events.gd   # Central event bus
├── upgrade_manager.gd
├── experience_manager.gd
└── project.godot
