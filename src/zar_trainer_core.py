"""Core hot-reload engine, profile/save tools, and isolated backup manager for Zombies Aren't Real Mod-Menu v2.0."""

from __future__ import annotations

import argparse
from dataclasses import asdict, dataclass, replace
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import shutil
import sys
from typing import Any

TARGET_APP_ID = 5185890
MOD_VERSION = "2.0"
GAME_VERSION = "0.45.1 (Build 26920962)"
TIER_MODE = "free_full"
BACKUP_DIR_NAME = "trainer_backup_orig"
MANIFEST_NAME = "backup_manifest.json"
SETTINGS_FILE_NAME = "neotrainer_settings.json"
SNAPSHOTS_DIR_NAME = "save_snapshots"
SNAPSHOT_MANIFEST_NAME = "snapshot_manifest.json"
CLOUD_DIR_NAME = "steam_cloud"
CLOUD_UNLOCKS_REL = "steam_cloud/unlocks.ini"
CLOUD_UNLOCKS_BAK_FILE = "steam_cloud_unlocks.ini"
TRACKED_FILES = ("balance.ini", "unlocks.ini")
MODDED_HEADER_PREFIX = "# [NEOTRAINER_MODDED_FILE "
MODDED_HEADER = f"{MODDED_HEADER_PREFIX}v{MOD_VERSION}]"

ARSENAL_POWER_MODES = ("x1", "x2", "x5", "x10")
ARSENAL_RANGE_MODES = ("x1", "x1.5", "x2", "max")
MONEY_MODES = ("x1", "x2", "x5", "plus_50k")
SP_MODES = ("x1", "x2", "x5", "plus_50")
HORDE_SIZE_MODES = ("25", "50", "100", "200")

MENU_HOTKEYS = ("F1", "F2", "Insert", "Home")
UI_SCALES = (85, 100, 120)

COMBAT_BOOL_FEATURES = (
    "invulnerable_walls",
    "infinite_ammo",
    "fast_abilities",
    "weak_horde",
    "slow_horde",
    "free_defense",
)

BOOL_FEATURES = COMBAT_BOOL_FEATURES + (
    "mega_superweapons",
    "super_medic_buildings",
    "no_friendly_fire",
    "instant_bridges",
    "no_mutations",
    "fast_evac",
    "edge_spawns_safe",
    "easy_badges",
    "unlock_all_arsenal",
)

MODE_DEFAULTS: dict[str, str] = {
    "arsenal_power_mode": "x1",
    "arsenal_range_mode": "x1",
    "money_mode": "x1",
    "sp_mode": "x1",
    "horde_size_mode": "100",
}

PRESETS = ("comfort", "godmode", "sandbox", "vanilla")

PROFILE_PERK_LINES = (
    "unlock = perk Extra_Zones",
    "unlock = perk Quick_Deploy",
    "unlock = perk Weak_Bridges",
    "unlock = perk Hot_Fire",
    "unlock = perk Fall_Gas",
    "unlock = perk Blast_Gas",
    "unlock = perk Officer_Blast",
    "unlock = perk Flammable_Gas",
)

SAVE_SNAPSHOT_DIRS = ("plans", "progress")
SAVE_SNAPSHOT_FILES = ("unlocks.ini", "settings.ini")

AMMO_SECTIONS = (
    "garrison",
    "sniper",
    "mortar",
    "howitzer",
    "mlrs",
    "turret",
    "railgun",
    "battleship",
    "helicopter",
    "apc",
    "tank",
)

TIMED_ABILITY_SECTIONS = (
    "paratroopers",
    "airstrike",
    "fire_bomb",
    "cluster_bomb",
    "ac130",
    "gas_bomb",
    "helicopter",
    "apc",
    "bus",
    "medevac",
    "bulldozer",
    "tank",
    "cure",
)

INSTANT_ABILITY_SECTIONS = (
    "call_to_arms",
    "rally",
    "demolition",
    "seek_destroy",
)

COST_WITH_INCREASE_SECTIONS = (
    "sniper",
    "mortar",
    "gas_mortar",
    "fire_mortar",
    "howitzer",
    "mlrs",
    "turret",
    "railgun",
    "mine",
    "c4",
    "chemical_mine",
    "napalm_drum",
    "battleship",
)

PAINT_COST_SECTIONS = ("spike_strip", "oil_slick")

ARSENAL_POWER_MULTS: dict[str, float] = {"x2": 2.0, "x5": 5.0, "x10": 10.0}
ARSENAL_RANGE_MULTS: dict[str, float] = {"x1.5": 1.5, "x2": 2.0, "max": 4.0}

# Exact base values verified against scout_26920962/config.ini:
# section: (base_damage, rate_key, base_rate, cooldown_floor)
ARSENAL_POWER_BASE: dict[str, tuple[float, str, float, float]] = {
    "garrison": (5.0, "fire_cooldown", 0.05, 0.008),
    "sniper": (80.0, "fire_cooldown", 0.40, 0.0),
    "mortar": (10.0, "fire_cooldown", 12.0, 0.0),
    "howitzer": (50.0, "fire_cooldown", 15.0, 0.0),
    "mlrs": (10.0, "fire_cooldown", 0.25, 0.0),
    "turret": (4.0, "fire_cooldown", 0.01, 0.007),
    "railgun": (10.0, "fire_cooldown", 1.0, 0.0),
    "battleship": (10.0, "fire_cooldown", 0.5, 0.0),
    "tank": (60.0, "fire_cooldown", 2.0, 0.0),
    "helicopter": (10.0, "fire_rate", 50.0, 0.0),
    "apc": (10.0, "fire_cooldown", 0.15, 0.0),
}

ARSENAL_RANGE_BASE: dict[str, tuple[tuple[str, float], ...]] = {
    "garrison": (("range_base", 30.0), ("range_per_meter", 2.625), ("range_max", 262.5)),
    "sniper": (("range", 400.0),),
    "mortar": (("range", 600.0),),
    "howitzer": (("range", 6500.0),),
    "mlrs": (("range", 900.0),),
    "turret": (("range", 75.0),),
    "railgun": (("range", 420.0),),
    "battleship": (("range", 1400.0),),
    "tank": (("range", 220.0), ("seek_radius", 400.0)),
    "helicopter": (("leash_radius", 560.0),),
    "apc": (("range", 160.0), ("seek_radius", 400.0)),
}

MONEY_OVERRIDES: dict[str, dict[str, str]] = {
    "x2": {"money_base": "2000.0", "money_grant_max": "12000.0"},
    "x5": {"money_base": "5000.0", "money_grant_max": "30000.0"},
    "plus_50k": {"money_base": "50000.0", "money_grant_max": "50000.0"},
}

SP_OVERRIDES: dict[str, dict[str, str]] = {
    "x2": {"base": "2", "bonus_percent": "100.0"},
    "x5": {"base": "5", "bonus_percent": "400.0"},
    "plus_50": {"base": "50", "bonus_percent": "400.0"},
}

HORDE_SIZE_OVERRIDES: dict[str, dict[str, str]] = {
    "25": {
        "zombies_per_spawn": "50",
        "zombies_per_spawn_per_level": "10",
        "edge_spawn_zombies": "65",
    },
    "50": {
        "zombies_per_spawn": "100",
        "zombies_per_spawn_per_level": "20",
        "edge_spawn_zombies": "125",
    },
    "200": {
        "zombies_per_spawn": "400",
        "zombies_per_spawn_per_level": "80",
        "edge_spawn_zombies": "500",
    },
}

PRESET_SPECS: dict[str, dict[str, Any]] = {
    "comfort": {
        "invulnerable_walls": True,
        "infinite_ammo": True,
        "fast_abilities": True,
        "free_defense": True,
        "arsenal_power_mode": "x2",
        "arsenal_range_mode": "x1.5",
        "no_friendly_fire": True,
        "money_mode": "x5",
        "sp_mode": "x5",
        "fast_evac": True,
        "easy_badges": True,
        "unlock_all_arsenal": True,
    },
    "godmode": {
        "invulnerable_walls": True,
        "infinite_ammo": True,
        "fast_abilities": True,
        "weak_horde": True,
        "slow_horde": True,
        "free_defense": True,
        "arsenal_power_mode": "x10",
        "arsenal_range_mode": "max",
        "mega_superweapons": True,
        "super_medic_buildings": True,
        "no_friendly_fire": True,
        "instant_bridges": True,
        "money_mode": "plus_50k",
        "sp_mode": "plus_50",
        "horde_size_mode": "50",
        "no_mutations": True,
        "fast_evac": True,
        "edge_spawns_safe": True,
        "easy_badges": True,
        "unlock_all_arsenal": True,
    },
    "sandbox": {
        "infinite_ammo": True,
        "free_defense": True,
        "arsenal_power_mode": "x5",
        "arsenal_range_mode": "x2",
        "mega_superweapons": True,
        "super_medic_buildings": True,
        "no_friendly_fire": True,
        "money_mode": "plus_50k",
        "sp_mode": "plus_50",
        "unlock_all_arsenal": True,
    },
    "vanilla": {},
}

_FIELD_CHOICES: tuple[tuple[str, tuple[Any, ...]], ...] = (
    ("arsenal_power_mode", ARSENAL_POWER_MODES),
    ("arsenal_range_mode", ARSENAL_RANGE_MODES),
    ("money_mode", MONEY_MODES),
    ("sp_mode", SP_MODES),
    ("horde_size_mode", HORDE_SIZE_MODES),
    ("menu_hotkey", MENU_HOTKEYS),
    ("ui_scale", UI_SCALES),
)


def _expand_sections(sections: tuple[str, ...], kv: dict[str, str]) -> dict[str, dict[str, str]]:
    return {sec: dict(kv) for sec in sections}


def _build_feature_table() -> dict[str, list[dict[str, dict[str, str]]]]:
    return {
        "invulnerable_walls": [
            {
                "walls": {
                    "decay_per_zombie_second": "0.0",
                    "pressure_per_zombie_second": "0.0",
                    "passive_decay": "0.0",
                    "hp": "999999.0",
                    "build_seconds": "0.0",
                    "max_standalone_length": "0.0",
                },
                "explosive_zombie": {"wall_damage_percent": "0.0"},
            }
        ],
        "infinite_ammo": [
            _expand_sections(AMMO_SECTIONS, {"max_reloads": "-1", "reload_seconds": "0.05"})
        ],
        "fast_abilities": [
            {"aircraft": {"flyin_seconds": "0.5"}},
            _expand_sections(
                TIMED_ABILITY_SECTIONS,
                {"cooldown_seconds": "3", "unlock_seconds": "0.0", "arrival_seconds": "0.5"},
            ),
            _expand_sections(
                INSTANT_ABILITY_SECTIONS,
                {"cooldown_seconds": "3", "unlock_seconds": "0.0", "arrival_seconds": "0.0"},
            ),
            {
                "cruise_missile": {
                    "cooldown_seconds": "3",
                    "unlock_seconds": "0.0",
                    "flight_seconds": "0.5",
                },
                "nuke": {
                    "cooldown_seconds": "3",
                    "unlock_seconds": "0.0",
                    "delay_seconds": "1.0",
                },
            },
        ],
        "weak_horde": [
            {
                "zombie": {
                    "hp": "0.1",
                    "hp_growth_per_minute": "0.0",
                    "hp_max": "0.1",
                    "mutated_hp_multiplier": "1.0",
                },
                "shielded_zombie": {"shield": "0.0"},
                "giant_zombie": {"hp_multiplier": "1.0"},
            }
        ],
        "slow_horde": [
            {
                "zombie": {"speed": "7.8", "speed_jitter": "3.6"},
                "swimmer_zombie": {"water_slow": "0.7"},
            }
        ],
        "free_defense": [
            {
                "safe_zone": {
                    "start_fee": "0.0",
                    "land_cost": "0.0",
                    "free_zones": "99",
                    "max_land_percent": "100.0",
                    "max_land_percent_large": "100.0",
                },
                "walls": {
                    "cost": "0.0",
                    "start_fee": "0.0",
                    "upgrade_cost_multiplier": "0.0",
                },
                "gate": {"cost": "0.0"},
                "evac": {
                    "corridor_start_fee": "0.0",
                    "corridor_area_cost": "0.0",
                    "hold_cost": "0.0",
                },
                "garrison": {
                    "cost_base": "0.0",
                    "cost_per_meter": "0.0",
                    "cost_max": "0.0",
                    "cost_increase": "0",
                    "level_price_percent": "0",
                },
            },
            _expand_sections(COST_WITH_INCREASE_SECTIONS, {"cost": "0.0", "cost_increase": "0"}),
            _expand_sections(PAINT_COST_SECTIONS, {"cost": "0.0"}),
        ],
        "mega_superweapons": [
            {
                "nuke": {
                    "delay_seconds": "1.0",
                    "radius": "2970.0",
                    "damage": "80000.0",
                    "charges": "5",
                    "charges_per_level": "5",
                },
                "ac130": {
                    "orbit_seconds": "180.0",
                    "salvo_count": "24",
                    "damage": "180.0",
                    "charges": "5",
                },
                "cruise_missile": {
                    "blast_radius": "120.0",
                    "damage": "400.0",
                    "charges": "10",
                },
                "airstrike": {"charges": "5", "charges_per_level": "5"},
                "fire_bomb": {"charges": "5"},
                "cluster_bomb": {"charges": "5"},
            }
        ],
        "super_medic_buildings": [
            {
                "cure": {
                    "radius": "60.0",
                    "cloud_seconds": "25.0",
                    "duration": "45.0",
                    "charges": "5",
                },
                "building_class": {
                    "money_discount_percent": "40.0",
                    "supply_reload_percent": "60.0",
                    "repair_hp_per_second": "120.0",
                    "evacuate_count": "15",
                    "radio_range_percent": "100.0",
                    "command_speed_percent": "50.0",
                },
            }
        ],
        "no_friendly_fire": [
            {
                "battle": {
                    "autonomous_friendly_fire": "false",
                    "hardcore_autonomous_friendly_fire": "false",
                    "ultra_hardcore_autonomous_friendly_fire": "false",
                }
            }
        ],
        "instant_bridges": [
            {
                "bridge": {
                    "hp_min": "1",
                    "hp_max": "10",
                    "hp_per_length": "0.1",
                    "hp_per_width": "0.1",
                }
            }
        ],
        "no_mutations": [
            {
                "mosh_pit": {
                    "max_live": "0",
                    "chance_percent_last_stage": "0.0",
                    "explosive_weight": "0.0",
                    "shielded_weight": "0.0",
                    "giant_weight": "0.0",
                    "swimmer_weight": "0.0",
                }
            }
        ],
        "fast_evac": [
            {
                "civilian": {
                    "calm_speed": "9.0",
                    "flee_speed_below": "3.0",
                    "flee_speed_above": "9.0",
                    "flee_fast_percent": "60.0",
                },
                "evac": {"corridor_flee_percent": "95.0"},
                "building_class": {"evacuate_count": "15", "evacuate_seconds": "0.5"},
            }
        ],
        "edge_spawns_safe": [
            {"outbreak": {"edge_spawn": "true"}},
        ],
        "easy_badges": [
            {
                "badges": {
                    "bronze_percent": "0.1",
                    "silver_percent": "0.2",
                    "gold_percent": "0.3",
                    "diamond_percent": "0.5",
                    "sapphire_percent": "0.7",
                    "emerald_percent": "0.8",
                    "ruby_percent": "1.0",
                    "silver_percent_per_stage": "0.0",
                    "gold_percent_per_stage": "0.0",
                    "diamond_percent_per_stage": "0.0",
                    "sapphire_percent_per_stage": "0.0",
                    "emerald_percent_per_stage": "0.0",
                    "ruby_percent_per_stage": "0.0",
                    "secret_tier_civilians": "0",
                }
            }
        ],
        "unlock_all_arsenal": [
            {"upgrades": {"hide_unit_upgrades": "false"}},
        ],
    }


FEATURE_TABLE = _build_feature_table()


@dataclass(frozen=True)
class TrainerState:
    invulnerable_walls: bool = False
    infinite_ammo: bool = False
    fast_abilities: bool = False
    weak_horde: bool = False
    slow_horde: bool = False
    free_defense: bool = False
    arsenal_power_mode: str = "x1"
    arsenal_range_mode: str = "x1"
    mega_superweapons: bool = False
    super_medic_buildings: bool = False
    no_friendly_fire: bool = False
    instant_bridges: bool = False
    money_mode: str = "x1"
    sp_mode: str = "x1"
    horde_size_mode: str = "100"
    no_mutations: bool = False
    fast_evac: bool = False
    edge_spawns_safe: bool = False
    easy_badges: bool = False
    unlock_all_arsenal: bool = False
    menu_hotkey: str = "F1"
    ui_scale: int = 100
    mini_hud: bool = True

    def __post_init__(self) -> None:
        for field_name, allowed in _FIELD_CHOICES:
            value = getattr(self, field_name)
            if value not in allowed:
                raise ValueError(f"Unsupported {field_name}: {value}")

    def active_feature_count(self) -> int:
        bool_count = sum(1 for name in BOOL_FEATURES if getattr(self, name))
        mode_count = sum(1 for name, default in MODE_DEFAULTS.items() if getattr(self, name) != default)
        return bool_count + mode_count

    def with_combat_reset(self) -> TrainerState:
        return replace(self, **{name: False for name in COMBAT_BOOL_FEATURES})

    def with_gameplay_reset(self) -> TrainerState:
        return TrainerState(
            menu_hotkey=self.menu_hotkey,
            ui_scale=self.ui_scale,
            mini_hud=self.mini_hud,
        )

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)

    @classmethod
    def from_dict(cls, raw: dict[str, Any]) -> TrainerState:
        kwargs: dict[str, Any] = {name: bool(raw.get(name, False)) for name in BOOL_FEATURES}
        for mode_name, default in MODE_DEFAULTS.items():
            kwargs[mode_name] = str(raw.get(mode_name, default))
        kwargs["menu_hotkey"] = str(raw.get("menu_hotkey", "F1"))
        kwargs["ui_scale"] = int(raw.get("ui_scale", 100))
        kwargs["mini_hud"] = bool(raw.get("mini_hud", True))
        return cls(**kwargs)


def get_preset_state(preset_name: str, base_ui: TrainerState | None = None) -> TrainerState:
    norm = preset_name.strip().lower()
    if norm not in PRESET_SPECS:
        raise ValueError(f"Unsupported preset: {preset_name}")
    ui = base_ui if base_ui is not None else TrainerState()
    return replace(ui.with_gameplay_reset(), **PRESET_SPECS[norm])


def sha256_hex(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _fmt_num(val: float) -> str:
    text = f"{round(val, 4):.4f}".rstrip("0")
    return f"{text}0" if text.endswith(".") else text


def _merge_patch(target: dict[str, dict[str, str]], patch: dict[str, dict[str, str]]) -> None:
    for section, kv in patch.items():
        target.setdefault(section, {}).update(kv)


def _build_arsenal_power_patch(mode: str) -> dict[str, dict[str, str]]:
    mult = ARSENAL_POWER_MULTS.get(mode)
    if mult is None:
        return {}
    rate_mult = min(mult, 4.0)
    patch: dict[str, dict[str, str]] = {}
    for sec, (base_dmg, rate_key, base_rate, floor_val) in ARSENAL_POWER_BASE.items():
        rate_val = base_rate * rate_mult if rate_key == "fire_rate" else max(base_rate / rate_mult, floor_val)
        patch[sec] = {"damage": _fmt_num(base_dmg * mult), rate_key: _fmt_num(rate_val)}
    return patch


def _build_arsenal_range_patch(mode: str) -> dict[str, dict[str, str]]:
    mult = ARSENAL_RANGE_MULTS.get(mode)
    if mult is None:
        return {}
    return {
        sec: {key: _fmt_num(base * mult) for key, base in pairs}
        for sec, pairs in ARSENAL_RANGE_BASE.items()
    }


def build_balance_overrides(state: TrainerState) -> dict[str, dict[str, str]]:
    merged: dict[str, dict[str, str]] = {}
    for flag_name, patches in FEATURE_TABLE.items():
        if getattr(state, flag_name):
            for patch in patches:
                _merge_patch(merged, patch)
    _merge_patch(merged, _build_arsenal_power_patch(state.arsenal_power_mode))
    _merge_patch(merged, _build_arsenal_range_patch(state.arsenal_range_mode))
    mode_table = (
        ("economy", MONEY_OVERRIDES.get(state.money_mode)),
        ("skill_points", SP_OVERRIDES.get(state.sp_mode)),
        ("outbreak", HORDE_SIZE_OVERRIDES.get(state.horde_size_mode)),
    )
    for sec, kv in mode_table:
        if kv:
            _merge_patch(merged, {sec: kv})
    return merged


def render_balance_ini(clean_balance_bytes: bytes, state: TrainerState) -> bytes:
    overrides = build_balance_overrides(state)
    if not overrides:
        return clean_balance_bytes
    base_text = clean_balance_bytes.decode("utf-8").rstrip("\r\n")
    lines = [base_text, "", MODDED_HEADER]
    for section, kv in overrides.items():
        lines.append(f"[{section}]")
        lines.extend(f"{k} = {v}" for k, v in kv.items())
        lines.append("")
    return "\n".join(lines).encode("utf-8")


def _parse_unlock_line_section(stripped: str, current: str) -> str:
    if stripped.startswith("[") and "]" in stripped:
        return stripped[1 : stripped.index("]")].strip()
    return current


def _is_unlock_entry(stripped: str) -> bool:
    return bool(stripped) and not stripped.startswith(("#", ";", "["))


def _collect_unlock_entries(raw_lines: list[str]) -> tuple[list[str], set[str]]:
    start_seen: set[str] = set()
    order_items: list[str] = []
    current = ""
    for line in raw_lines:
        stripped = line.strip()
        current = _parse_unlock_line_section(stripped, current)
        if not _is_unlock_entry(stripped):
            continue
        key = stripped.split("#", 1)[0].strip()
        if current == "start":
            start_seen.add(key)
        elif current == "order" and key not in start_seen:
            start_seen.add(key)
            order_items.append(key)
    return order_items, start_seen


def render_unlocks_ini(clean_unlocks_bytes: bytes, unlock_all: bool) -> bytes:
    if not unlock_all:
        return clean_unlocks_bytes
    raw_lines = clean_unlocks_bytes.decode("utf-8").splitlines()
    order_items, _ = _collect_unlock_entries(raw_lines)
    rebuilt = [MODDED_HEADER]
    current = ""
    inserted = False
    for line in raw_lines:
        stripped = line.strip()
        next_sec = _parse_unlock_line_section(stripped, current)
        if current == "start" and next_sec != "start" and not inserted:
            rebuilt.extend(order_items)
            inserted = True
        current = next_sec
        if current == "order" and _is_unlock_entry(stripped):
            continue
        rebuilt.append(line)
    if not inserted:
        rebuilt.extend(order_items)
    return ("\n".join(rebuilt) + "\n").encode("utf-8")


def is_valid_game_dir(game_dir: Path | None) -> bool:
    if game_dir is None or not game_dir.is_dir():
        return False
    return all((game_dir / rel).is_file() for rel in TRACKED_FILES)


def atomic_write_bytes(path: Path, data: bytes) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp_path = path.parent / f".{path.name}.zar_trainer_tmp"
    try:
        tmp_path.write_bytes(data)
        os.replace(tmp_path, path)
    finally:
        tmp_path.unlink(missing_ok=True)
    if sha256_hex(path.read_bytes()) != sha256_hex(data):
        raise OSError(f"SHA-256 verification failed after writing {path}")


def _read_manifest_entries(manifest_path: Path) -> dict[str, Any]:
    if not manifest_path.is_file():
        return {}
    doc = json.loads(manifest_path.read_text(encoding="utf-8"))
    return dict(doc.get("entries", {}))


def _write_manifest_doc(manifest_path: Path, entries: dict[str, Any]) -> dict[str, Any]:
    doc = {
        "app_id": TARGET_APP_ID,
        "version": MOD_VERSION,
        "game_version": GAME_VERSION,
        "tier_mode": TIER_MODE,
        "updated_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "entries": entries,
    }
    atomic_write_bytes(manifest_path, json.dumps(doc, indent=2).encode("utf-8"))
    return doc


def _has_modded_marker(data: bytes) -> bool:
    return MODDED_HEADER_PREFIX.encode("utf-8") in data


def _prepare_clean_backup(
    game_dir: Path,
    backup_root: Path,
    entries: dict[str, Any],
    rel_key: str,
) -> bytes:
    live_bytes = (game_dir / rel_key).read_bytes()
    live_sha = sha256_hex(live_bytes)
    is_modded = _has_modded_marker(live_bytes)
    bak_path = backup_root / rel_key
    existing = entries.get(rel_key)
    if existing and bak_path.is_file():
        bak_bytes = bak_path.read_bytes()
        bak_sha = sha256_hex(bak_bytes)
        if existing.get("orig_sha256") != bak_sha:
            raise ValueError(f"Backup SHA-256 mismatch for {rel_key}")
        if is_modded or live_sha in (bak_sha, existing.get("patched_sha256")):
            return bak_bytes
    if is_modded:
        raise ValueError(f"Refusing to back up already modded file without clean backup: {rel_key}")
    atomic_write_bytes(bak_path, live_bytes)
    return live_bytes


def load_saved_state(game_dir: Path) -> TrainerState:
    cfg_path = game_dir / SETTINGS_FILE_NAME
    if not cfg_path.is_file():
        return TrainerState()
    raw = json.loads(cfg_path.read_text(encoding="utf-8"))
    return TrainerState.from_dict(raw)


def _manifest_entry(clean_bytes: bytes, patched_bytes: bytes) -> dict[str, Any]:
    return {
        "existed": True,
        "orig_sha256": sha256_hex(clean_bytes),
        "patched_sha256": sha256_hex(patched_bytes),
    }


def _write_trainer_files(game_dir: Path, state: TrainerState) -> dict[str, Any]:
    if not is_valid_game_dir(game_dir):
        raise FileNotFoundError(f"Invalid Zombies Aren't Real directory: {game_dir}")
    backup_root = game_dir / BACKUP_DIR_NAME
    manifest_path = backup_root / MANIFEST_NAME
    entries = _read_manifest_entries(manifest_path)

    clean_bal = _prepare_clean_backup(game_dir, backup_root, entries, "balance.ini")
    clean_unl = _prepare_clean_backup(game_dir, backup_root, entries, "unlocks.ini")

    patched_bal = render_balance_ini(clean_bal, state)
    patched_unl = render_unlocks_ini(clean_unl, state.unlock_all_arsenal)
    settings_bytes = json.dumps(state.to_dict(), indent=2).encode("utf-8")

    atomic_write_bytes(game_dir / "balance.ini", patched_bal)
    atomic_write_bytes(game_dir / "unlocks.ini", patched_unl)
    atomic_write_bytes(game_dir / SETTINGS_FILE_NAME, settings_bytes)

    entries["balance.ini"] = _manifest_entry(clean_bal, patched_bal)
    entries["unlocks.ini"] = _manifest_entry(clean_unl, patched_unl)
    return _write_manifest_doc(manifest_path, entries)


def install_trainer(game_dir: Path, state: TrainerState | None = None) -> dict[str, Any]:
    target_state = state if state is not None else load_saved_state(game_dir).with_combat_reset()
    return _write_trainer_files(game_dir, target_state)


def apply_state(game_dir: Path, state: TrainerState) -> dict[str, Any]:
    return _write_trainer_files(game_dir, state)


def _ensure_cloud_unlocks_backup(
    cloud_path: Path, backup_root: Path, entries: dict[str, Any]
) -> dict[str, Any]:
    if CLOUD_UNLOCKS_REL in entries:
        return dict(entries[CLOUD_UNLOCKS_REL])
    if not cloud_path.is_file():
        return {"existed": False, "backup_file": CLOUD_UNLOCKS_BAK_FILE, "orig_sha256": ""}
    orig_bytes = cloud_path.read_bytes()
    atomic_write_bytes(backup_root / CLOUD_UNLOCKS_BAK_FILE, orig_bytes)
    return {
        "existed": True,
        "backup_file": CLOUD_UNLOCKS_BAK_FILE,
        "orig_sha256": sha256_hex(orig_bytes),
    }


def unlock_profile_perks(game_dir: Path) -> int:
    if not is_valid_game_dir(game_dir):
        raise FileNotFoundError(f"Invalid Zombies Aren't Real directory: {game_dir}")
    backup_root = game_dir / BACKUP_DIR_NAME
    manifest_path = backup_root / MANIFEST_NAME
    entries = _read_manifest_entries(manifest_path)

    cloud_path = game_dir / CLOUD_DIR_NAME / "unlocks.ini"
    entry = _ensure_cloud_unlocks_backup(cloud_path, backup_root, entries)

    raw_text = cloud_path.read_text(encoding="utf-8") if cloud_path.is_file() else ""
    existing_lines = {line.strip() for line in raw_text.splitlines() if line.strip()}
    missing = [line for line in PROFILE_PERK_LINES if line not in existing_lines]
    if missing:
        prefix = raw_text.rstrip("\r\n")
        combined = f"{prefix}\n" if prefix else ""
        patched_bytes = (combined + "\n".join(missing) + "\n").encode("utf-8")
        atomic_write_bytes(cloud_path, patched_bytes)
        entry["patched_sha256"] = sha256_hex(patched_bytes)
    else:
        entry.setdefault("patched_sha256", sha256_hex(cloud_path.read_bytes()) if cloud_path.is_file() else "")

    entries[CLOUD_UNLOCKS_REL] = entry
    _write_manifest_doc(manifest_path, entries)
    return len(missing)


def list_save_snapshots(game_dir: Path) -> list[Path]:
    snaps_root = game_dir / BACKUP_DIR_NAME / SNAPSHOTS_DIR_NAME
    if not snaps_root.is_dir():
        return []
    return sorted(p for p in snaps_root.iterdir() if p.is_dir())


def _next_snapshot_dir(snaps_root: Path) -> Path:
    stamp = datetime.now(timezone.utc).strftime("%Y%m%d_%H%M%S")
    candidate = snaps_root / stamp
    if not candidate.exists():
        return candidate
    idx = 1
    while (snaps_root / f"{stamp}_{idx:02d}").exists():
        idx += 1
    return snaps_root / f"{stamp}_{idx:02d}"


def _collect_cloud_files(cloud_root: Path) -> list[Path]:
    files: list[Path] = []
    for rel_file in SAVE_SNAPSHOT_FILES:
        path = cloud_root / rel_file
        if path.is_file():
            files.append(path)
    for rel_dir in SAVE_SNAPSHOT_DIRS:
        sub = cloud_root / rel_dir
        if sub.is_dir():
            files.extend(sorted(p for p in sub.rglob("*") if p.is_file()))
    return files


def create_save_snapshot(game_dir: Path) -> Path:
    if not is_valid_game_dir(game_dir):
        raise FileNotFoundError(f"Invalid Zombies Aren't Real directory: {game_dir}")
    cloud_root = game_dir / CLOUD_DIR_NAME
    cloud_files = _collect_cloud_files(cloud_root)
    if not cloud_files:
        raise FileNotFoundError(f"No save files found in {cloud_root}")

    snap_dir = _next_snapshot_dir(game_dir / BACKUP_DIR_NAME / SNAPSHOTS_DIR_NAME)
    manifest_files: dict[str, str] = {}
    for src in cloud_files:
        rel_str = src.relative_to(cloud_root).as_posix()
        data = src.read_bytes()
        atomic_write_bytes(snap_dir / rel_str, data)
        manifest_files[rel_str] = sha256_hex(data)

    snap_doc = {
        "created_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "files": manifest_files,
    }
    atomic_write_bytes(snap_dir / SNAPSHOT_MANIFEST_NAME, json.dumps(snap_doc, indent=2).encode("utf-8"))
    return snap_dir


def _prune_stale_snapshot_files(cloud_root: Path, expected_rels: set[str]) -> None:
    for rel_dir in SAVE_SNAPSHOT_DIRS:
        sub = cloud_root / rel_dir
        if not sub.is_dir():
            continue
        for existing in sub.rglob("*"):
            if existing.is_file() and existing.relative_to(cloud_root).as_posix() not in expected_rels:
                existing.unlink()


def restore_latest_save_snapshot(game_dir: Path) -> tuple[Path, int]:
    snapshots = list_save_snapshots(game_dir)
    if not snapshots:
        raise FileNotFoundError("No save snapshots found.")
    snap_dir = snapshots[-1]
    manifest_path = snap_dir / SNAPSHOT_MANIFEST_NAME
    if not manifest_path.is_file():
        raise FileNotFoundError(f"Missing {SNAPSHOT_MANIFEST_NAME} in {snap_dir}")
    manifest_files: dict[str, str] = json.loads(manifest_path.read_text(encoding="utf-8")).get("files", {})

    verified_payloads: list[tuple[str, bytes]] = []
    for rel_str, expected_sha in sorted(manifest_files.items()):
        data = (snap_dir / rel_str).read_bytes()
        if sha256_hex(data) != expected_sha:
            raise ValueError(f"Snapshot SHA-256 mismatch for {rel_str}")
        verified_payloads.append((rel_str, data))

    cloud_root = game_dir / CLOUD_DIR_NAME
    _prune_stale_snapshot_files(cloud_root, set(manifest_files.keys()))
    for rel_str, data in verified_payloads:
        atomic_write_bytes(cloud_root / rel_str, data)
    return snap_dir, len(verified_payloads)


def _restore_manifest_entry(game_dir: Path, backup_root: Path, rel_key: str, entry: dict[str, Any]) -> int:
    live_path = game_dir / rel_key
    if not entry.get("existed", True):
        live_path.unlink(missing_ok=True)
        return 0
    bak_rel = str(entry.get("backup_file") or rel_key)
    bak_bytes = (backup_root / bak_rel).read_bytes()
    if sha256_hex(bak_bytes) != entry.get("orig_sha256"):
        raise ValueError(f"Backup SHA-256 mismatch during uninstall for {rel_key}")
    atomic_write_bytes(live_path, bak_bytes)
    return 1


def uninstall_trainer(game_dir: Path) -> int:
    backup_root = game_dir / BACKUP_DIR_NAME
    manifest_path = backup_root / MANIFEST_NAME
    if not manifest_path.is_file():
        raise FileNotFoundError("trainer_backup_orig/backup_manifest.json not found.")
    entries = _read_manifest_entries(manifest_path)
    restored = sum(
        _restore_manifest_entry(game_dir, backup_root, rel_key, entries[rel_key])
        for rel_key in sorted(entries.keys())
    )
    (game_dir / SETTINGS_FILE_NAME).unlink(missing_ok=True)
    shutil.rmtree(backup_root)
    return restored


def get_status(game_dir: Path | None) -> dict[str, Any]:
    if game_dir is None or not is_valid_game_dir(game_dir):
        return {
            "valid": False,
            "installed": False,
            "version": MOD_VERSION,
            "game_version": GAME_VERSION,
            "tier_mode": TIER_MODE,
            "game_dir": "NOT_FOUND",
            "snapshots": 0,
            "state": TrainerState().to_dict(),
        }
    installed = (game_dir / BACKUP_DIR_NAME / MANIFEST_NAME).is_file()
    state = load_saved_state(game_dir) if installed else TrainerState()
    return {
        "valid": True,
        "installed": installed,
        "version": MOD_VERSION,
        "game_version": GAME_VERSION,
        "tier_mode": TIER_MODE,
        "game_dir": str(game_dir),
        "snapshots": len(list_save_snapshots(game_dir)),
        "state": state.to_dict(),
    }


def _apply_cli_mutations(base: TrainerState, args: argparse.Namespace) -> TrainerState:
    data = base.to_dict()
    for feat in args.enable or ():
        data[feat] = True
    for feat in args.disable or ():
        data[feat] = False
    mode_arg_map = (
        ("arsenal_power", "arsenal_power_mode"),
        ("arsenal_range", "arsenal_range_mode"),
        ("money_mode", "money_mode"),
        ("sp_mode", "sp_mode"),
        ("horde_size", "horde_size_mode"),
    )
    for arg_name, field_name in mode_arg_map:
        val = getattr(args, arg_name, None)
        if val:
            data[field_name] = val
    return TrainerState.from_dict(data)


def _build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Zombies Aren't Real Mod-Menu Core CLI v2.0")
    parser.add_argument("--status", action="store_true")
    parser.add_argument("--install", action="store_true")
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--reset", action="store_true")
    parser.add_argument("--uninstall", action="store_true")
    parser.add_argument("--snapshot", action="store_true")
    parser.add_argument("--restore-snapshot", action="store_true")
    parser.add_argument("--unlock-perks", action="store_true")
    parser.add_argument("--preset", choices=PRESETS)
    parser.add_argument("--game-dir", required=True)
    parser.add_argument("--enable", action="append", choices=BOOL_FEATURES)
    parser.add_argument("--disable", action="append", choices=BOOL_FEATURES)
    parser.add_argument("--arsenal-power", choices=ARSENAL_POWER_MODES)
    parser.add_argument("--arsenal-range", choices=ARSENAL_RANGE_MODES)
    parser.add_argument("--money-mode", choices=MONEY_MODES)
    parser.add_argument("--sp-mode", choices=SP_MODES)
    parser.add_argument("--horde-size", choices=HORDE_SIZE_MODES)
    return parser


def _run_utility_action(game_dir: Path, args: argparse.Namespace) -> int | None:
    if args.uninstall:
        count = uninstall_trainer(game_dir)
        print(f"Uninstalled: restored {count} files.")
        return 0
    if args.snapshot:
        snap = create_save_snapshot(game_dir)
        print(f"Snapshot created: {snap}")
        return 0
    if args.restore_snapshot:
        snap, count = restore_latest_save_snapshot(game_dir)
        print(f"Snapshot restored ({count} files): {snap}")
        return 0
    if args.unlock_perks:
        added = unlock_profile_perks(game_dir)
        print(f"Profile perks updated: added {added} perks.")
        return 0
    if args.reset:
        apply_state(game_dir, load_saved_state(game_dir).with_gameplay_reset())
        print("Reset all mod-menu toggles to vanilla defaults.")
        return 0
    return None


def _run_cli_action(game_dir: Path, args: argparse.Namespace) -> int:
    util_rc = _run_utility_action(game_dir, args)
    if util_rc is not None:
        return util_rc
    saved = load_saved_state(game_dir)
    if args.preset:
        base = get_preset_state(args.preset, saved)
    else:
        base = saved if args.apply else saved.with_combat_reset()
    next_state = _apply_cli_mutations(base, args)
    if args.install:
        install_trainer(game_dir, next_state)
    else:
        apply_state(game_dir, next_state)
    print("Applied mod-menu state.")
    return 0


def main(argv: list[str] | None = None) -> int:
    args = _build_parser().parse_args(argv)
    game_dir = Path(args.game_dir).expanduser().resolve()
    if args.status:
        st = get_status(game_dir)
        print(json.dumps(st))
        return 0 if st["valid"] else 2
    try:
        return _run_cli_action(game_dir, args)
    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":  # pragma: no cover
    raise SystemExit(main())
