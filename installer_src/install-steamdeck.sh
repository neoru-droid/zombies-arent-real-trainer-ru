#!/bin/sh
# Autonomous SteamOS / Linux installer & configurator for Zombies Aren't Real Mod-Menu v2.0.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
export ZAR_SCRIPT_DIR="$SCRIPT_DIR"

if ! command -v python3 >/dev/null 2>&1; then
    echo "ОШИБКА: не найден python3 (штатно входит в SteamOS и современные дистрибутивы Linux)." >&2
    exit 1
fi

exec python3 - "$@" <<'PYEOF'
from __future__ import annotations

import argparse
from dataclasses import asdict, dataclass, replace
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
from typing import Any

TARGET_APP_ID = 5185890
MOD_VERSION = "2.0"
GAME_VERSION = "0.45.1 (Build 26920962)"
TIER_MODE = "free_full"
GAME_TITLE = "Zombies Aren't Real"
GAME_FOLDER_NAME = "Zombies-Arent-Real"
ALT_GAME_FOLDER_NAME = "Zombies Aren't Real"
GAME_EXE_NAME = "zombies-arent-real.exe"
SITE_URL = "https://neoru-droid.github.io/games/zombies-arent-real/"
BOOSTY_URL = "https://boosty.to/cd_tixo/posts/0ec0506b-063f-4be2-a788-40ebe320add7"
GITHUB_URL = "https://github.com/neoru-droid/zombies-arent-real-trainer-ru"
TELEGRAM_URL = "https://t.me/neoru_droid"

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
MODDED_HEADER = "# [NEOTRAINER_MODDED_FILE v2.0]"

ARSENAL_POWER_MODES = ("x1", "x2", "x5", "x10")
ARSENAL_RANGE_MODES = ("x1", "x1.5", "x2", "max")
MONEY_MODES = ("x1", "x2", "x5", "plus_50k")
SP_MODES = ("x1", "x2", "x5", "plus_50")
HORDE_SIZE_MODES = ("25", "50", "100", "200")
MENU_HOTKEYS = ("F1", "F2", "Insert", "Home")
UI_SCALES = (85, 100, 120)
PRESETS = ("comfort", "godmode", "sandbox", "vanilla")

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
    "25": {"zombies_per_spawn": "50", "zombies_per_spawn_per_level": "10", "edge_spawn_zombies": "65"},
    "50": {"zombies_per_spawn": "100", "zombies_per_spawn_per_level": "20", "edge_spawn_zombies": "125"},
    "200": {"zombies_per_spawn": "400", "zombies_per_spawn_per_level": "80", "edge_spawn_zombies": "500"},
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

VDF_PATH_RE = re.compile(r'"path"\s+"([^"]+)"')
ACF_DIR_RE = re.compile(r'"installdir"\s+"([^"]+)"')


def _expand_sections(sections: tuple[str, ...], kv: dict[str, str]) -> dict[str, dict[str, str]]:
    return {sec: dict(kv) for sec in sections}


FEATURE_TABLE: dict[str, list[dict[str, dict[str, str]]]] = {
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
        allowed_modes: dict[str, tuple[str, ...]] = {
            "arsenal_power_mode": ARSENAL_POWER_MODES,
            "arsenal_range_mode": ARSENAL_RANGE_MODES,
            "money_mode": MONEY_MODES,
            "sp_mode": SP_MODES,
            "horde_size_mode": HORDE_SIZE_MODES,
        }
        kwargs: dict[str, Any] = {name: bool(raw.get(name, False)) for name in BOOL_FEATURES}
        for mode_name, default in MODE_DEFAULTS.items():
            val = str(raw.get(mode_name, default))
            kwargs[mode_name] = val if val in allowed_modes[mode_name] else default
        hk = str(raw.get("menu_hotkey", "F1"))
        sc = int(raw.get("ui_scale", 100))
        kwargs["menu_hotkey"] = hk if hk in MENU_HOTKEYS else "F1"
        kwargs["ui_scale"] = sc if sc in UI_SCALES else 100
        kwargs["mini_hud"] = bool(raw.get("mini_hud", True))
        return cls(**kwargs)


def get_preset_state(preset_name: str, base_ui: TrainerState | None = None) -> TrainerState:
    norm = preset_name.strip().lower()
    if norm not in PRESET_SPECS:
        raise ValueError(f"Неизвестный пресет: {preset_name}")
    ui = base_ui if base_ui is not None else TrainerState()
    return replace(ui.with_gameplay_reset(), **PRESET_SPECS[norm])


def sha256_hex(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _fmt_num(val: float) -> str:
    text = f"{round(val, 4):.4f}".rstrip("0")
    return f"{text}0" if text.endswith(".") else text


def _merge_patch(target: dict[str, dict[str, str]], patch: dict[str, dict[str, str]]) -> None:
    for sec, kv in patch.items():
        target.setdefault(sec, {}).update(kv)


def build_balance_overrides(state: TrainerState) -> dict[str, dict[str, str]]:
    merged: dict[str, dict[str, str]] = {}
    for flag_name, patches in FEATURE_TABLE.items():
        if getattr(state, flag_name):
            for patch in patches:
                _merge_patch(merged, patch)
    p_mult = ARSENAL_POWER_MULTS.get(state.arsenal_power_mode)
    if p_mult is not None:
        r_mult = min(p_mult, 4.0)
        for sec, (base_dmg, rate_key, base_rate, floor_val) in ARSENAL_POWER_BASE.items():
            r_val = base_rate * r_mult if rate_key == "fire_rate" else max(base_rate / r_mult, floor_val)
            _merge_patch(merged, {sec: {"damage": _fmt_num(base_dmg * p_mult), rate_key: _fmt_num(r_val)}})
    rg_mult = ARSENAL_RANGE_MULTS.get(state.arsenal_range_mode)
    if rg_mult is not None:
        for sec, pairs in ARSENAL_RANGE_BASE.items():
            _merge_patch(merged, {sec: {k: _fmt_num(base * rg_mult) for k, base in pairs}})
    if state.money_mode in MONEY_OVERRIDES:
        _merge_patch(merged, {"economy": MONEY_OVERRIDES[state.money_mode]})
    if state.sp_mode in SP_OVERRIDES:
        _merge_patch(merged, {"skill_points": SP_OVERRIDES[state.sp_mode]})
    if state.horde_size_mode in HORDE_SIZE_OVERRIDES:
        _merge_patch(merged, {"outbreak": HORDE_SIZE_OVERRIDES[state.horde_size_mode]})
    return merged


def render_balance_ini(clean_bytes: bytes, state: TrainerState) -> bytes:
    overrides = build_balance_overrides(state)
    if not overrides:
        return clean_bytes
    base_text = clean_bytes.decode("utf-8").rstrip("\r\n")
    lines = [base_text, "", MODDED_HEADER]
    for sec, kv in overrides.items():
        lines.append(f"[{sec}]")
        lines.extend(f"{k} = {v}" for k, v in kv.items())
        lines.append("")
    return "\n".join(lines).encode("utf-8")


def render_unlocks_ini(clean_bytes: bytes, unlock_all: bool) -> bytes:
    if not unlock_all:
        return clean_bytes
    raw_lines = clean_bytes.decode("utf-8").splitlines()
    start_seen: set[str] = set()
    order_items: list[str] = []
    cur = ""
    for line in raw_lines:
        s = line.strip()
        if s.startswith("[") and "]" in s:
            cur = s[1 : s.index("]")].strip()
            continue
        if not s or s.startswith(("#", ";")):
            continue
        key = s.split("#", 1)[0].strip()
        if cur == "start":
            start_seen.add(key)
        elif cur == "order" and key not in start_seen:
            start_seen.add(key)
            order_items.append(key)

    rebuilt = [MODDED_HEADER]
    cur = ""
    inserted = False
    for line in raw_lines:
        s = line.strip()
        nxt = s[1 : s.index("]")].strip() if (s.startswith("[") and "]" in s) else cur
        if cur == "start" and nxt != "start" and not inserted:
            rebuilt.extend(order_items)
            inserted = True
        cur = nxt
        if cur == "order" and s and not s.startswith(("#", ";", "[")):
            continue
        rebuilt.append(line)
    if not inserted:
        rebuilt.extend(order_items)
    return ("\n".join(rebuilt) + "\n").encode("utf-8")


def is_valid_game_dir(path: Path | None) -> bool:
    if path is None or not path.is_dir():
        return False
    return all((path / f).is_file() for f in TRACKED_FILES)


def _steam_library_dirs() -> list[Path]:
    home = Path.home()
    steam_roots = [
        home / ".local" / "share" / "Steam",
        home / ".steam" / "steam",
        home / ".var" / "app" / "com.valvesoftware.Steam" / ".local" / "share" / "Steam",
    ]
    libs: list[Path] = []
    for sr in steam_roots:
        if sr.is_dir():
            libs.append(sr)
            vdf = sr / "steamapps" / "libraryfolders.vdf"
            if vdf.is_file():
                libs.extend(
                    Path(p.replace("\\\\", "\\"))
                    for p in VDF_PATH_RE.findall(vdf.read_text("utf-8", "ignore"))
                )
    media = Path("/run/media")
    if media.is_dir():
        for sub in sorted(media.iterdir()):
            libs.extend((sub, sub / "SteamLibrary"))
            if sub.is_dir():
                for leaf in sorted(sub.iterdir()):
                    libs.extend((leaf, leaf / "SteamLibrary"))
    return list(dict.fromkeys(libs))


def detect_game_dir(explicit: str | None, script_dir: Path) -> Path | None:
    if explicit and explicit.strip():
        cand = Path(explicit.strip().strip('"')).expanduser()
        cand = cand.parent if cand.is_file() else cand
        return cand.resolve() if is_valid_game_dir(cand) else None

    for lib in _steam_library_dirs():
        sa = lib / "steamapps"
        acf = sa / f"appmanifest_{TARGET_APP_ID}.acf"
        if acf.is_file():
            m = ACF_DIR_RE.search(acf.read_text("utf-8", "ignore"))
            if m and is_valid_game_dir(sa / "common" / m.group(1)):
                return (sa / "common" / m.group(1)).resolve()
        for folder in (GAME_FOLDER_NAME, ALT_GAME_FOLDER_NAME):
            if is_valid_game_dir(sa / "common" / folder):
                return (sa / "common" / folder).resolve()

    for local_cand in (script_dir, script_dir.parent):
        if is_valid_game_dir(local_cand):
            return local_cand.resolve()
    return None


def _atomic_write(path: Path, data: bytes) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.parent / f".{path.name}.zar_trainer_tmp"
    try:
        tmp.write_bytes(data)
        os.replace(tmp, path)
    finally:
        tmp.unlink(missing_ok=True)
    if sha256_hex(path.read_bytes()) != sha256_hex(data):
        raise OSError(f"Ошибка проверки SHA-256 после записи {path}")


def _write_manifest(mf_path: Path, entries: dict[str, Any]) -> None:
    doc = {
        "app_id": TARGET_APP_ID,
        "version": MOD_VERSION,
        "game_version": GAME_VERSION,
        "tier_mode": TIER_MODE,
        "updated_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "entries": entries,
    }
    _atomic_write(mf_path, json.dumps(doc, indent=2).encode("utf-8"))


def _prepare_clean(game_dir: Path, backup_root: Path, entries: dict[str, Any], rel_key: str) -> bytes:
    live_bytes = (game_dir / rel_key).read_bytes()
    live_sha = sha256_hex(live_bytes)
    is_modded = MODDED_HEADER_PREFIX.encode("utf-8") in live_bytes
    bak_path = backup_root / rel_key
    existing = entries.get(rel_key)
    if existing and bak_path.is_file():
        bak_bytes = bak_path.read_bytes()
        bak_sha = sha256_hex(bak_bytes)
        if existing.get("orig_sha256") != bak_sha:
            raise ValueError(f"Повреждена резервная копия {rel_key}")
        if is_modded or live_sha in (bak_sha, existing.get("patched_sha256")):
            return bak_bytes
    if is_modded:
        raise ValueError(f"Файл {rel_key} уже изменён мод-меню, но чистая резервная копия отсутствует.")
    _atomic_write(bak_path, live_bytes)
    return live_bytes


def load_saved_state(game_dir: Path) -> TrainerState:
    p = game_dir / SETTINGS_FILE_NAME
    if not p.is_file():
        return TrainerState()
    return TrainerState.from_dict(json.loads(p.read_text("utf-8")))


def is_installed(game_dir: Path) -> bool:
    return (game_dir / BACKUP_DIR_NAME / MANIFEST_NAME).is_file()


def apply_trainer_state(game_dir: Path, state: TrainerState) -> None:
    backup_root = game_dir / BACKUP_DIR_NAME
    mf_path = backup_root / MANIFEST_NAME
    entries: dict[str, Any] = (
        json.loads(mf_path.read_text("utf-8")).get("entries", {}) if mf_path.is_file() else {}
    )
    clean_bal = _prepare_clean(game_dir, backup_root, entries, "balance.ini")
    clean_unl = _prepare_clean(game_dir, backup_root, entries, "unlocks.ini")

    patched_bal = render_balance_ini(clean_bal, state)
    patched_unl = render_unlocks_ini(clean_unl, state.unlock_all_arsenal)

    _atomic_write(game_dir / "balance.ini", patched_bal)
    _atomic_write(game_dir / "unlocks.ini", patched_unl)
    _atomic_write(game_dir / SETTINGS_FILE_NAME, json.dumps(state.to_dict(), indent=2).encode("utf-8"))

    entries["balance.ini"] = {
        "existed": True,
        "orig_sha256": sha256_hex(clean_bal),
        "patched_sha256": sha256_hex(patched_bal),
    }
    entries["unlocks.ini"] = {
        "existed": True,
        "orig_sha256": sha256_hex(clean_unl),
        "patched_sha256": sha256_hex(patched_unl),
    }
    _write_manifest(mf_path, entries)


def unlock_profile_perks(game_dir: Path) -> int:
    backup_root = game_dir / BACKUP_DIR_NAME
    mf_path = backup_root / MANIFEST_NAME
    entries: dict[str, Any] = (
        json.loads(mf_path.read_text("utf-8")).get("entries", {}) if mf_path.is_file() else {}
    )
    cloud_path = game_dir / CLOUD_DIR_NAME / "unlocks.ini"
    if CLOUD_UNLOCKS_REL in entries:
        entry = dict(entries[CLOUD_UNLOCKS_REL])
    elif cloud_path.is_file():
        orig_bytes = cloud_path.read_bytes()
        _atomic_write(backup_root / CLOUD_UNLOCKS_BAK_FILE, orig_bytes)
        entry = {
            "existed": True,
            "backup_file": CLOUD_UNLOCKS_BAK_FILE,
            "orig_sha256": sha256_hex(orig_bytes),
        }
    else:
        entry = {"existed": False, "backup_file": CLOUD_UNLOCKS_BAK_FILE, "orig_sha256": ""}

    raw_text = cloud_path.read_text("utf-8") if cloud_path.is_file() else ""
    existing = {line.strip() for line in raw_text.splitlines() if line.strip()}
    missing = [line for line in PROFILE_PERK_LINES if line not in existing]
    if missing:
        prefix = raw_text.rstrip("\r\n")
        combined = f"{prefix}\n" if prefix else ""
        patched = (combined + "\n".join(missing) + "\n").encode("utf-8")
        _atomic_write(cloud_path, patched)
        entry["patched_sha256"] = sha256_hex(patched)
    elif cloud_path.is_file():
        entry["patched_sha256"] = sha256_hex(cloud_path.read_bytes())

    entries[CLOUD_UNLOCKS_REL] = entry
    _write_manifest(mf_path, entries)
    return len(missing)


def list_save_snapshots(game_dir: Path) -> list[Path]:
    snaps_root = game_dir / BACKUP_DIR_NAME / SNAPSHOTS_DIR_NAME
    if not snaps_root.is_dir():
        return []
    return sorted(p for p in snaps_root.iterdir() if p.is_dir())


def create_save_snapshot(game_dir: Path) -> Path:
    cloud_root = game_dir / CLOUD_DIR_NAME
    files: list[Path] = []
    for rf in SAVE_SNAPSHOT_FILES:
        fp = cloud_root / rf
        if fp.is_file():
            files.append(fp)
    for rd in SAVE_SNAPSHOT_DIRS:
        sub = cloud_root / rd
        if sub.is_dir():
            files.extend(sorted(p for p in sub.rglob("*") if p.is_file()))
    if not files:
        raise FileNotFoundError(f"Файлы сохранений не найдены в {cloud_root}")

    snaps_root = game_dir / BACKUP_DIR_NAME / SNAPSHOTS_DIR_NAME
    stamp = datetime.now(timezone.utc).strftime("%Y%m%d_%H%M%S")
    snap_dir = snaps_root / stamp
    idx = 1
    while snap_dir.exists():
        snap_dir = snaps_root / f"{stamp}_{idx:02d}"
        idx += 1

    manifest_files: dict[str, str] = {}
    for src in files:
        rel_str = src.relative_to(cloud_root).as_posix()
        data = src.read_bytes()
        _atomic_write(snap_dir / rel_str, data)
        manifest_files[rel_str] = sha256_hex(data)

    snap_doc = {
        "created_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "files": manifest_files,
    }
    _atomic_write(snap_dir / SNAPSHOT_MANIFEST_NAME, json.dumps(snap_doc, indent=2).encode("utf-8"))
    return snap_dir


def restore_latest_save_snapshot(game_dir: Path) -> tuple[Path, int]:
    snaps = list_save_snapshots(game_dir)
    if not snaps:
        raise FileNotFoundError("Снимки сохранений не найдены.")
    snap_dir = snaps[-1]
    mf_path = snap_dir / SNAPSHOT_MANIFEST_NAME
    manifest_files: dict[str, str] = json.loads(mf_path.read_text("utf-8")).get("files", {})
    payloads: list[tuple[str, bytes]] = []
    for rel_str, expected_sha in sorted(manifest_files.items()):
        data = (snap_dir / rel_str).read_bytes()
        if sha256_hex(data) != expected_sha:
            raise ValueError(f"Несовпадение SHA-256 снимка для {rel_str}")
        payloads.append((rel_str, data))

    cloud_root = game_dir / CLOUD_DIR_NAME
    expected_set = set(manifest_files.keys())
    for rd in SAVE_SNAPSHOT_DIRS:
        sub = cloud_root / rd
        if sub.is_dir():
            for existing in sub.rglob("*"):
                if existing.is_file() and existing.relative_to(cloud_root).as_posix() not in expected_set:
                    existing.unlink()
    for rel_str, data in payloads:
        _atomic_write(cloud_root / rel_str, data)
    return snap_dir, len(payloads)


def uninstall_trainer(game_dir: Path) -> int:
    backup_root = game_dir / BACKUP_DIR_NAME
    mf_path = backup_root / MANIFEST_NAME
    if not mf_path.is_file():
        raise FileNotFoundError("Резервная копия мод-меню не найдена. Игра уже в исходном состоянии.")
    entries: dict[str, Any] = json.loads(mf_path.read_text("utf-8")).get("entries", {})
    restored = 0
    for rel_key in sorted(entries.keys()):
        entry = entries[rel_key]
        live_path = game_dir / rel_key
        if not entry.get("existed", True):
            live_path.unlink(missing_ok=True)
            continue
        bak_rel = str(entry.get("backup_file") or rel_key)
        bak_bytes = (backup_root / bak_rel).read_bytes()
        if sha256_hex(bak_bytes) != entry.get("orig_sha256"):
            raise ValueError(f"Несовпадение SHA-256 резервной копии {rel_key}")
        _atomic_write(live_path, bak_bytes)
        restored += 1
    (game_dir / SETTINGS_FILE_NAME).unlink(missing_ok=True)
    shutil.rmtree(backup_root)
    return restored


def _format_links_footer() -> str:
    return "\n".join(
        [
            f"Страница игры: {SITE_URL}",
            f"Boosty: {BOOSTY_URL}",
            f"Telegram: {TELEGRAM_URL}",
            f"GitHub: {GITHUB_URL}",
        ]
    )


def run_zenity_gui(script_dir: Path) -> int:
    game_dir = detect_game_dir(None, script_dir)
    if game_dir is None:
        picked = subprocess.run(
            ["zenity", "--file-selection", "--directory", f"--title=Выберите папку {GAME_TITLE}"],
            capture_output=True,
            text=True,
            check=False,
        )
        if picked.returncode != 0:
            return 0
        game_dir = detect_game_dir(picked.stdout.strip(), script_dir)
        if game_dir is None:
            subprocess.run(["zenity", "--error", f"--text=В выбранной папке не найден balance.ini / {GAME_EXE_NAME}."], check=False)
            return 1

    st = load_saved_state(game_dir)
    inst_txt = "Установлено" if is_installed(game_dir) else "Не установлено"
    snap_cnt = len(list_save_snapshots(game_dir))

    action_res = subprocess.run(
        [
            "zenity",
            "--list",
            "--radiolist",
            "--width=720",
            "--height=400",
            f"--title={GAME_TITLE} - Штабной терминал Обороны v{MOD_VERSION}",
            f"--text=Папка игры: {game_dir}\nСтатус: {inst_txt} | Снимков сейва: {snap_cnt}",
            "--column=",
            "--column=Код",
            "--column=Действие",
            "TRUE", "configure", "Настроить все 20 функций мод-меню вручную",
            "FALSE", "preset_comfort", "Пресет «Комфорт» (стены, патроны, урон x2, экономика x5, весь арсенал)",
            "FALSE", "preset_godmode", "Пресет «Бог обороны» (все 20 функций на максимум)",
            "FALSE", "preset_sandbox", "Пресет «Песочница» (бесплатная стройка, урон x5, мега-удары, живая орда)",
            "FALSE", "unlock_perks", "Записать 8 перков в профиль (steam_cloud/unlocks.ini)",
            "FALSE", "snapshot", "Создать снимок сохранений (steam_cloud)",
            "FALSE", "restore_snapshot", f"Откатить последний снимок сохранений ({snap_cnt} шт.)",
            "FALSE", "reset", "Сбросить все 20 функций к ванилле",
            "FALSE", "uninstall", "Удалить мод-меню и вернуть оригинальные файлы",
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    if action_res.returncode != 0:
        return 0

    chosen = action_res.stdout.strip()
    try:
        if chosen == "uninstall":
            uninstall_trainer(game_dir)
            subprocess.run(["zenity", "--info", f"--title={GAME_TITLE}", "--text=Мод-меню удалено. Оригинальные файлы восстановлены."], check=False)
            return 0
        if chosen == "reset":
            apply_trainer_state(game_dir, st.with_gameplay_reset())
            subprocess.run(["zenity", "--info", f"--title={GAME_TITLE}", "--text=Все 20 переключателей сброшены к обычным правилам."], check=False)
            return 0
        if chosen.startswith("preset_"):
            pname = chosen.split("_", 1)[1]
            apply_trainer_state(game_dir, get_preset_state(pname, st))
            subprocess.run(["zenity", "--info", f"--title={GAME_TITLE}", f"--text=Пресет «{pname}» применён!\n\n" + _format_links_footer()], check=False)
            return 0
        if chosen == "unlock_perks":
            added = unlock_profile_perks(game_dir)
            subprocess.run(["zenity", "--info", f"--title={GAME_TITLE}", f"--text=Профиль обновлён: добавлено перков {added}."], check=False)
            return 0
        if chosen == "snapshot":
            sp = create_save_snapshot(game_dir)
            subprocess.run(["zenity", "--info", f"--title={GAME_TITLE}", f"--text=Снимок сейва создан:\n{sp}"], check=False)
            return 0
        if chosen == "restore_snapshot":
            sp, cnt = restore_latest_save_snapshot(game_dir)
            subprocess.run(["zenity", "--info", f"--title={GAME_TITLE}", f"--text=Снимок восстановлен ({cnt} файлов):\n{sp}"], check=False)
            return 0

        checklist = subprocess.run(
            [
                "zenity",
                "--list",
                "--checklist",
                "--width=780",
                "--height=600",
                "--separator=|",
                f"--title={GAME_TITLE} - 20 функций мод-меню v{MOD_VERSION}",
                "--text=Отметьте нужные функции (подхватываются запущенной игрой за 0.5 сек):",
                "--column=Вкл",
                "--column=Ключ",
                "--column=Функция",
                "TRUE" if st.invulnerable_walls else "FALSE", "invulnerable_walls", "1. Неуязвимые стены и мгновенная стройка",
                "TRUE" if st.infinite_ammo else "FALSE", "infinite_ammo", "2. Бесконечный боезапас и перезарядка 0.05с",
                "TRUE" if st.fast_abilities else "FALSE", "fast_abilities", "3. Быстрые боевые способности (откат 3с)",
                "TRUE" if st.weak_horde else "FALSE", "weak_horde", "4. Слабая орда (убийство с 1 выстрела)",
                "TRUE" if st.slow_horde else "FALSE", "slow_horde", "5. Замедление орды (30% скорости)",
                "TRUE" if st.free_defense else "FALSE", "free_defense", "6. Бесплатная оборона и 99 безопасных зон",
                "TRUE" if st.arsenal_power_mode != "x1" else "FALSE", "arsenal_power", "7. Урон и темп стрельбы арсенала (x5)",
                "TRUE" if st.arsenal_range_mode != "x1" else "FALSE", "arsenal_range", "8. Дальность стрельбы обороны (x2)",
                "TRUE" if st.mega_superweapons else "FALSE", "mega_superweapons", "9. Мега-супероружие (Ядерка, AC-130, Ракеты)",
                "TRUE" if st.super_medic_buildings else "FALSE", "super_medic_buildings", "10. Супер-лекарство и бонусы особых зданий x2",
                "TRUE" if st.no_friendly_fire else "FALSE", "no_friendly_fire", "11. Защита мирных от огня своих башен",
                "TRUE" if st.instant_bridges else "FALSE", "instant_bridges", "12. Мгновенный подрыв мостов (1 выстрел)",
                "TRUE" if st.money_mode != "x1" else "FALSE", "money_boost", "13. Бюджет планирования (+$50 000)",
                "TRUE" if st.sp_mode != "x1" else "FALSE", "sp_boost", "14. Очки навыков (+50 ОН)",
                "TRUE" if st.horde_size_mode != "100" else "FALSE", "horde_half", "15. Режиссёр орды (размер волн 50%)",
                "TRUE" if st.no_mutations else "FALSE", "no_mutations", "16. Без мутаций и мош-питов",
                "TRUE" if st.fast_evac else "FALSE", "fast_evac", "17. Быстрая эвакуация мирных жителей",
                "TRUE" if st.edge_spawns_safe else "FALSE", "edge_spawns_safe", "18. Очаги с краёв карты",
                "TRUE" if st.easy_badges else "FALSE", "easy_badges", "19. Лёгкие Рубиновые медали (1%)",
                "TRUE" if st.unlock_all_arsenal else "FALSE", "unlock_all_arsenal", "20. Полный арсенал и улучшения со старта",
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        if checklist.returncode != 0:
            return 0
        picked = {x.strip() for x in checklist.stdout.strip().split("|") if x.strip()}
        new_state = TrainerState(
            invulnerable_walls="invulnerable_walls" in picked,
            infinite_ammo="infinite_ammo" in picked,
            fast_abilities="fast_abilities" in picked,
            weak_horde="weak_horde" in picked,
            slow_horde="slow_horde" in picked,
            free_defense="free_defense" in picked,
            arsenal_power_mode="x5" if "arsenal_power" in picked else "x1",
            arsenal_range_mode="x2" if "arsenal_range" in picked else "x1",
            mega_superweapons="mega_superweapons" in picked,
            super_medic_buildings="super_medic_buildings" in picked,
            no_friendly_fire="no_friendly_fire" in picked,
            instant_bridges="instant_bridges" in picked,
            money_mode="plus_50k" if "money_boost" in picked else "x1",
            sp_mode="plus_50" if "sp_boost" in picked else "x1",
            horde_size_mode="50" if "horde_half" in picked else "100",
            no_mutations="no_mutations" in picked,
            fast_evac="fast_evac" in picked,
            edge_spawns_safe="edge_spawns_safe" in picked,
            easy_badges="easy_badges" in picked,
            unlock_all_arsenal="unlock_all_arsenal" in picked,
            menu_hotkey=st.menu_hotkey,
            ui_scale=st.ui_scale,
            mini_hud=st.mini_hud,
        )
        apply_trainer_state(game_dir, new_state)
        subprocess.run(
            [
                "zenity",
                "--info",
                f"--title={GAME_TITLE}",
                "--text=Настройки мод-меню v2.0 применены!\nИзменения подхватываются игрой автоматически за 0.5 сек.\n\n"
                + _format_links_footer(),
            ],
            check=False,
        )
    except Exception as exc:
        subprocess.run(["zenity", "--error", f"--title={GAME_TITLE}", f"--text={exc}"], check=False)
        return 1
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=f"{GAME_TITLE} - мод-меню v{MOD_VERSION} для SteamOS / Linux")
    parser.add_argument("--status", action="store_true", help="Показать статус установки")
    parser.add_argument("--install", action="store_true", help="Установить мод-меню и применить параметры")
    parser.add_argument("--preset", choices=PRESETS, help="Применить готовый пресет")
    parser.add_argument("--reset", action="store_true", help="Сбросить все переключатели к обычным правилам")
    parser.add_argument("--uninstall", action="store_true", help="Удалить мод-меню и вернуть оригиналы")
    parser.add_argument("--snapshot", action="store_true", help="Создать снимок сохранений steam_cloud")
    parser.add_argument("--restore-snapshot", action="store_true", help="Восстановить последний снимок сохранений")
    parser.add_argument("--unlock-perks", action="store_true", help="Записать все 8 перков в профиль steam_cloud")
    parser.add_argument("--game-dir", help="Явный путь к папке Zombies-Arent-Real")
    parser.add_argument("--enable", action="append", choices=BOOL_FEATURES, help="Включить функцию")
    parser.add_argument("--disable", action="append", choices=BOOL_FEATURES, help="Выключить функцию")
    parser.add_argument("--arsenal-power", choices=ARSENAL_POWER_MODES, help="Режим урона и темпа арсенала")
    parser.add_argument("--arsenal-range", choices=ARSENAL_RANGE_MODES, help="Режим дальности стрельбы")
    parser.add_argument("--money-mode", choices=MONEY_MODES, help="Режим бюджета планирования")
    parser.add_argument("--sp-mode", choices=SP_MODES, help="Режим очков навыков (ОН)")
    parser.add_argument("--horde-size", choices=HORDE_SIZE_MODES, help="Размер волн орды (%%)")
    args = parser.parse_args(argv)

    script_dir = Path(os.environ.get("ZAR_SCRIPT_DIR", os.getcwd())).resolve()
    has_cli_action = bool(
        args.status
        or args.install
        or args.preset
        or args.reset
        or args.uninstall
        or args.snapshot
        or args.restore_snapshot
        or args.unlock_perks
        or args.enable
        or args.disable
        or args.arsenal_power
        or args.arsenal_range
        or args.money_mode
        or args.sp_mode
        or args.horde_size
    )

    if not has_cli_action and not args.game_dir and not os.environ.get("NEOTRAINER_NO_GUI"):
        if os.environ.get("DISPLAY") and shutil.which("zenity"):
            return run_zenity_gui(script_dir)
        args.install = True

    game_dir = detect_game_dir(args.game_dir, script_dir)
    if args.status:
        valid = game_dir is not None
        inst = is_installed(game_dir) if valid and game_dir is not None else False
        snaps = len(list_save_snapshots(game_dir)) if valid and game_dir is not None else 0
        print(f"Version: {MOD_VERSION}")
        print(f"GameVersion: {GAME_VERSION}")
        print(f"TierMode: {TIER_MODE}")
        print(f"GameDir: {game_dir if valid else 'NOT_FOUND'}")
        print(f"Installed: {'true' if inst else 'false'}")
        print(f"Snapshots: {snaps}")
        return 0 if valid else 2

    if game_dir is None:
        print(f"ОШИБКА: папка {GAME_TITLE} не найдена. Передайте --game-dir.", file=sys.stderr)
        return 2

    try:
        if args.uninstall:
            restored = uninstall_trainer(game_dir)
            print(f"Готово: мод-меню удалено, восстановлено файлов: {restored}.")
            return 0
        if args.snapshot:
            sp = create_save_snapshot(game_dir)
            print(f"Готово: создан снимок сохранений {sp}")
            return 0
        if args.restore_snapshot:
            sp, cnt = restore_latest_save_snapshot(game_dir)
            print(f"Готово: снимок восстановлен ({cnt} файлов): {sp}")
            return 0
        if args.unlock_perks:
            added = unlock_profile_perks(game_dir)
            print(f"Готово: профиль обновлён, добавлено перков: {added}.")
            return 0
        if args.reset:
            apply_trainer_state(game_dir, load_saved_state(game_dir).with_gameplay_reset())
            print("Готово: все переключатели сброшены к обычным правилам.")
            return 0

        saved = load_saved_state(game_dir)
        if args.preset:
            base = get_preset_state(args.preset, saved)
        else:
            base = saved.with_combat_reset() if args.install else saved
        raw = base.to_dict()
        for f in args.enable or ():
            raw[f] = True
        for f in args.disable or ():
            raw[f] = False
        if args.arsenal_power:
            raw["arsenal_power_mode"] = args.arsenal_power
        if args.arsenal_range:
            raw["arsenal_range_mode"] = args.arsenal_range
        if args.money_mode:
            raw["money_mode"] = args.money_mode
        if args.sp_mode:
            raw["sp_mode"] = args.sp_mode
        if args.horde_size:
            raw["horde_size_mode"] = args.horde_size
        apply_trainer_state(game_dir, TrainerState.from_dict(raw))
        print(f"Готово: мод-меню v{MOD_VERSION} установлено и применено в {game_dir}.")
        return 0
    except Exception as exc:
        print(f"ОШИБКА: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
PYEOF
