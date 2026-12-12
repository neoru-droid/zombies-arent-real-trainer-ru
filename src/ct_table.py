"""Standalone Russian Cheat Engine 7.x table builder for Zombies Aren't Real v2.2."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Any

from trainer_kit.ct_builder import (
    BRIDGE_ROW_RU_LOC_PREFIX,
    CheatTableEntry,
    CheatTableSpec,
    write_validated_ct_file,
    write_validated_ct_zip,
)

ZAR_GAME_TITLE = "Zombies Aren't Real"
ZAR_EXE_NAME = "zombies-arent-real.exe"
ZAR_GAME_VERSION = "0.46.6 (Build 27320262)"
ZAR_TABLE_VERSION = "2.2"
ZAR_CT_FILENAME = "ZombiesArentReal_RU_v2.2.CT"
ZAR_CT_ZIP_FILENAME = "ZombiesArentReal-CheatTable-RU-v2.2.zip"
ZAR_BOOSTY_POST_URL = "https://boosty.to/cd_tixo/posts/0ec0506b-063f-4be2-a788-40ebe320add7"
ZAR_SITE_PAGE_URL = "https://neoru-droid.github.io/games/zombies-arent-real/"
ZAR_BRIDGE_HIGHLIGHTS: tuple[str, ...] = (
    "урон/дальность x10",
    "Мега-удары",
    "Режиссёр орды",
    "8 перков и снимки сейвов",
    "без CE / Steam Deck",
)
ZAR_BRIDGE_TITLE = f"{BRIDGE_ROW_RU_LOC_PREFIX}{', '.join(ZAR_BRIDGE_HIGHLIGHTS)})"

# Compiler RTTI (.odinti) reference RVA inside zombies-arent-real.exe v0.46.6 (Build 27320262):
# economy.money_base at .rdata RVA 0x6C82B8 (struct offset 0x1068).
# Used ONLY at build time to compute relative deltas; runtime Lua scans writable memory via AOB
# and validates invariant neighbor fields (no hardcoded exe_base+RVA writes).
_ANCHOR_RVA = 0x6C82B8


@dataclass(frozen=True)
class ZarFieldPatch:
    """Single field mutation inside the Zombies Aren't Real Config struct."""

    rva: int
    kind: str  # "f32" or "i64"
    target: float | int


def _p(rva: int, kind: str, target: float | int) -> ZarFieldPatch:
    return ZarFieldPatch(rva=rva, kind=kind, target=target)


_MONEY_PATCHES: tuple[ZarFieldPatch, ...] = (
    _p(0x6C82B8, "f32", 50000.0),  # money_base (+0x0)
    _p(0x6C82BC, "f32", 50000.0),  # money_grant_max (+0x4)
)

_SP_PATCHES: tuple[ZarFieldPatch, ...] = (
    _p(0x6C82D8, "f32", 50.0),   # sp_base (+0x20)
    _p(0x6C82DC, "f32", 10.0),   # sp_per_root_10k (+0x24)
    _p(0x6C82E0, "f32", 20.0),   # sp_per_root_10k_commander (+0x28)
    _p(0x6C82F0, "f32", 400.0),  # sp_bonus_percent (+0x38)
)

_WALLS_PATCHES: tuple[ZarFieldPatch, ...] = (
    _p(0x6C7A60, "f32", 999999.0),  # barricade_hp (-0x858)
    _p(0x6C7B08, "f32", 0.0),       # barricade_decay_per_zombie_second (-0x7B0)
    _p(0x6C7B0C, "f32", 0.0),       # barricade_pressure_per_zombie_second (-0x7AC)
    _p(0x6C7B18, "f32", 0.0),       # barricade_passive_decay (-0x7A0)
    _p(0x6C7B28, "f32", 0.0),       # barricade_build_seconds (-0x790)
    _p(0x6C74E0, "f32", 0.0),       # explosive_wall_percent (-0xDD8)
)

_AMMO_PATCHES: tuple[ZarFieldPatch, ...] = (
    _p(0x6C75F8, "i64", -1),    # sniper_max_reloads (-0xCC0)
    _p(0x6C7600, "f32", 0.05),  # sniper_reload_seconds (-0xCB8)
    _p(0x6C7640, "f32", 0.05),  # mortar_reload_seconds (-0xC78)
    _p(0x6C7648, "i64", -1),    # mortar_max_reloads (-0xC70)
    _p(0x6C7690, "i64", 999),   # battleship_magazine (-0xC28)
    _p(0x6C7698, "f32", 0.05),  # battleship_reload_seconds (-0xC20)
    _p(0x6C7A18, "i64", 9999),  # nest_magazine / turret (-0x8A0)
    _p(0x6C7A20, "i64", -1),    # nest_max_reloads / turret (-0x898)
    _p(0x6C7A28, "f32", 0.05),  # nest_reload_seconds / turret (-0x890)
    _p(0x6C7F18, "i64", -1),    # heli_max_reloads (-0x3A0)
    _p(0x6C7F28, "i64", 9999),  # heli_magazine (-0x390)
    _p(0x6C7F30, "f32", 0.05),  # heli_reload_seconds (-0x388)
    _p(0x6C81D8, "i64", 999),   # tank_magazine (-0xE0)
    _p(0x6C81E0, "f32", 0.05),  # tank_reload_seconds (-0xD8)
)

_ABILITY_PATCHES: tuple[ZarFieldPatch, ...] = (
    _p(0x6C81F0, "f32", 0.0),  # missile_unlock_seconds (-0xC8)
    _p(0x6C81F4, "f32", 0.5),  # missile_flight_seconds (-0xC4)
    _p(0x6C8224, "f32", 0.0),  # ac130_unlock_seconds (-0x94)
    _p(0x6C8228, "f32", 0.5),  # ac130_arrival_seconds (-0x90)
    _p(0x6C828C, "f32", 0.0),  # nuke_unlock_seconds (-0x2C)
    _p(0x6C8290, "f32", 1.0),  # nuke_delay_seconds (-0x28)
    _p(0x6C82B0, "f32", 0.5),  # nuke_fall_seconds (-0x8)
)


_LUA_PRELUDE = """{$lua}
if syntaxcheck then return end
local function zar_is_valid_config(anchor)
  if not anchor or anchor <= 0x10000 then return false end
  local nuke_h = readFloat(anchor - 4)
  local tank_spd = readFloat(anchor - 280)
  local tank_hp = readFloat(anchor - 276)
  if not nuke_h or not tank_spd or not tank_hp then return false end
  return math.abs(nuke_h - 1500.0) < 1.0
    and math.abs(tank_spd - 30.0) < 1.0
    and math.abs(tank_hp - 250.0) < 1.0
end
local function zar_find_bases()
  local pid = getOpenedProcessID()
  if pid == 0 then return nil end
  if _G._zar_pid == pid and _G._zar_bases and #_G._zar_bases > 0 then
    return _G._zar_bases
  end
  local bases = {}
  local seen = {}
  local function add_base(addr)
    if addr and not seen[addr] and zar_is_valid_config(addr) then
      seen[addr] = true
      table.insert(bases, addr)
    end
  end
  -- Scan writable memory using immutable Config fields (never overwritten by cheats):
  -- 1) money_half_civilians(15000) + shift_start(20000) + shift_end(80000) at anchor + 8
  -- 2) tank speed(30) + hp(250) + turn(1.8) + accel(40) + seek(400) + range(220) at anchor - 280
  local scans = {
    {"98 3A 00 00 00 00 00 00 20 4E 00 00 00 00 00 00 80 38 01 00 00 00 00 00", -8},
    {"00 00 F0 41 00 00 7A 43 66 66 E6 3F 00 00 20 42 00 00 C8 43 00 00 5C 43", 280},
  }
  for _, sc in ipairs(scans) do
    local ms = createMemScan()
    ms.OnlyOneResult = false
    ms.firstScan(soExactValue, vtByteArray, rtRounded, sc[1], "", "10000", "7fffffffffff", "+W", fsmAligned, "4", true, false, false, false)
    ms.waitTillDone()
    local fl = createFoundList(ms)
    fl.initialize()
    for i = 0, (fl.Count or 0) - 1 do
      local hit = tonumber(fl.Address[i], 16)
      if hit then add_base(hit + sc[2]) end
    end
    fl.destroy()
    ms.destroy()
  end
  if #bases == 0 then
    error("Zombies Aren't Real Config v0.46.6 not found in writable memory; attach to zombies-arent-real.exe")
  end
  _G._zar_pid = pid
  _G._zar_bases = bases
  _G._zar_saved = _G._zar_saved or {}
  return bases
end
local function zar_apply_group(key, items)
  local bases = zar_find_bases()
  if not bases or #bases == 0 then
    error("Zombies Aren't Real process not attached or Config not found")
  end
  local saved = {}
  for _, anchor in ipairs(bases) do
    for _, p in ipairs(items) do
      local addr = anchor + p[1]
      local prev = (p[2] == 1) and (readQword(addr) or 0) or (readFloat(addr) or 0.0)
      table.insert(saved, {addr = addr, kind = p[2], prev = prev})
      if p[2] == 1 then writeQword(addr, p[3]) else writeFloat(addr, p[3]) end
    end
  end
  _G._zar_saved[key] = saved
end
local function zar_restore_group(key)
  local saved = _G._zar_saved and _G._zar_saved[key]
  if not saved then return end
  for _, row in ipairs(saved) do
    if row.kind == 1 then writeQword(row.addr, row.prev) else writeFloat(row.addr, row.prev) end
  end
  _G._zar_saved[key] = nil
end
_G._zar_apply = zar_apply_group
_G._zar_restore = zar_restore_group
"""


def _patches_to_lua(patches: tuple[ZarFieldPatch, ...]) -> str:
    rows = []
    for patch in patches:
        delta = patch.rva - _ANCHOR_RVA
        kind_code = 1 if patch.kind == "i64" else 0
        val_txt = str(int(patch.target)) if kind_code == 1 else f"{float(patch.target):.4f}"
        rows.append(f"  {{{delta}, {kind_code}, {val_txt}}}")
    return "{\n" + ",\n".join(rows) + "\n}"


def _build_entry(
    key: str,
    description: str,
    hotkey: tuple[int, ...],
    patches: tuple[ZarFieldPatch, ...],
) -> CheatTableEntry:
    script = (
        "[ENABLE]\n"
        + _LUA_PRELUDE.rstrip()
        + f'\n_G._zar_apply("{key}", {_patches_to_lua(patches)})\n'
        + "[DISABLE]\n"
        + "{$lua}\nif syntaxcheck then return end\n"
        + f'if _G._zar_restore then _G._zar_restore("{key}") end\n'
    )
    return CheatTableEntry(description=description, script=script, hotkey_keys=hotkey)


def build_zar_ct_spec(boosty_post_url: str = ZAR_BOOSTY_POST_URL) -> CheatTableSpec:
    """Build the validated CheatTableSpec for Zombies Aren't Real v2.2 with 5 core entries."""
    entries = (
        _build_entry("money", "Бюджет этапа 50 000$ [Ctrl+Num1]", (17, 97), _MONEY_PATCHES),
        _build_entry("sp", "+50 очков навыков за этап [Ctrl+Num2]", (17, 98), _SP_PATCHES),
        _build_entry("walls", "Неуязвимые стены и защита от взрывов [Ctrl+Num3]", (17, 99), _WALLS_PATCHES),
        _build_entry("ammo", "Бесконечный боезапас и перезарядка 0.05с [Ctrl+Num4]", (17, 100), _AMMO_PATCHES),
        _build_entry("abilities", "Быстрые боевые способности (прилёт 0.5с) [Ctrl+Num5]", (17, 101), _ABILITY_PATCHES),
    )
    return CheatTableSpec(
        game_title=ZAR_GAME_TITLE,
        process_names=(ZAR_EXE_NAME,),
        game_version=ZAR_GAME_VERSION,
        boosty_post_url=boosty_post_url,
        features_summary=tuple(e.description for e in entries),
        entries=entries,
        table_version=ZAR_TABLE_VERSION,
        site_page_url=ZAR_SITE_PAGE_URL,
        bridge_highlights=ZAR_BRIDGE_HIGHLIGHTS,
        include_ru_loc_in_bridge=True,
    )


def build_zar_ct_outputs(dist_dir: Path, public_repo_dir: Path | None = None) -> dict[str, Any]:
    """Generate and validate Zombies Aren't Real v2.2 .CT table and ZIP archive."""
    spec = build_zar_ct_spec()
    ct_path = dist_dir / ZAR_CT_FILENAME
    zip_path = dist_dir / ZAR_CT_ZIP_FILENAME
    write_validated_ct_file(spec, ct_path)
    write_validated_ct_zip(spec, zip_path, ZAR_CT_FILENAME)
    if public_repo_dir is not None:
        write_validated_ct_zip(spec, public_repo_dir / ZAR_CT_ZIP_FILENAME, ZAR_CT_FILENAME)
    return {
        "ct_path": str(ct_path),
        "zip_path": str(zip_path),
        "ct_size": ct_path.stat().st_size,
        "zip_size": zip_path.stat().st_size,
        "bridge_title": ZAR_BRIDGE_TITLE,
    }
