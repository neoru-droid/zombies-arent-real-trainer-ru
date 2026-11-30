"""Standalone Russian Cheat Engine 7.x table builder for Zombies Aren't Real v2.0."""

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
ZAR_GAME_VERSION = "0.45.1 (Build 26920962)"
ZAR_TABLE_VERSION = "2.0"
ZAR_CT_FILENAME = "ZombiesArentReal_RU_v2.0.CT"
ZAR_CT_ZIP_FILENAME = "ZombiesArentReal-CheatTable-RU-v2.0.zip"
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

# Anchor inside zombies-arent-real.exe static Config struct (v0.45.1, Build 26920962):
# economy.money_base at RVA +0x64FD38.
_ANCHOR_RVA = 0x64FD38


@dataclass(frozen=True)
class ZarFieldPatch:
    """Single field mutation inside the Zombies Aren't Real Config struct."""

    rva: int
    kind: str  # "f32" or "i32"
    target: float | int


def _p(rva: int, kind: str, target: float | int) -> ZarFieldPatch:
    return ZarFieldPatch(rva=rva, kind=kind, target=target)


_MONEY_PATCHES: tuple[ZarFieldPatch, ...] = (
    _p(0x64FD38, "f32", 50000.0),  # economy.money_base
    _p(0x64FD3C, "f32", 50000.0),  # economy.money_grant_max
)

_SP_PATCHES: tuple[ZarFieldPatch, ...] = (
    _p(0x64FD58, "f32", 50.0),   # skill_points.base
    _p(0x64FD5C, "f32", 10.0),   # skill_points.per_root_10k
    _p(0x64FD60, "f32", 20.0),   # skill_points.per_root_10k_commander
    _p(0x64FD64, "f32", 400.0),  # skill_points.bonus_percent
)

_WALLS_PATCHES: tuple[ZarFieldPatch, ...] = (
    _p(0x64F640, "f32", 999999.0),  # walls.hp
    _p(0x64F6E8, "f32", 0.0),       # walls.decay_per_zombie_second
    _p(0x64F6EC, "f32", 0.0),       # walls.pressure_per_zombie_second
    _p(0x64F6F8, "f32", 0.0),       # walls.passive_decay
    _p(0x64F6FC, "f32", 0.0),       # walls.build_seconds
    _p(0x64F0DC, "f32", 0.0),       # explosive_zombie.wall_damage_percent
)

_AMMO_PATCHES: tuple[ZarFieldPatch, ...] = (
    _p(0x64F1F0, "i32", -1),    # sniper.max_reloads
    _p(0x64F1F8, "f32", 0.05),  # sniper.reload_seconds
    _p(0x64F238, "f32", 0.05),  # mortar.reload_seconds
    _p(0x64F240, "i32", -1),    # mortar.max_reloads
    _p(0x64F288, "i32", 999),   # battleship.magazine
    _p(0x64F290, "f32", 0.05),  # battleship.reload_seconds
    _p(0x64F5F8, "i32", 9999),  # turret.magazine
    _p(0x64F600, "i32", -1),    # turret.max_reloads
    _p(0x64F608, "f32", 0.05),  # turret.reload_seconds
    _p(0x64FAE8, "i32", -1),    # helicopter.max_reloads
    _p(0x64FAF8, "i32", 9999),  # helicopter.magazine
    _p(0x64FB00, "f32", 0.05),  # helicopter.reload_seconds
    _p(0x64FC58, "i32", 999),   # tank.magazine
    _p(0x64FC60, "f32", 0.05),  # tank.reload_seconds
)

_ABILITY_PATCHES: tuple[ZarFieldPatch, ...] = (
    _p(0x64FC70, "f32", 0.0),  # cruise_missile.unlock_seconds
    _p(0x64FC74, "f32", 0.5),  # cruise_missile.flight_seconds
    _p(0x64FCA4, "f32", 0.0),  # ac130.unlock_seconds
    _p(0x64FCA8, "f32", 0.5),  # ac130.arrival_seconds
    _p(0x64FD0C, "f32", 0.0),  # nuke.unlock_seconds
    _p(0x64FD10, "f32", 1.0),  # nuke.delay_seconds
    _p(0x64FD30, "f32", 0.5),  # nuke.fall_seconds
)


_LUA_PRELUDE = """{$lua}
if syntaxcheck then return end
local function zar_find_bases()
  local pid = getOpenedProcessID()
  if pid == 0 then return nil end
  if _G._zar_pid == pid and _G._zar_bases and #_G._zar_bases > 0 then
    return _G._zar_bases
  end
  local exe_base = 0
  for _, m in ipairs(enumModules(pid) or {}) do
    if m.Name and string.lower(m.Name) == "zombies-arent-real.exe" then
      exe_base = m.Address
      break
    end
  end
  if exe_base == 0 then return nil end
  local bases = {}
  local seen = {}
  local function add_base(addr)
    if addr and addr > 0 and not seen[addr] then
      seen[addr] = true
      table.insert(bases, addr)
    end
  end
  add_base(exe_base + 0x64FD38)
  -- Scan both v0.45.1 badges anchor (-0x4CC to economy.money_base) and economy anchor across heap.
  local scans = {
    {"00 00 20 41 00 00 70 41 00 00 A0 41 00 00 C8 41 00 00 F0 41", -0x4CC},
    {"00 00 7A 44 00 80 BB 45 98 3A 00 00 00 00 00 00 20 4E 00 00 00 00 00 00 80 38 01 00", 0},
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
  _G._zar_pid = pid
  _G._zar_bases = bases
  _G._zar_saved = _G._zar_saved or {}
  return bases
end
local function zar_apply_group(key, items)
  local bases = zar_find_bases()
  if not bases then return end
  local saved = {}
  for _, anchor in ipairs(bases) do
    for _, p in ipairs(items) do
      local addr = anchor + p[1]
      local prev = (p[2] == 1) and (readInteger(addr) or 0) or (readFloat(addr) or 0.0)
      table.insert(saved, {addr = addr, kind = p[2], prev = prev})
      if p[2] == 1 then writeInteger(addr, p[3]) else writeFloat(addr, p[3]) end
    end
  end
  _G._zar_saved[key] = saved
end
local function zar_restore_group(key)
  local saved = _G._zar_saved and _G._zar_saved[key]
  if not saved then return end
  for _, row in ipairs(saved) do
    if row.kind == 1 then writeInteger(row.addr, row.prev) else writeFloat(row.addr, row.prev) end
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
        kind_code = 1 if patch.kind == "i32" else 0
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
    """Build the validated CheatTableSpec for Zombies Aren't Real v2.0 with 5 core entries."""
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
    """Generate and validate Zombies Aren't Real v2.0 .CT table and ZIP archive."""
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
