# Zombies Aren't Real - Tactical Defense Terminal Mod-Menu v2.0 (neoru-droid)
param([Parameter(ValueFromRemainingArguments=$true)][string[]]$CliArgs)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$ModVersion = '2.0'
$GameVersion = '0.45.1 (Build 26920962)'
$TierMode = 'free_full'
$TargetAppId = 5185890
$GameTitle = "Zombies Aren't Real"
$DefaultGameFolderName = 'Zombies-Arent-Real'
$AltGameFolderName = "Zombies Aren't Real"
$GameExeName = 'zombies-arent-real.exe'
$GameProcessName = 'zombies-arent-real'

$SiteUrl = 'https://neoru-droid.github.io/games/zombies-arent-real/'
$SiteOverlayUrl = 'https://neoru-droid.github.io/games/zombies-arent-real/?utm_source=overlay&utm_campaign=zombies-arent-real'
$BoostyUrl = 'https://boosty.to/cd_tixo/posts/0ec0506b-063f-4be2-a788-40ebe320add7'
$GithubUrl = 'https://github.com/neoru-droid/zombies-arent-real-trainer-ru'
$TelegramUrl = 'https://t.me/neoru_droid'

$BackupDirName = 'trainer_backup_orig'
$ManifestName = 'backup_manifest.json'
$SettingsFileName = 'neotrainer_settings.json'
$SnapshotsDirName = 'save_snapshots'
$SnapshotManifestName = 'snapshot_manifest.json'
$CloudDirName = 'steam_cloud'
$CloudUnlocksRel = 'steam_cloud/unlocks.ini'
$CloudUnlocksBakFile = 'steam_cloud_unlocks.ini'
$QaCmdFileName = 'neoru_qa_cmd.txt'
$ModdedHeaderPrefix = '# [NEOTRAINER_MODDED_FILE '
$ModdedHeader = '# [NEOTRAINER_MODDED_FILE v2.0]'

$ArsenalPowerModes = @('x1', 'x2', 'x5', 'x10')
$ArsenalRangeModes = @('x1', 'x1.5', 'x2', 'max')
$MoneyModes = @('x1', 'x2', 'x5', 'plus_50k')
$SpModes = @('x1', 'x2', 'x5', 'plus_50')
$HordeSizeModes = @('25', '50', '100', '200')
$MenuHotkeys = @('F1', 'F2', 'Insert', 'Home')
$UiScales = @(85, 100, 120)
$Presets = @('comfort', 'godmode', 'sandbox', 'vanilla')

$BoolFeatures = @(
    'invulnerable_walls',
    'infinite_ammo',
    'fast_abilities',
    'weak_horde',
    'slow_horde',
    'free_defense',
    'mega_superweapons',
    'super_medic_buildings',
    'no_friendly_fire',
    'instant_bridges',
    'no_mutations',
    'fast_evac',
    'edge_spawns_safe',
    'easy_badges',
    'unlock_all_arsenal'
)

$ProfilePerkLines = @(
    'unlock = perk Extra_Zones',
    'unlock = perk Quick_Deploy',
    'unlock = perk Weak_Bridges',
    'unlock = perk Hot_Fire',
    'unlock = perk Fall_Gas',
    'unlock = perk Blast_Gas',
    'unlock = perk Officer_Blast',
    'unlock = perk Flammable_Gas'
)

$SaveSnapshotDirs = @('plans', 'progress')
$SaveSnapshotFiles = @('unlocks.ini', 'settings.ini')

$AmmoSections = @(
    'garrison', 'sniper', 'mortar', 'howitzer', 'mlrs', 'turret',
    'railgun', 'battleship', 'helicopter', 'apc', 'tank'
)
$TimedAbilitySections = @(
    'paratroopers', 'airstrike', 'fire_bomb', 'cluster_bomb', 'ac130',
    'gas_bomb', 'helicopter', 'apc', 'bus', 'medevac', 'bulldozer', 'tank', 'cure'
)
$InstantAbilitySections = @(
    'call_to_arms', 'rally', 'demolition', 'seek_destroy'
)
$CostWithIncreaseSections = @(
    'sniper', 'mortar', 'gas_mortar', 'fire_mortar', 'howitzer', 'mlrs',
    'turret', 'railgun', 'mine', 'c4', 'chemical_mine', 'napalm_drum', 'battleship'
)
$PaintCostSections = @('spike_strip', 'oil_slick')

$ArsenalPowerBase = [ordered]@{
    garrison   = @(5.0,  'fire_cooldown', 0.05, 0.008)
    sniper     = @(80.0, 'fire_cooldown', 0.40, 0.0)
    mortar     = @(10.0, 'fire_cooldown', 12.0, 0.0)
    howitzer   = @(50.0, 'fire_cooldown', 15.0, 0.0)
    mlrs       = @(10.0, 'fire_cooldown', 0.25, 0.0)
    turret     = @(4.0,  'fire_cooldown', 0.01, 0.007)
    railgun    = @(10.0, 'fire_cooldown', 1.0,  0.0)
    battleship = @(10.0, 'fire_cooldown', 0.5,  0.0)
    tank       = @(60.0, 'fire_cooldown', 2.0,  0.0)
    helicopter = @(10.0, 'fire_rate',     50.0, 0.0)
    apc        = @(10.0, 'fire_cooldown', 0.15, 0.0)
}

$ArsenalRangeBase = [ordered]@{
    garrison   = [ordered]@{ range_base = 30.0; range_per_meter = 2.625; range_max = 262.5 }
    sniper     = [ordered]@{ range = 400.0 }
    mortar     = [ordered]@{ range = 600.0 }
    howitzer   = [ordered]@{ range = 6500.0 }
    mlrs       = [ordered]@{ range = 900.0 }
    turret     = [ordered]@{ range = 75.0 }
    railgun    = [ordered]@{ range = 420.0 }
    battleship = [ordered]@{ range = 1400.0 }
    tank       = [ordered]@{ range = 220.0; seek_radius = 400.0 }
    helicopter = [ordered]@{ leash_radius = 560.0 }
    apc        = [ordered]@{ range = 160.0; seek_radius = 400.0 }
}

$InvCulture = [System.Globalization.CultureInfo]::InvariantCulture

function Format-IniNumber([double]$Value) {
    $rounded = [System.Math]::Round($Value, 4)
    $txt = $rounded.ToString('0.0###', $InvCulture)
    return $txt
}

function Get-Sha256Bytes([byte[]]$Data) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash($Data))).Replace('-', '').ToLowerInvariant() }
    finally { $sha.Dispose() }
}

function Write-FileBytesAtomic([string]$TargetPath, [byte[]]$Data) {
    $dir = [System.IO.Path]::GetDirectoryName($TargetPath)
    if (-not [string]::IsNullOrWhiteSpace($dir) -and (-not [System.IO.Directory]::Exists($dir))) {
        [void][System.IO.Directory]::CreateDirectory($dir)
    }
    $name = [System.IO.Path]::GetFileName($TargetPath)
    $parent = if ([string]::IsNullOrWhiteSpace($dir)) { '.' } else { $dir }
    $tmpPath = [System.IO.Path]::Combine($parent, ".$name.zar_tmp")
    try {
        [System.IO.File]::WriteAllBytes($tmpPath, $Data)
        if ([System.IO.File]::Exists($TargetPath)) {
            $bakSwap = "$tmpPath.bak"
            if ([System.IO.File]::Exists($bakSwap)) { [System.IO.File]::Delete($bakSwap) }
            try {
                [System.IO.File]::Replace($tmpPath, $TargetPath, $bakSwap, $true)
            } finally {
                if ([System.IO.File]::Exists($bakSwap)) { try { [System.IO.File]::Delete($bakSwap) } catch {} }
            }
        } else {
            [System.IO.File]::Move($tmpPath, $TargetPath)
        }
    } catch {
        [System.IO.File]::Copy($tmpPath, $TargetPath, $true)
        if ([System.IO.File]::Exists($tmpPath)) { [System.IO.File]::Delete($tmpPath) }
    } finally {
        if ([System.IO.File]::Exists($tmpPath)) { try { [System.IO.File]::Delete($tmpPath) } catch {} }
    }
    if ((Get-Sha256Bytes ([System.IO.File]::ReadAllBytes($TargetPath))) -ne (Get-Sha256Bytes $Data)) {
        throw "Ошибка проверки SHA-256 после записи файла: $TargetPath"
    }
}

function Test-ValidGameDir([string]$Dir) {
    if ([string]::IsNullOrWhiteSpace($Dir)) { return $false }
    try {
        $clean = $Dir.Trim().Trim('"')
        if (-not [System.IO.Directory]::Exists($clean)) { return $false }
        foreach ($rel in @('balance.ini', 'unlocks.ini')) {
            if (-not [System.IO.File]::Exists([System.IO.Path]::Combine($clean, $rel))) { return $false }
        }
        return $true
    } catch {
        return $false
    }
}

function Get-SteamLibrariesFromVdf([string]$VdfPath) {
    $result = New-Object System.Collections.Generic.List[string]
    if ([string]::IsNullOrWhiteSpace($VdfPath) -or (-not [System.IO.File]::Exists($VdfPath))) {
        return $result
    }
    try {
        $text = [System.IO.File]::ReadAllText($VdfPath, [System.Text.Encoding]::UTF8)
        foreach ($m in [regex]::Matches($text, '"path"\s+"([^"]+)"')) {
            $lp = $m.Groups[1].Value.Replace('\\', '\').Trim()
            if ([string]::IsNullOrWhiteSpace($lp)) { continue }
            try {
                if ([System.IO.Directory]::Exists($lp)) {
                    $result.Add($lp)
                }
            } catch {}
        }
    } catch {}
    return ,$result
}

function Find-GameDir([string]$Explicit) {
    if (-not [string]::IsNullOrWhiteSpace($Explicit)) {
        $clean = $Explicit.Trim().Trim('"')
        try {
            if ([System.IO.File]::Exists($clean)) {
                $clean = [System.IO.Path]::GetDirectoryName($clean)
            }
            if (Test-ValidGameDir $clean) { return [System.IO.Path]::GetFullPath($clean) }
        } catch {}
        return ''
    }
    if (Test-ValidGameDir $PSScriptRoot) { return [System.IO.Path]::GetFullPath($PSScriptRoot) }

    $steamRoots = New-Object System.Collections.Generic.List[string]
    $overrideSteamRoot = $env:ZAR_STEAM_ROOT
    if (-not [string]::IsNullOrWhiteSpace($overrideSteamRoot)) {
        try {
            if ([System.IO.Directory]::Exists($overrideSteamRoot)) { $steamRoots.Add($overrideSteamRoot) }
        } catch {}
    } else {
        $regLocations = @(
            @('HKEY_CURRENT_USER\Software\Valve\Steam', 'SteamPath'),
            @('HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Valve\Steam', 'InstallPath'),
            @('HKEY_LOCAL_MACHINE\SOFTWARE\Valve\Steam', 'InstallPath')
        )
        foreach ($pair in $regLocations) {
            try {
                $val = [Microsoft.Win32.Registry]::GetValue($pair[0], $pair[1], $null)
                if ($val -is [string] -and (-not [string]::IsNullOrWhiteSpace($val))) {
                    $norm = $val.Replace('/', '\').TrimEnd('\')
                    if ([System.IO.Directory]::Exists($norm)) { $steamRoots.Add($norm) }
                }
            } catch {}
        }
        try {
            $pf86 = [Environment]::GetFolderPath([Environment+SpecialFolder]::ProgramFilesX86)
            if (-not [string]::IsNullOrWhiteSpace($pf86)) {
                $defSteam = [System.IO.Path]::Combine($pf86, 'Steam')
                if ([System.IO.Directory]::Exists($defSteam)) { $steamRoots.Add($defSteam) }
            }
        } catch {}
    }

    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $libs = New-Object System.Collections.Generic.List[string]
    foreach ($sr in $steamRoots) {
        if ($seen.Add($sr)) { $libs.Add($sr) }
        $vdf = [System.IO.Path]::Combine([System.IO.Path]::Combine($sr, 'steamapps'), 'libraryfolders.vdf')
        foreach ($lp in (Get-SteamLibrariesFromVdf $vdf)) {
            if ($seen.Add($lp)) { $libs.Add($lp) }
        }
    }

    if ([string]::IsNullOrWhiteSpace($overrideSteamRoot)) {
        foreach ($drv in @('C:\', 'D:\', 'E:\', 'F:\', 'G:\', 'H:\')) {
            try {
                $sl = [System.IO.Path]::Combine($drv, 'SteamLibrary')
                if ([System.IO.Directory]::Exists($sl) -and $seen.Add($sl)) { $libs.Add($sl) }
            } catch {}
        }
    }

    foreach ($lib in $libs) {
        $sa = [System.IO.Path]::Combine($lib, 'steamapps')
        $acf = [System.IO.Path]::Combine($sa, "appmanifest_$TargetAppId.acf")
        if ([System.IO.File]::Exists($acf)) {
            try {
                $am = [regex]::Match([System.IO.File]::ReadAllText($acf, [System.Text.Encoding]::UTF8), '"installdir"\s+"([^"]+)"')
                if ($am.Success) {
                    $cand = [System.IO.Path]::Combine([System.IO.Path]::Combine($sa, 'common'), $am.Groups[1].Value)
                    if (Test-ValidGameDir $cand) { return [System.IO.Path]::GetFullPath($cand) }
                }
            } catch {}
        }
        foreach ($fn in @($DefaultGameFolderName, $AltGameFolderName)) {
            $cand = [System.IO.Path]::Combine([System.IO.Path]::Combine($sa, 'common'), $fn)
            if (Test-ValidGameDir $cand) { return [System.IO.Path]::GetFullPath($cand) }
        }
    }
    return ''
}

function New-DefaultState {
    return [ordered]@{
        invulnerable_walls    = $false
        infinite_ammo         = $false
        fast_abilities        = $false
        weak_horde            = $false
        slow_horde            = $false
        free_defense          = $false
        arsenal_power_mode    = 'x1'
        arsenal_range_mode    = 'x1'
        mega_superweapons     = $false
        super_medic_buildings = $false
        no_friendly_fire      = $false
        instant_bridges       = $false
        money_mode            = 'x1'
        sp_mode               = 'x1'
        horde_size_mode       = '100'
        no_mutations          = $false
        fast_evac             = $false
        edge_spawns_safe      = $false
        easy_badges           = $false
        unlock_all_arsenal    = $false
        menu_hotkey           = 'F1'
        ui_scale              = 100
        mini_hud              = $true
    }
}

function Copy-UiSettings([System.Collections.IDictionary]$Target, [System.Collections.IDictionary]$Source) {
    if ($null -eq $Source) { return }
    if ($Source['menu_hotkey'] -in $MenuHotkeys) { $Target['menu_hotkey'] = [string]$Source['menu_hotkey'] }
    $sc = [int]$Source['ui_scale']
    if ($sc -in $UiScales) { $Target['ui_scale'] = $sc }
    if ($null -ne $Source['mini_hud']) { $Target['mini_hud'] = [bool]$Source['mini_hud'] }
}

function Get-PresetState([string]$PresetName, [System.Collections.IDictionary]$BaseUi) {
    $norm = if ([string]::IsNullOrWhiteSpace($PresetName)) { 'comfort' } else { $PresetName.Trim().ToLowerInvariant() }
    $st = New-DefaultState
    Copy-UiSettings $st $BaseUi
    switch ($norm) {
        'comfort' {
            $st['invulnerable_walls'] = $true
            $st['infinite_ammo']      = $true
            $st['fast_abilities']     = $true
            $st['free_defense']       = $true
            $st['arsenal_power_mode'] = 'x2'
            $st['arsenal_range_mode'] = 'x1.5'
            $st['no_friendly_fire']   = $true
            $st['money_mode']         = 'x5'
            $st['sp_mode']            = 'x5'
            $st['fast_evac']          = $true
            $st['easy_badges']        = $true
            $st['unlock_all_arsenal'] = $true
        }
        'godmode' {
            $st['invulnerable_walls']    = $true
            $st['infinite_ammo']         = $true
            $st['fast_abilities']        = $true
            $st['weak_horde']            = $true
            $st['slow_horde']            = $true
            $st['free_defense']          = $true
            $st['arsenal_power_mode']    = 'x10'
            $st['arsenal_range_mode']    = 'max'
            $st['mega_superweapons']     = $true
            $st['super_medic_buildings'] = $true
            $st['no_friendly_fire']      = $true
            $st['instant_bridges']       = $true
            $st['money_mode']            = 'plus_50k'
            $st['sp_mode']               = 'plus_50'
            $st['horde_size_mode']       = '50'
            $st['no_mutations']          = $true
            $st['fast_evac']             = $true
            $st['edge_spawns_safe']      = $true
            $st['easy_badges']           = $true
            $st['unlock_all_arsenal']    = $true
        }
        'sandbox' {
            $st['infinite_ammo']         = $true
            $st['free_defense']          = $true
            $st['arsenal_power_mode']    = 'x5'
            $st['arsenal_range_mode']    = 'x2'
            $st['mega_superweapons']     = $true
            $st['super_medic_buildings'] = $true
            $st['no_friendly_fire']      = $true
            $st['money_mode']            = 'plus_50k'
            $st['sp_mode']               = 'plus_50'
            $st['unlock_all_arsenal']    = $true
        }
        'vanilla' {
            return $st
        }
        default {
            throw "Неизвестный пресет: $PresetName. Доступны: comfort, godmode, sandbox, vanilla."
        }
    }
    return $st
}

function Get-ActiveFeatureCount([System.Collections.IDictionary]$St) {
    $count = 0
    foreach ($k in $BoolFeatures) {
        if ([bool]$St[$k]) { $count++ }
    }
    if ([string]$St['arsenal_power_mode'] -ne 'x1') { $count++ }
    if ([string]$St['arsenal_range_mode'] -ne 'x1') { $count++ }
    if ([string]$St['money_mode'] -ne 'x1') { $count++ }
    if ([string]$St['sp_mode'] -ne 'x1') { $count++ }
    if ([string]$St['horde_size_mode'] -ne '100') { $count++ }
    return $count
}

function Test-TrainerInstalled([string]$GameDir) {
    if (-not (Test-ValidGameDir $GameDir)) { return $false }
    $mf = [System.IO.Path]::Combine([System.IO.Path]::Combine($GameDir, $BackupDirName), $ManifestName)
    return [System.IO.File]::Exists($mf)
}

function Load-SavedState([string]$GameDir) {
    $st = New-DefaultState
    if ([string]::IsNullOrWhiteSpace($GameDir)) { return $st }
    $p = [System.IO.Path]::Combine($GameDir, $SettingsFileName)
    if ([System.IO.File]::Exists($p)) {
        try {
            $raw = ConvertFrom-Json ([System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8))
            foreach ($k in $BoolFeatures) {
                if ($null -ne $raw.$k) { $st[$k] = [bool]$raw.$k }
            }
            if ($raw.arsenal_power_mode -in $ArsenalPowerModes) { $st['arsenal_power_mode'] = [string]$raw.arsenal_power_mode }
            if ($raw.arsenal_range_mode -in $ArsenalRangeModes) { $st['arsenal_range_mode'] = [string]$raw.arsenal_range_mode }
            if ($raw.money_mode -in $MoneyModes) { $st['money_mode'] = [string]$raw.money_mode }
            if ($raw.sp_mode -in $SpModes) { $st['sp_mode'] = [string]$raw.sp_mode }
            if ($raw.horde_size_mode -in $HordeSizeModes) { $st['horde_size_mode'] = [string]$raw.horde_size_mode }
            if ($raw.menu_hotkey -in $MenuHotkeys) { $st['menu_hotkey'] = [string]$raw.menu_hotkey }
            if ($null -ne $raw.ui_scale) {
                $sc = [int]$raw.ui_scale
                if ($sc -in $UiScales) { $st['ui_scale'] = $sc }
            }
            if ($null -ne $raw.mini_hud) { $st['mini_hud'] = [bool]$raw.mini_hud }
        } catch {}
    }
    return $st
}

function Set-IniKey([System.Collections.Specialized.OrderedDictionary]$Map, [string]$Section, [string]$Key, [string]$Value) {
    if (-not $Map.Contains($Section)) {
        $Map[$Section] = [ordered]@{}
    }
    $Map[$Section][$Key] = $Value
}

function Set-IniMany([System.Collections.Specialized.OrderedDictionary]$Map, [string[]]$Sections, [string]$Key, [string]$Value) {
    foreach ($sec in $Sections) {
        Set-IniKey $Map $sec $Key $Value
    }
}

function Build-BalanceOverrides([System.Collections.IDictionary]$St) {
    $ov = [ordered]@{}
    if ($St['invulnerable_walls']) {
        Set-IniKey $ov 'walls' 'decay_per_zombie_second' '0.0'
        Set-IniKey $ov 'walls' 'pressure_per_zombie_second' '0.0'
        Set-IniKey $ov 'walls' 'passive_decay' '0.0'
        Set-IniKey $ov 'walls' 'hp' '999999.0'
        Set-IniKey $ov 'walls' 'build_seconds' '0.0'
        Set-IniKey $ov 'walls' 'max_standalone_length' '0.0'
        Set-IniKey $ov 'explosive_zombie' 'wall_damage_percent' '0.0'
    }
    if ($St['infinite_ammo']) {
        Set-IniMany $ov $AmmoSections 'max_reloads' '-1'
        Set-IniMany $ov $AmmoSections 'reload_seconds' '0.05'
    }
    if ($St['fast_abilities']) {
        Set-IniKey $ov 'aircraft' 'flyin_seconds' '0.5'
        Set-IniMany $ov $TimedAbilitySections 'cooldown_seconds' '3'
        Set-IniMany $ov $TimedAbilitySections 'unlock_seconds' '0.0'
        Set-IniMany $ov $TimedAbilitySections 'arrival_seconds' '0.5'
        Set-IniMany $ov $InstantAbilitySections 'cooldown_seconds' '3'
        Set-IniMany $ov $InstantAbilitySections 'unlock_seconds' '0.0'
        Set-IniMany $ov $InstantAbilitySections 'arrival_seconds' '0.0'
        Set-IniKey $ov 'cruise_missile' 'cooldown_seconds' '3'
        Set-IniKey $ov 'cruise_missile' 'unlock_seconds' '0.0'
        Set-IniKey $ov 'cruise_missile' 'flight_seconds' '0.5'
        Set-IniKey $ov 'nuke' 'cooldown_seconds' '3'
        Set-IniKey $ov 'nuke' 'unlock_seconds' '0.0'
        Set-IniKey $ov 'nuke' 'delay_seconds' '1.0'
    }
    if ($St['weak_horde']) {
        Set-IniKey $ov 'zombie' 'hp' '0.1'
        Set-IniKey $ov 'zombie' 'hp_growth_per_minute' '0.0'
        Set-IniKey $ov 'zombie' 'hp_max' '0.1'
        Set-IniKey $ov 'zombie' 'mutated_hp_multiplier' '1.0'
        Set-IniKey $ov 'shielded_zombie' 'shield' '0.0'
        Set-IniKey $ov 'giant_zombie' 'hp_multiplier' '1.0'
    }
    if ($St['slow_horde']) {
        Set-IniKey $ov 'zombie' 'speed' '7.8'
        Set-IniKey $ov 'zombie' 'speed_jitter' '3.6'
        Set-IniKey $ov 'swimmer_zombie' 'water_slow' '0.7'
    }
    if ($St['free_defense']) {
        Set-IniKey $ov 'safe_zone' 'start_fee' '0.0'
        Set-IniKey $ov 'safe_zone' 'land_cost' '0.0'
        Set-IniKey $ov 'safe_zone' 'free_zones' '99'
        Set-IniKey $ov 'safe_zone' 'max_land_percent' '100.0'
        Set-IniKey $ov 'safe_zone' 'max_land_percent_large' '100.0'
        Set-IniKey $ov 'walls' 'cost' '0.0'
        Set-IniKey $ov 'walls' 'start_fee' '0.0'
        Set-IniKey $ov 'walls' 'upgrade_cost_multiplier' '0.0'
        Set-IniKey $ov 'gate' 'cost' '0.0'
        Set-IniKey $ov 'evac' 'corridor_start_fee' '0.0'
        Set-IniKey $ov 'evac' 'corridor_area_cost' '0.0'
        Set-IniKey $ov 'evac' 'hold_cost' '0.0'
        Set-IniKey $ov 'garrison' 'cost_base' '0.0'
        Set-IniKey $ov 'garrison' 'cost_per_meter' '0.0'
        Set-IniKey $ov 'garrison' 'cost_max' '0.0'
        Set-IniKey $ov 'garrison' 'cost_increase' '0'
        Set-IniKey $ov 'garrison' 'level_price_percent' '0'
        Set-IniMany $ov $CostWithIncreaseSections 'cost' '0.0'
        Set-IniMany $ov $CostWithIncreaseSections 'cost_increase' '0'
        Set-IniMany $ov $PaintCostSections 'cost' '0.0'
    }
    $powerMode = [string]$St['arsenal_power_mode']
    if ($powerMode -eq 'x2' -or $powerMode -eq 'x5' -or $powerMode -eq 'x10') {
        $pMult = if ($powerMode -eq 'x2') { 2.0 } elseif ($powerMode -eq 'x5') { 5.0 } else { 10.0 }
        $rMult = [System.Math]::Min($pMult, 4.0)
        foreach ($sec in $ArsenalPowerBase.Keys) {
            $spec = $ArsenalPowerBase[$sec]
            $dmgVal = ([double]$spec[0]) * $pMult
            $rateKey = [string]$spec[1]
            $baseRate = [double]$spec[2]
            $floorVal = [double]$spec[3]
            $rateVal = if ($rateKey -eq 'fire_rate') { $baseRate * $rMult } else { [System.Math]::Max($baseRate / $rMult, $floorVal) }
            Set-IniKey $ov $sec 'damage' (Format-IniNumber $dmgVal)
            Set-IniKey $ov $sec $rateKey (Format-IniNumber $rateVal)
        }
    }
    $rangeMode = [string]$St['arsenal_range_mode']
    if ($rangeMode -eq 'x1.5' -or $rangeMode -eq 'x2' -or $rangeMode -eq 'max') {
        $rgMult = if ($rangeMode -eq 'x1.5') { 1.5 } elseif ($rangeMode -eq 'x2') { 2.0 } else { 4.0 }
        foreach ($sec in $ArsenalRangeBase.Keys) {
            $secMap = $ArsenalRangeBase[$sec]
            foreach ($rk in $secMap.Keys) {
                Set-IniKey $ov $sec $rk (Format-IniNumber (([double]$secMap[$rk]) * $rgMult))
            }
        }
    }
    if ($St['mega_superweapons']) {
        Set-IniKey $ov 'nuke' 'delay_seconds' '1.0'
        Set-IniKey $ov 'nuke' 'radius' '2970.0'
        Set-IniKey $ov 'nuke' 'damage' '80000.0'
        Set-IniKey $ov 'nuke' 'charges' '5'
        Set-IniKey $ov 'nuke' 'charges_per_level' '5'
        Set-IniKey $ov 'ac130' 'orbit_seconds' '180.0'
        Set-IniKey $ov 'ac130' 'salvo_count' '24'
        Set-IniKey $ov 'ac130' 'damage' '180.0'
        Set-IniKey $ov 'ac130' 'charges' '5'
        Set-IniKey $ov 'cruise_missile' 'blast_radius' '120.0'
        Set-IniKey $ov 'cruise_missile' 'damage' '400.0'
        Set-IniKey $ov 'cruise_missile' 'charges' '10'
        Set-IniKey $ov 'airstrike' 'charges' '5'
        Set-IniKey $ov 'airstrike' 'charges_per_level' '5'
        Set-IniKey $ov 'fire_bomb' 'charges' '5'
        Set-IniKey $ov 'cluster_bomb' 'charges' '5'
    }
    if ($St['super_medic_buildings']) {
        Set-IniKey $ov 'cure' 'radius' '60.0'
        Set-IniKey $ov 'cure' 'cloud_seconds' '25.0'
        Set-IniKey $ov 'cure' 'duration' '45.0'
        Set-IniKey $ov 'cure' 'charges' '5'
        Set-IniKey $ov 'building_class' 'money_discount_percent' '40.0'
        Set-IniKey $ov 'building_class' 'supply_reload_percent' '60.0'
        Set-IniKey $ov 'building_class' 'repair_hp_per_second' '120.0'
        Set-IniKey $ov 'building_class' 'evacuate_count' '15'
        Set-IniKey $ov 'building_class' 'radio_range_percent' '100.0'
        Set-IniKey $ov 'building_class' 'command_speed_percent' '50.0'
    }
    if ($St['no_friendly_fire']) {
        Set-IniKey $ov 'battle' 'autonomous_friendly_fire' 'false'
        Set-IniKey $ov 'battle' 'hardcore_autonomous_friendly_fire' 'false'
        Set-IniKey $ov 'battle' 'ultra_hardcore_autonomous_friendly_fire' 'false'
    }
    if ($St['instant_bridges']) {
        Set-IniKey $ov 'bridge' 'hp_min' '1'
        Set-IniKey $ov 'bridge' 'hp_max' '10'
        Set-IniKey $ov 'bridge' 'hp_per_length' '0.1'
        Set-IniKey $ov 'bridge' 'hp_per_width' '0.1'
    }
    if ($St['no_mutations']) {
        Set-IniKey $ov 'mosh_pit' 'max_live' '0'
        Set-IniKey $ov 'mosh_pit' 'chance_percent_last_stage' '0.0'
        Set-IniKey $ov 'mosh_pit' 'explosive_weight' '0.0'
        Set-IniKey $ov 'mosh_pit' 'shielded_weight' '0.0'
        Set-IniKey $ov 'mosh_pit' 'giant_weight' '0.0'
        Set-IniKey $ov 'mosh_pit' 'swimmer_weight' '0.0'
    }
    if ($St['fast_evac']) {
        Set-IniKey $ov 'civilian' 'calm_speed' '9.0'
        Set-IniKey $ov 'civilian' 'flee_speed_below' '3.0'
        Set-IniKey $ov 'civilian' 'flee_speed_above' '9.0'
        Set-IniKey $ov 'civilian' 'flee_fast_percent' '60.0'
        Set-IniKey $ov 'evac' 'corridor_flee_percent' '95.0'
        Set-IniKey $ov 'building_class' 'evacuate_count' '15'
        Set-IniKey $ov 'building_class' 'evacuate_seconds' '0.5'
    }
    if ($St['edge_spawns_safe']) {
        Set-IniKey $ov 'outbreak' 'edge_spawn' 'true'
    }
    if ($St['easy_badges']) {
        Set-IniKey $ov 'badges' 'bronze_percent' '0.1'
        Set-IniKey $ov 'badges' 'silver_percent' '0.2'
        Set-IniKey $ov 'badges' 'gold_percent' '0.3'
        Set-IniKey $ov 'badges' 'diamond_percent' '0.5'
        Set-IniKey $ov 'badges' 'sapphire_percent' '0.7'
        Set-IniKey $ov 'badges' 'emerald_percent' '0.8'
        Set-IniKey $ov 'badges' 'ruby_percent' '1.0'
        Set-IniKey $ov 'badges' 'silver_percent_per_stage' '0.0'
        Set-IniKey $ov 'badges' 'gold_percent_per_stage' '0.0'
        Set-IniKey $ov 'badges' 'diamond_percent_per_stage' '0.0'
        Set-IniKey $ov 'badges' 'sapphire_percent_per_stage' '0.0'
        Set-IniKey $ov 'badges' 'emerald_percent_per_stage' '0.0'
        Set-IniKey $ov 'badges' 'ruby_percent_per_stage' '0.0'
        Set-IniKey $ov 'badges' 'secret_tier_civilians' '0'
    }
    if ($St['unlock_all_arsenal']) {
        Set-IniKey $ov 'upgrades' 'hide_unit_upgrades' 'false'
    }
    if ($St['money_mode'] -eq 'x2') {
        Set-IniKey $ov 'economy' 'money_base' '2000.0'
        Set-IniKey $ov 'economy' 'money_grant_max' '12000.0'
    } elseif ($St['money_mode'] -eq 'x5') {
        Set-IniKey $ov 'economy' 'money_base' '5000.0'
        Set-IniKey $ov 'economy' 'money_grant_max' '30000.0'
    } elseif ($St['money_mode'] -eq 'plus_50k') {
        Set-IniKey $ov 'economy' 'money_base' '50000.0'
        Set-IniKey $ov 'economy' 'money_grant_max' '50000.0'
    }
    if ($St['sp_mode'] -eq 'x2') {
        Set-IniKey $ov 'skill_points' 'base' '2'
        Set-IniKey $ov 'skill_points' 'bonus_percent' '100.0'
    } elseif ($St['sp_mode'] -eq 'x5') {
        Set-IniKey $ov 'skill_points' 'base' '5'
        Set-IniKey $ov 'skill_points' 'bonus_percent' '400.0'
    } elseif ($St['sp_mode'] -eq 'plus_50') {
        Set-IniKey $ov 'skill_points' 'base' '50'
        Set-IniKey $ov 'skill_points' 'bonus_percent' '400.0'
    }
    if ($St['horde_size_mode'] -eq '25') {
        Set-IniKey $ov 'outbreak' 'zombies_per_spawn' '50'
        Set-IniKey $ov 'outbreak' 'zombies_per_spawn_per_level' '10'
        Set-IniKey $ov 'outbreak' 'edge_spawn_zombies' '65'
    } elseif ($St['horde_size_mode'] -eq '50') {
        Set-IniKey $ov 'outbreak' 'zombies_per_spawn' '100'
        Set-IniKey $ov 'outbreak' 'zombies_per_spawn_per_level' '20'
        Set-IniKey $ov 'outbreak' 'edge_spawn_zombies' '125'
    } elseif ($St['horde_size_mode'] -eq '200') {
        Set-IniKey $ov 'outbreak' 'zombies_per_spawn' '400'
        Set-IniKey $ov 'outbreak' 'zombies_per_spawn_per_level' '80'
        Set-IniKey $ov 'outbreak' 'edge_spawn_zombies' '500'
    }
    return $ov
}

function Render-BalanceIni([byte[]]$CleanBytes, [System.Collections.IDictionary]$St) {
    $ov = Build-BalanceOverrides $St
    if ($ov.Count -eq 0) { return ,$CleanBytes }
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $baseText = $utf8.GetString($CleanBytes).TrimEnd([char[]]@("`r", "`n"))
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add($baseText)
    $lines.Add('')
    $lines.Add($ModdedHeader)
    foreach ($sec in $ov.Keys) {
        $lines.Add("[$sec]")
        foreach ($k in $ov[$sec].Keys) {
            $lines.Add("$k = $($ov[$sec][$k])")
        }
        $lines.Add('')
    }
    $text = [string]::Join("`n", $lines.ToArray())
    return ,($utf8.GetBytes($text))
}

function Parse-UnlockSectionLine([string]$Stripped, [string]$Current) {
    if ($Stripped.StartsWith('[', [System.StringComparison]::Ordinal)) {
        $closeIdx = $Stripped.IndexOf(']')
        if ($closeIdx -gt 0) {
            return $Stripped.Substring(1, $closeIdx - 1).Trim()
        }
    }
    return $Current
}

function Test-UnlockEntryLine([string]$Stripped) {
    if ([string]::IsNullOrEmpty($Stripped)) { return $false }
    $c = $Stripped[0]
    return ($c -ne '#' -and $c -ne ';' -and $c -ne '[')
}

function Render-UnlocksIni([byte[]]$CleanBytes, [bool]$UnlockAll) {
    if (-not $UnlockAll) { return ,$CleanBytes }
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $rawText = $utf8.GetString($CleanBytes).Replace("`r`n", "`n").Replace("`r", "`n")
    if ($rawText.EndsWith("`n")) {
        $rawText = $rawText.Substring(0, $rawText.Length - 1)
    }
    $rawLines = if ($rawText.Length -eq 0) { @() } else { $rawText.Split("`n") }

    $startSeen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    $orderItems = New-Object System.Collections.Generic.List[string]
    $cur = ''
    foreach ($line in $rawLines) {
        $s = $line.Trim()
        $cur = Parse-UnlockSectionLine $s $cur
        if (-not (Test-UnlockEntryLine $s)) { continue }
        $hashIdx = $s.IndexOf('#')
        $entryKey = $(if ($hashIdx -ge 0) { $s.Substring(0, $hashIdx) } else { $s }).Trim()
        if ($cur -eq 'start') {
            [void]$startSeen.Add($entryKey)
        } elseif ($cur -eq 'order' -and (-not $startSeen.Contains($entryKey))) {
            [void]$startSeen.Add($entryKey)
            $orderItems.Add($entryKey)
        }
    }

    $rebuilt = New-Object System.Collections.Generic.List[string]
    $rebuilt.Add($ModdedHeader)
    $cur = ''
    $inserted = $false
    foreach ($line in $rawLines) {
        $s = $line.Trim()
        $nxt = Parse-UnlockSectionLine $s $cur
        if ($cur -eq 'start' -and $nxt -ne 'start' -and (-not $inserted)) {
            foreach ($item in $orderItems) { $rebuilt.Add($item) }
            $inserted = $true
        }
        $cur = $nxt
        if ($cur -eq 'order' -and (Test-UnlockEntryLine $s)) { continue }
        $rebuilt.Add($line)
    }
    if (-not $inserted) {
        foreach ($item in $orderItems) { $rebuilt.Add($item) }
    }
    $outText = [string]::Join("`n", $rebuilt.ToArray()) + "`n"
    return ,($utf8.GetBytes($outText))
}

function Read-ManifestEntries([string]$ManifestPath) {
    $entries = [ordered]@{}
    if ([System.IO.File]::Exists($ManifestPath)) {
        try {
            $utf8 = New-Object System.Text.UTF8Encoding($false)
            $old = ConvertFrom-Json ([System.IO.File]::ReadAllText($ManifestPath, $utf8))
            if ($old -and $old.entries) {
                foreach ($prop in $old.entries.PSObject.Properties) { $entries[$prop.Name] = $prop.Value }
            }
        } catch {}
    }
    return $entries
}

function Write-ManifestDoc([string]$ManifestPath, [System.Collections.IDictionary]$Entries) {
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $doc = [ordered]@{
        app_id       = $TargetAppId
        version      = $ModVersion
        game_version = $GameVersion
        tier_mode    = $TierMode
        updated_utc  = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ', $InvCulture)
        entries      = $Entries
    }
    Write-FileBytesAtomic $ManifestPath ($utf8.GetBytes(($doc | ConvertTo-Json -Depth 6)))
}

function Prepare-CleanBackup([string]$GameDir, [string]$BackupRoot, [System.Collections.IDictionary]$Entries, [string]$RelKey) {
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $livePath = [System.IO.Path]::Combine($GameDir, $RelKey)
    $liveBytes = [System.IO.File]::ReadAllBytes($livePath)
    $liveSha = Get-Sha256Bytes $liveBytes
    $isModded = $utf8.GetString($liveBytes).Contains($ModdedHeaderPrefix)
    $bakPath = [System.IO.Path]::Combine($BackupRoot, $RelKey)

    if ($Entries.Contains($RelKey) -and [System.IO.File]::Exists($bakPath)) {
        $ex = $Entries[$RelKey]
        $bakBytes = [System.IO.File]::ReadAllBytes($bakPath)
        $bakSha = Get-Sha256Bytes $bakBytes
        $expectedOrig = if ($ex -and $ex.orig_sha256) { [string]$ex.orig_sha256 } else { '' }
        $expectedPatched = if ($ex -and $ex.patched_sha256) { [string]$ex.patched_sha256 } else { '' }
        if (-not [string]::Equals($expectedOrig, $bakSha, [System.StringComparison]::OrdinalIgnoreCase)) {
            throw "Повреждена резервная копия $RelKey в $BackupDirName."
        }
        if ($isModded `
            -or [string]::Equals($liveSha, $bakSha, [System.StringComparison]::OrdinalIgnoreCase) `
            -or [string]::Equals($liveSha, $expectedPatched, [System.StringComparison]::OrdinalIgnoreCase)) {
            return ,$bakBytes
        }
    }
    if ($isModded) {
        throw "Файл $RelKey уже содержит метку мод-меню, но чистая резервная копия отсутствует."
    }
    Write-FileBytesAtomic $bakPath $liveBytes
    return ,$liveBytes
}

function Apply-TrainerState([string]$GameDir, [System.Collections.IDictionary]$St) {
    if (-not (Test-ValidGameDir $GameDir)) {
        throw "Папка $GameTitle не найдена: $GameDir"
    }
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $bakRoot = [System.IO.Path]::Combine($GameDir, $BackupDirName)
    if (-not [System.IO.Directory]::Exists($bakRoot)) { [void][System.IO.Directory]::CreateDirectory($bakRoot) }
    $manifestPath = [System.IO.Path]::Combine($bakRoot, $ManifestName)
    $entries = Read-ManifestEntries $manifestPath

    $cleanBal = Prepare-CleanBackup $GameDir $bakRoot $entries 'balance.ini'
    $cleanUnl = Prepare-CleanBackup $GameDir $bakRoot $entries 'unlocks.ini'

    $patchedBal = Render-BalanceIni $cleanBal $St
    $patchedUnl = Render-UnlocksIni $cleanUnl ([bool]$St['unlock_all_arsenal'])

    Write-FileBytesAtomic ([System.IO.Path]::Combine($GameDir, 'balance.ini')) $patchedBal
    Write-FileBytesAtomic ([System.IO.Path]::Combine($GameDir, 'unlocks.ini')) $patchedUnl
    Write-FileBytesAtomic ([System.IO.Path]::Combine($GameDir, $SettingsFileName)) ($utf8.GetBytes(($St | ConvertTo-Json -Depth 4)))

    $entries['balance.ini'] = [ordered]@{
        existed        = $true
        orig_sha256    = (Get-Sha256Bytes $cleanBal)
        patched_sha256 = (Get-Sha256Bytes $patchedBal)
    }
    $entries['unlocks.ini'] = [ordered]@{
        existed        = $true
        orig_sha256    = (Get-Sha256Bytes $cleanUnl)
        patched_sha256 = (Get-Sha256Bytes $patchedUnl)
    }
    Write-ManifestDoc $manifestPath $entries
}

function Save-UiSettingsOnly([string]$GameDir, [System.Collections.IDictionary]$St) {
    if (-not (Test-ValidGameDir $GameDir)) { return }
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    Write-FileBytesAtomic ([System.IO.Path]::Combine($GameDir, $SettingsFileName)) ($utf8.GetBytes(($St | ConvertTo-Json -Depth 4)))
}

function Unlock-ProfilePerks([string]$GameDir) {
    if (-not (Test-ValidGameDir $GameDir)) {
        throw "Папка $GameTitle не найдена: $GameDir"
    }
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $bakRoot = [System.IO.Path]::Combine($GameDir, $BackupDirName)
    if (-not [System.IO.Directory]::Exists($bakRoot)) { [void][System.IO.Directory]::CreateDirectory($bakRoot) }
    $manifestPath = [System.IO.Path]::Combine($bakRoot, $ManifestName)
    $entries = Read-ManifestEntries $manifestPath

    $cloudDir = [System.IO.Path]::Combine($GameDir, $CloudDirName)
    $cloudPath = [System.IO.Path]::Combine($cloudDir, 'unlocks.ini')
    $bakCloudPath = [System.IO.Path]::Combine($bakRoot, $CloudUnlocksBakFile)

    $entry = $null
    if ($entries.Contains($CloudUnlocksRel)) {
        $oldEnt = $entries[$CloudUnlocksRel]
        $entry = [ordered]@{
            existed        = if ($null -ne $oldEnt.existed) { [bool]$oldEnt.existed } else { $true }
            backup_file    = if ($oldEnt.backup_file) { [string]$oldEnt.backup_file } else { $CloudUnlocksBakFile }
            orig_sha256    = if ($oldEnt.orig_sha256) { [string]$oldEnt.orig_sha256 } else { '' }
            patched_sha256 = if ($oldEnt.patched_sha256) { [string]$oldEnt.patched_sha256 } else { '' }
        }
    } else {
        if ([System.IO.File]::Exists($cloudPath)) {
            $origBytes = [System.IO.File]::ReadAllBytes($cloudPath)
            Write-FileBytesAtomic $bakCloudPath $origBytes
            $entry = [ordered]@{
                existed        = $true
                backup_file    = $CloudUnlocksBakFile
                orig_sha256    = (Get-Sha256Bytes $origBytes)
                patched_sha256 = ''
            }
        } else {
            $entry = [ordered]@{
                existed        = $false
                backup_file    = $CloudUnlocksBakFile
                orig_sha256    = ''
                patched_sha256 = ''
            }
        }
    }

    $rawText = if ([System.IO.File]::Exists($cloudPath)) { [System.IO.File]::ReadAllText($cloudPath, $utf8) } else { '' }
    $existing = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($ln in $rawText.Replace("`r`n", "`n").Replace("`r", "`n").Split("`n")) {
        $tr = $ln.Trim()
        if ($tr.Length -gt 0) { [void]$existing.Add($tr) }
    }
    $missing = New-Object System.Collections.Generic.List[string]
    foreach ($pk in $ProfilePerkLines) {
        if (-not $existing.Contains($pk)) { $missing.Add($pk) }
    }
    if ($missing.Count -gt 0) {
        $prefix = $rawText.TrimEnd([char[]]@("`r", "`n"))
        $combined = if ($prefix.Length -gt 0) { $prefix + "`n" } else { '' }
        $patchedText = $combined + [string]::Join("`n", $missing.ToArray()) + "`n"
        $patchedBytes = $utf8.GetBytes($patchedText)
        Write-FileBytesAtomic $cloudPath $patchedBytes
        $entry['patched_sha256'] = Get-Sha256Bytes $patchedBytes
    } elseif ([System.IO.File]::Exists($cloudPath)) {
        $entry['patched_sha256'] = Get-Sha256Bytes ([System.IO.File]::ReadAllBytes($cloudPath))
    }

    $entries[$CloudUnlocksRel] = $entry
    Write-ManifestDoc $manifestPath $entries
    return $missing.Count
}

function Get-SaveSnapshots([string]$GameDir) {
    $res = New-Object System.Collections.Generic.List[string]
    if (-not (Test-ValidGameDir $GameDir)) { return ,$res }
    $snapsRoot = [System.IO.Path]::Combine([System.IO.Path]::Combine($GameDir, $BackupDirName), $SnapshotsDirName)
    if (-not [System.IO.Directory]::Exists($snapsRoot)) { return ,$res }
    $dirs = [System.IO.Directory]::GetDirectories($snapsRoot)
    [System.Array]::Sort($dirs, [System.StringComparer]::Ordinal)
    foreach ($d in $dirs) { $res.Add($d) }
    return ,$res
}

function New-SaveSnapshot([string]$GameDir) {
    if (-not (Test-ValidGameDir $GameDir)) {
        throw "Папка $GameTitle не найдена: $GameDir"
    }
    $cloudRoot = [System.IO.Path]::Combine($GameDir, $CloudDirName)
    $fileList = New-Object System.Collections.Generic.List[string]
    foreach ($rf in $SaveSnapshotFiles) {
        $fp = [System.IO.Path]::Combine($cloudRoot, $rf)
        if ([System.IO.File]::Exists($fp)) { $fileList.Add($fp) }
    }
    foreach ($rd in $SaveSnapshotDirs) {
        $dp = [System.IO.Path]::Combine($cloudRoot, $rd)
        if ([System.IO.Directory]::Exists($dp)) {
            $subFiles = [System.IO.Directory]::GetFiles($dp, '*', [System.IO.SearchOption]::AllDirectories)
            [System.Array]::Sort($subFiles, [System.StringComparer]::Ordinal)
            foreach ($sf in $subFiles) { $fileList.Add($sf) }
        }
    }
    if ($fileList.Count -eq 0) {
        throw "Файлы сохранений в папке steam_cloud не найдены."
    }

    $snapsRoot = [System.IO.Path]::Combine([System.IO.Path]::Combine($GameDir, $BackupDirName), $SnapshotsDirName)
    if (-not [System.IO.Directory]::Exists($snapsRoot)) { [void][System.IO.Directory]::CreateDirectory($snapsRoot) }
    $stamp = [DateTime]::UtcNow.ToString('yyyyMMdd_HHmmss', $InvCulture)
    $snapDir = [System.IO.Path]::Combine($snapsRoot, $stamp)
    $idx = 1
    while ([System.IO.Directory]::Exists($snapDir)) {
        $snapDir = [System.IO.Path]::Combine($snapsRoot, ($stamp + '_' + $idx.ToString('00', $InvCulture)))
        $idx++
    }
    [void][System.IO.Directory]::CreateDirectory($snapDir)

    $cloudPrefix = $cloudRoot.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
    $manifestFiles = [ordered]@{}
    foreach ($src in $fileList) {
        $relWin = $src.Substring($cloudPrefix.Length)
        $relPosix = $relWin.Replace('\', '/')
        $bytes = [System.IO.File]::ReadAllBytes($src)
        $dst = [System.IO.Path]::Combine($snapDir, $relWin)
        Write-FileBytesAtomic $dst $bytes
        $manifestFiles[$relPosix] = Get-Sha256Bytes $bytes
    }

    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $doc = [ordered]@{
        created_utc = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ', $InvCulture)
        files       = $manifestFiles
    }
    Write-FileBytesAtomic ([System.IO.Path]::Combine($snapDir, $SnapshotManifestName)) ($utf8.GetBytes(($doc | ConvertTo-Json -Depth 5)))
    return $snapDir
}

function Restore-LatestSaveSnapshot([string]$GameDir) {
    $snaps = Get-SaveSnapshots $GameDir
    if ($snaps.Count -eq 0) {
        throw "Снимки сохранений не найдены."
    }
    $snapDir = $snaps[$snaps.Count - 1]
    $mfPath = [System.IO.Path]::Combine($snapDir, $SnapshotManifestName)
    if (-not [System.IO.File]::Exists($mfPath)) {
        throw "Отсутствует $SnapshotManifestName в снимке $snapDir."
    }
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $doc = ConvertFrom-Json ([System.IO.File]::ReadAllText($mfPath, $utf8))
    $expectedSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    $payloads = New-Object System.Collections.Generic.List[object]

    if ($doc -and $doc.files) {
        $relKeys = New-Object System.Collections.Generic.List[string]
        foreach ($prop in $doc.files.PSObject.Properties) { $relKeys.Add($prop.Name) }
        $relKeys.Sort([System.StringComparer]::Ordinal)
        foreach ($rk in $relKeys) {
            $expSha = [string]$doc.files.$rk
            $srcFile = [System.IO.Path]::Combine($snapDir, $rk.Replace('/', [System.IO.Path]::DirectorySeparatorChar))
            $bytes = [System.IO.File]::ReadAllBytes($srcFile)
            if (-not [string]::Equals((Get-Sha256Bytes $bytes), $expSha, [System.StringComparison]::OrdinalIgnoreCase)) {
                throw "Несовпадение SHA-256 файла снимка: $rk"
            }
            [void]$expectedSet.Add($rk)
            $payloads.Add(@($rk, $bytes))
        }
    }

    $cloudRoot = [System.IO.Path]::Combine($GameDir, $CloudDirName)
    $cloudPrefix = $cloudRoot.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
    foreach ($rd in $SaveSnapshotDirs) {
        $dp = [System.IO.Path]::Combine($cloudRoot, $rd)
        if ([System.IO.Directory]::Exists($dp)) {
            foreach ($exFile in [System.IO.Directory]::GetFiles($dp, '*', [System.IO.SearchOption]::AllDirectories)) {
                $relPosix = $exFile.Substring($cloudPrefix.Length).Replace('\', '/')
                if (-not $expectedSet.Contains($relPosix)) {
                    try { [System.IO.File]::Delete($exFile) } catch {}
                }
            }
        }
    }
    foreach ($pair in $payloads) {
        $dstPath = [System.IO.Path]::Combine($cloudRoot, ([string]$pair[0]).Replace('/', [System.IO.Path]::DirectorySeparatorChar))
        Write-FileBytesAtomic $dstPath ([byte[]]$pair[1])
    }
    return [ordered]@{ path = $snapDir; count = $payloads.Count }
}

function Uninstall-Trainer([string]$GameDir) {
    if (-not (Test-ValidGameDir $GameDir)) {
        throw "Папка $GameTitle не найдена: $GameDir"
    }
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $bakRoot = [System.IO.Path]::Combine($GameDir, $BackupDirName)
    $manifestPath = [System.IO.Path]::Combine($bakRoot, $ManifestName)
    if (-not [System.IO.File]::Exists($manifestPath)) {
        return -1
    }
    $doc = ConvertFrom-Json ([System.IO.File]::ReadAllText($manifestPath, $utf8))
    $restored = 0
    if ($doc -and $doc.entries) {
        $keys = New-Object System.Collections.Generic.List[string]
        foreach ($prop in $doc.entries.PSObject.Properties) { $keys.Add($prop.Name) }
        $keys.Sort([System.StringComparer]::Ordinal)
        foreach ($rel in $keys) {
            $ent = $doc.entries.$rel
            $livePath = [System.IO.Path]::Combine($GameDir, $rel.Replace('/', [System.IO.Path]::DirectorySeparatorChar))
            $existed = $true
            if ($null -ne $ent.existed) { $existed = [bool]$ent.existed }
            if (-not $existed) {
                if ([System.IO.File]::Exists($livePath)) { try { [System.IO.File]::Delete($livePath) } catch {} }
                continue
            }
            $bakRel = if ($ent.backup_file) { [string]$ent.backup_file } else { $rel }
            $bakPath = [System.IO.Path]::Combine($bakRoot, $bakRel.Replace('/', [System.IO.Path]::DirectorySeparatorChar))
            if (-not [System.IO.File]::Exists($bakPath)) {
                throw "Отсутствует файл резервной копии: $rel"
            }
            $bakBytes = [System.IO.File]::ReadAllBytes($bakPath)
            $expectedSha = if ($ent.orig_sha256) { [string]$ent.orig_sha256 } else { '' }
            if (-not [string]::Equals((Get-Sha256Bytes $bakBytes), $expectedSha, [System.StringComparison]::OrdinalIgnoreCase)) {
                throw "Несовпадение SHA-256 резервной копии $rel."
            }
            Write-FileBytesAtomic $livePath $bakBytes
            $restored++
        }
    }
    $settingsPath = [System.IO.Path]::Combine($GameDir, $SettingsFileName)
    if ([System.IO.File]::Exists($settingsPath)) { [System.IO.File]::Delete($settingsPath) }
    if ([System.IO.Directory]::Exists($bakRoot)) { [System.IO.Directory]::Delete($bakRoot, $true) }
    return $restored
}

# Parse CLI flags
$mode = ''
$explicitDir = ''
$presetName = ''
$previewOut = ''
$enableList = New-Object System.Collections.Generic.List[string]
$disableList = New-Object System.Collections.Generic.List[string]
$cliPowerMode = ''
$cliRangeMode = ''
$cliMoneyMode = ''
$cliSpMode = ''
$cliHordeSize = ''

for ($i = 0; $i -lt $CliArgs.Count; $i++) {
    $a = [string]$CliArgs[$i]
    if ($a -eq '--help' -or $a -eq '-h' -or $a -eq '/?') { $mode = 'help' }
    elseif ($a -eq '--status') { $mode = 'status' }
    elseif ($a -eq '--install') { $mode = 'install' }
    elseif ($a -eq '--uninstall' -or $a -eq '--restore') { $mode = 'uninstall' }
    elseif ($a -eq '--reset') { $mode = 'reset' }
    elseif ($a -eq '--snapshot') { $mode = 'snapshot' }
    elseif ($a -eq '--restore-snapshot') { $mode = 'restore-snapshot' }
    elseif ($a -eq '--unlock-perks') { $mode = 'unlock-perks' }
    elseif ($a -eq '--game-dir' -and ($i + 1) -lt $CliArgs.Count) { $explicitDir = $CliArgs[++$i] }
    elseif ($a.StartsWith('--game-dir=', [System.StringComparison]::OrdinalIgnoreCase)) { $explicitDir = $a.Substring(11) }
    elseif ($a -eq '--preset' -and ($i + 1) -lt $CliArgs.Count) { $presetName = $CliArgs[++$i]; if (-not $mode) { $mode = 'install' } }
    elseif ($a.StartsWith('--preset=', [System.StringComparison]::OrdinalIgnoreCase)) { $presetName = $a.Substring(9); if (-not $mode) { $mode = 'install' } }
    elseif ($a -eq '--enable' -and ($i + 1) -lt $CliArgs.Count) { $enableList.Add($CliArgs[++$i]); if (-not $mode) { $mode = 'install' } }
    elseif ($a -eq '--disable' -and ($i + 1) -lt $CliArgs.Count) { $disableList.Add($CliArgs[++$i]); if (-not $mode) { $mode = 'install' } }
    elseif ($a -eq '--arsenal-power' -and ($i + 1) -lt $CliArgs.Count) { $cliPowerMode = $CliArgs[++$i]; if (-not $mode) { $mode = 'install' } }
    elseif ($a -eq '--arsenal-range' -and ($i + 1) -lt $CliArgs.Count) { $cliRangeMode = $CliArgs[++$i]; if (-not $mode) { $mode = 'install' } }
    elseif ($a -eq '--money-mode' -and ($i + 1) -lt $CliArgs.Count) { $cliMoneyMode = $CliArgs[++$i]; if (-not $mode) { $mode = 'install' } }
    elseif ($a -eq '--sp-mode' -and ($i + 1) -lt $CliArgs.Count) { $cliSpMode = $CliArgs[++$i]; if (-not $mode) { $mode = 'install' } }
    elseif ($a -eq '--horde-size' -and ($i + 1) -lt $CliArgs.Count) { $cliHordeSize = $CliArgs[++$i]; if (-not $mode) { $mode = 'install' } }
    elseif ($a -eq '--render-preview' -and ($i + 1) -lt $CliArgs.Count) { $mode = 'render-preview'; $previewOut = $CliArgs[++$i] }
    elseif ($a.StartsWith('--render-preview=', [System.StringComparison]::OrdinalIgnoreCase)) { $mode = 'render-preview'; $previewOut = $a.Substring(17) }
    else {
        [Console]::Error.WriteLine("Неизвестный параметр: $a")
        exit 1
    }
}

if ($mode -eq 'help') {
    Write-Host "ZombiesArentReal-Trainer.bat [--status | --install | --preset comfort|godmode|sandbox|vanilla | --reset | --uninstall | --snapshot | --restore-snapshot | --unlock-perks | --render-preview <dir>] [--game-dir <path>]"
    Write-Host "Запуск без параметров открывает живой оверлей «Штабной терминал Обороны» v$ModVersion (F1 / Alt+1..8 / L3+R3)."
    exit 0
}

if ($mode -and $mode -ne 'render-preview') {
    $gd = Find-GameDir $explicitDir
    if ($mode -eq 'status') {
        $valid = Test-ValidGameDir $gd
        $inst = if ($valid) { Test-TrainerInstalled $gd } else { $false }
        $snapCount = if ($valid) { (Get-SaveSnapshots $gd).Count } else { 0 }
        Write-Host "Version: $ModVersion"
        Write-Host "GameVersion: $GameVersion"
        Write-Host "TierMode: $TierMode"
        Write-Host ("GameDir: " + $(if ($valid) { $gd } else { 'NOT_FOUND' }))
        Write-Host ("Installed: " + $(if ($inst) { 'true' } else { 'false' }))
        Write-Host "Snapshots: $snapCount"
        if ($valid) { exit 0 } else { exit 2 }
    }
    if (-not (Test-ValidGameDir $gd)) {
        [Console]::Error.WriteLine("Папка игры $GameTitle не найдена. Передайте --game-dir.")
        exit 2
    }
    try {
        if ($mode -eq 'uninstall') {
            $n = Uninstall-Trainer $gd
            if ($n -lt 0) {
                Write-Host "Мод-меню не установлено: оригинальные файлы уже используются ($gd)."
            } else {
                Write-Host "Мод-меню удалено. Восстановлено оригинальных файлов: $n."
            }
            exit 0
        }
        if ($mode -eq 'snapshot') {
            $sp = New-SaveSnapshot $gd
            Write-Host "Создан снимок сохранений: $sp"
            exit 0
        }
        if ($mode -eq 'restore-snapshot') {
            $res = Restore-LatestSaveSnapshot $gd
            Write-Host "Снимок восстановлен ($($res['count']) файлов): $($res['path'])"
            exit 0
        }
        if ($mode -eq 'unlock-perks') {
            $added = Unlock-ProfilePerks $gd
            Write-Host "Профиль обновлён: добавлено перков $added."
            exit 0
        }
        if ($mode -eq 'reset') {
            $curUi = Load-SavedState $gd
            Apply-TrainerState $gd (Get-PresetState 'vanilla' $curUi)
            Write-Host "Все переключатели сброшены к обычным правилам: $gd"
            exit 0
        }
        if ($mode -eq 'install') {
            $hasExplicitToggle = ($enableList.Count -gt 0 -or $disableList.Count -gt 0 -or $cliPowerMode -or $cliRangeMode -or $cliMoneyMode -or $cliSpMode -or $cliHordeSize)
            $settingsPath = [System.IO.Path]::Combine($gd, $SettingsFileName)
            $savedUi = Load-SavedState $gd
            if (-not [string]::IsNullOrWhiteSpace($presetName)) {
                $st = Get-PresetState $presetName $savedUi
            } elseif ([System.IO.File]::Exists($settingsPath)) {
                $st = $savedUi
            } elseif ($hasExplicitToggle) {
                $st = New-DefaultState
            } else {
                $st = Get-PresetState 'comfort' $savedUi
            }
            foreach ($f in $enableList) {
                if ($f -notin $BoolFeatures) { throw "Неизвестная функция: $f" }
                $st[$f] = $true
            }
            foreach ($f in $disableList) {
                if ($f -notin $BoolFeatures) { throw "Неизвестная функция: $f" }
                $st[$f] = $false
            }
            if ($cliPowerMode) {
                if ($cliPowerMode -notin $ArsenalPowerModes) { throw "Неподдерживаемый режим урона: $cliPowerMode" }
                $st['arsenal_power_mode'] = $cliPowerMode
            }
            if ($cliRangeMode) {
                if ($cliRangeMode -notin $ArsenalRangeModes) { throw "Неподдерживаемый режим дальности: $cliRangeMode" }
                $st['arsenal_range_mode'] = $cliRangeMode
            }
            if ($cliMoneyMode) {
                if ($cliMoneyMode -notin $MoneyModes) { throw "Неподдерживаемый режим бюджета: $cliMoneyMode" }
                $st['money_mode'] = $cliMoneyMode
            }
            if ($cliSpMode) {
                if ($cliSpMode -notin $SpModes) { throw "Неподдерживаемый режим ОН: $cliSpMode" }
                $st['sp_mode'] = $cliSpMode
            }
            if ($cliHordeSize) {
                if ($cliHordeSize -notin $HordeSizeModes) { throw "Неподдерживаемый размер волн: $cliHordeSize" }
                $st['horde_size_mode'] = $cliHordeSize
            }
            Apply-TrainerState $gd $st
            Write-Host "Мод-меню v$ModVersion установлено и применено в: $gd"
            Write-Host "Страница игры: $SiteUrl"
            Write-Host "Telegram: $TelegramUrl"
            Write-Host "Boosty: $BoostyUrl"
            exit 0
        }
    } catch {
        [Console]::Error.WriteLine('ОШИБКА: ' + $_.Exception.Message)
        exit 1
    }
}

# ==============================================================================
# Live GDI+ Tactical Defense Terminal Overlay v2.0 (Pure PS 5.1 + WinForms, 0 .exe)
# ==============================================================================
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$nativeHelperCs = @'
using System;
using System.Runtime.InteropServices;
using System.Windows.Forms;

namespace ZarOverlayNative
{
    [StructLayout(LayoutKind.Sequential)]
    public struct XInputGamepad
    {
        public ushort wButtons;
        public byte bLeftTrigger;
        public byte bRightTrigger;
        public short sThumbLX;
        public short sThumbLY;
        public short sThumbRX;
        public short sThumbRY;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct XInputState
    {
        public uint dwPacketNumber;
        public XInputGamepad Gamepad;
    }

    public static class NativeApi
    {
        public const int WM_HOTKEY = 0x0312;
        public const int SW_SHOWNOACTIVATE = 4;
        public const int SW_HIDE = 0;

        [DllImport("user32.dll", SetLastError = true)]
        public static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);

        [DllImport("user32.dll", SetLastError = true)]
        public static extern bool UnregisterHotKey(IntPtr hWnd, int id);

        [DllImport("user32.dll")]
        public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

        [DllImport("xinput1_4.dll", EntryPoint = "XInputGetState")]
        private static extern uint XInputGetState14(uint dwUserIndex, out XInputState pState);

        [DllImport("xinput9_1_0.dll", EntryPoint = "XInputGetState")]
        private static extern uint XInputGetState910(uint dwUserIndex, out XInputState pState);

        private static int _xinputMode = 0;

        public static ushort PollGamepadButtons()
        {
            uint i;
            for (i = 0; i < 4; i++)
            {
                XInputState state;
                uint rc = 1167;
                if (_xinputMode == 0 || _xinputMode == 1)
                {
                    try
                    {
                        rc = XInputGetState14(i, out state);
                        _xinputMode = 1;
                    }
                    catch (DllNotFoundException)
                    {
                        _xinputMode = 2;
                        state = new XInputState();
                    }
                    catch (EntryPointNotFoundException)
                    {
                        _xinputMode = 2;
                        state = new XInputState();
                    }
                }
                else
                {
                    state = new XInputState();
                }

                if (_xinputMode == 2)
                {
                    try
                    {
                        rc = XInputGetState910(i, out state);
                    }
                    catch
                    {
                        _xinputMode = -1;
                        return 0;
                    }
                }
                else if (_xinputMode < 0)
                {
                    return 0;
                }

                if (rc == 0)
                {
                    return state.Gamepad.wButtons;
                }
            }
            return 0;
        }
    }

    public class OverlayForm : Form
    {
        public event Action<int> HotkeyPressed;

        public OverlayForm()
        {
            this.DoubleBuffered = true;
            this.SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint | ControlStyles.OptimizedDoubleBuffer, true);
        }

        protected override void WndProc(ref Message m)
        {
            if (m.Msg == NativeApi.WM_HOTKEY)
            {
                Action<int> handler = HotkeyPressed;
                if (handler != null)
                {
                    handler(m.WParam.ToInt32());
                }
                return;
            }
            base.WndProc(ref m);
        }
    }

    public class NoActivateForm : Form
    {
        public NoActivateForm()
        {
            this.DoubleBuffered = true;
            this.SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint | ControlStyles.OptimizedDoubleBuffer, true);
        }

        protected override bool ShowWithoutActivation
        {
            get { return true; }
        }

        protected override CreateParams CreateParams
        {
            get
            {
                CreateParams cp = base.CreateParams;
                cp.ExStyle |= 0x08000000 | 0x00000080 | 0x00000008;
                return cp;
            }
        }
    }

    public class CanvasPanel : Panel
    {
        public CanvasPanel()
        {
            this.DoubleBuffered = true;
            this.SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint | ControlStyles.OptimizedDoubleBuffer, true);
        }
    }
}
'@

if (-not ([System.Management.Automation.PSTypeName]'ZarOverlayNative.OverlayForm').Type) {
    Add-Type -Language CSharp -ReferencedAssemblies @('System.Windows.Forms', 'System.Drawing') -TypeDefinition $nativeHelperCs
}

$isPreview = ($mode -eq 'render-preview')

# Palette (exact Tactical Defense Terminal v2.0 tokens)
$C_BgWin     = [System.Drawing.Color]::FromArgb(9, 14, 22)
$C_BgChrome  = [System.Drawing.Color]::FromArgb(13, 21, 34)
$C_BgRow     = [System.Drawing.Color]::FromArgb(15, 24, 38)
$C_BgRowFoc  = [System.Drawing.Color]::FromArgb(24, 36, 52)
$C_BgTagHot  = [System.Drawing.Color]::FromArgb(11, 18, 29)
$C_BgTagCat  = [System.Drawing.Color]::FromArgb(13, 27, 46)
$C_BgTabAct  = [System.Drawing.Color]::FromArgb(19, 32, 51)
$C_BgOff     = [System.Drawing.Color]::FromArgb(19, 30, 46)
$C_BgSegOff  = [System.Drawing.Color]::FromArgb(17, 27, 42)
$C_BgSegAct  = [System.Drawing.Color]::FromArgb(29, 55, 92)
$C_BgOn      = [System.Drawing.Color]::FromArgb(23, 67, 43)
$C_BgWarn    = [System.Drawing.Color]::FromArgb(53, 40, 17)
$C_BgDanger  = [System.Drawing.Color]::FromArgb(54, 23, 29)
$C_BgAction  = [System.Drawing.Color]::FromArgb(22, 44, 74)

$C_BrdBase   = [System.Drawing.Color]::FromArgb(45, 69, 96)
$C_BrdHi     = [System.Drawing.Color]::FromArgb(74, 107, 143)
$C_BrdOff    = [System.Drawing.Color]::FromArgb(52, 75, 102)
$C_BrdCat    = [System.Drawing.Color]::FromArgb(54, 95, 143)
$C_BrdAction = [System.Drawing.Color]::FromArgb(77, 132, 196)
$C_Cyan      = [System.Drawing.Color]::FromArgb(86, 180, 233)
$C_BlueHi    = [System.Drawing.Color]::FromArgb(103, 164, 255)
$C_Green     = [System.Drawing.Color]::FromArgb(74, 222, 128)
$C_Gold      = [System.Drawing.Color]::FromArgb(234, 179, 8)
$C_GoldHi    = [System.Drawing.Color]::FromArgb(250, 204, 21)
$C_DangerBrd = [System.Drawing.Color]::FromArgb(169, 68, 75)
$C_DangerFg  = [System.Drawing.Color]::FromArgb(245, 183, 188)

$C_FgMain    = [System.Drawing.Color]::FromArgb(232, 240, 248)
$C_FgSub     = [System.Drawing.Color]::FromArgb(126, 149, 174)
$C_FgTab     = [System.Drawing.Color]::FromArgb(141, 165, 190)
$C_FgBlue    = [System.Drawing.Color]::FromArgb(214, 231, 250)

$script:gameDir = Find-GameDir $explicitDir
$script:state = if (Test-ValidGameDir $script:gameDir) { Load-SavedState $script:gameDir } else { New-DefaultState }
if ($isPreview -and (Get-ActiveFeatureCount $script:state) -eq 0) {
    $script:state = Get-PresetState 'comfort' $script:state
}
$script:activeTab = 0
$script:focusIndex = 0
$script:hoverId = ''
$script:gameRunning = $false
$script:statusText = if (Test-ValidGameDir $script:gameDir) {
    'Готово: баланс обновляется на лету, игра подхватит изменения за 0.5 сек'
} else {
    'Папка Zombies-Arent-Real не найдена: нажмите «УКАЖИТЕ ПАПКУ» или «ВЫБРАТЬ ПАПКУ»'
}
$script:statusKind = if (Test-ValidGameDir $script:gameDir) { 'ok' } else { 'warn' }
$script:hitRegions = New-Object System.Collections.Generic.List[object]
$script:toastText = ''
$script:prevPadButtons = [uint16]0
$script:registeredHotkeys = New-Object System.Collections.Generic.List[int]
$script:dragging = $false
$script:dragOffset = New-Object System.Drawing.Point(0, 0)

# Load private fonts (Tactical_HUD.ttf + Carlito.ttf)
$script:pfc = New-Object System.Drawing.Text.PrivateFontCollection
$script:hudFontFamily = $null
$script:bodyFontFamily = $null

function Try-LoadFontFile([string]$Path, [string]$Role) {
    if ([string]::IsNullOrWhiteSpace($Path) -or (-not [System.IO.File]::Exists($Path))) { return $false }
    try {
        $before = $script:pfc.Families.Length
        $script:pfc.AddFontFile($Path)
        if ($script:pfc.Families.Length -gt $before) {
            $fam = $script:pfc.Families[$script:pfc.Families.Length - 1]
            if ($Role -eq 'hud') { $script:hudFontFamily = $fam } else { $script:bodyFontFamily = $fam }
            return $true
        }
    } catch {}
    return $false
}

function Init-Fonts {
    $hudPaths = New-Object System.Collections.Generic.List[string]
    $hudPaths.Add([System.IO.Path]::Combine($PSScriptRoot, 'Tactical_HUD.ttf'))
    $hudPaths.Add([System.IO.Path]::Combine([System.IO.Path]::Combine($PSScriptRoot, 'fonts'), 'Tactical_HUD.ttf'))
    if (-not [string]::IsNullOrWhiteSpace($script:gameDir)) {
        $hudPaths.Add([System.IO.Path]::Combine([System.IO.Path]::Combine($script:gameDir, 'fonts'), 'Tactical_HUD.ttf'))
    }
    foreach ($hp in $hudPaths) {
        if (Try-LoadFontFile $hp 'hud') { break }
    }

    $bodyPaths = New-Object System.Collections.Generic.List[string]
    $bodyPaths.Add([System.IO.Path]::Combine($PSScriptRoot, 'Carlito.ttf'))
    if (-not [string]::IsNullOrWhiteSpace($script:gameDir)) {
        $bodyPaths.Add([System.IO.Path]::Combine([System.IO.Path]::Combine($script:gameDir, 'fonts'), 'Carlito.ttf'))
    }
    foreach ($bp in $bodyPaths) {
        if (Try-LoadFontFile $bp 'body') { break }
    }
}
Init-Fonts

$script:fontCache = @{}
function Get-UiFont([string]$Kind, [double]$Px, [System.Drawing.FontStyle]$Style) {
    $sf = ([double]$script:state['ui_scale']) / 100.0
    $realPx = [float][System.Math]::Max(8.0, [System.Math]::Round($Px * $sf, 1))
    $key = "$Kind|$realPx|$Style"
    if ($script:fontCache.ContainsKey($key)) { return $script:fontCache[$key] }
    $f = $null
    try {
        if ($Kind -eq 'hud' -and $null -ne $script:hudFontFamily) {
            $f = New-Object System.Drawing.Font($script:hudFontFamily, $realPx, $Style, [System.Drawing.GraphicsUnit]::Pixel)
        } elseif ($Kind -eq 'body' -and $null -ne $script:bodyFontFamily) {
            $f = New-Object System.Drawing.Font($script:bodyFontFamily, $realPx, $Style, [System.Drawing.GraphicsUnit]::Pixel)
        }
    } catch {
        $f = $null
    }
    if ($null -eq $f) {
        $fallbackName = if ($Kind -eq 'hud') { 'Consolas' } else { 'Segoe UI' }
        $f = New-Object System.Drawing.Font($fallbackName, $realPx, $Style, [System.Drawing.GraphicsUnit]::Pixel)
    }
    $script:fontCache[$key] = $f
    return $f
}

function S([double]$Val) {
    return [int][System.Math]::Round($Val * (([double]$script:state['ui_scale']) / 100.0))
}

function Open-ExternalUrl([string]$Url) {
    try { [void][System.Diagnostics.Process]::Start($Url) } catch {}
}

function Check-GameRunning {
    try {
        $procs = [System.Diagnostics.Process]::GetProcessesByName($GameProcessName)
        return ($null -ne $procs -and $procs.Length -gt 0)
    } catch {
        return $false
    }
}

$script:gameRunning = if ($isPreview) { $true } else { Check-GameRunning }

# Tab item descriptors
$Tab0Items = @(
    @{ key='invulnerable_walls'; tag='Alt+1'; title='Неуязвимые стены и мгновенная стройка'; sub='Прочность 999 999, без износа от орды и взрывных зомби'; short='СТЕНЫ' },
    @{ key='infinite_ammo';      tag='Alt+2'; title='Бесконечный боезапас и перезарядка 0.05с'; sub='Все 11 видов башен, линкор, танки, вертолёты и БТР'; short='ПАТРОНЫ' },
    @{ key='fast_abilities';     tag='Alt+3'; title='Быстрые боевые способности (откат 3с)'; sub='Мгновенная готовность и прилёт за 0.5с для всех 19 ударов'; short='КД 3с' },
    @{ key='weak_horde';         tag='Alt+4'; title='Слабая орда (убийство с 1 выстрела)'; sub='Здоровье зомби, гигантов и мутантов 0.1, снятие щитов'; short='1-ШОТ' },
    @{ key='slow_horde';         tag='Alt+5'; title='Замедление орды (30% скорости)'; sub='Снижает скорость бега орды и пловцов в воде'; short='СЛОУ' },
    @{ key='free_defense';       tag='Alt+6'; title='Бесплатная оборона и безопасные зоны'; sub='Цена 0$ на башни, стены, мины и 99 зон до 100% карты'; short='0$ ОБОРОНА' }
)

$Tab1Items = @(
    @{ key='arsenal_power_mode';    kind='seg';  tag='БАШНИ'; title='Урон и темп стрельбы арсенала'; sub='Усиление пушек, снайперов, артиллерии и техники'; vals=@('x1','x2','x5','x10'); labels=@('x1','x2','x5','x10') },
    @{ key='arsenal_range_mode';    kind='seg';  tag='ДАЛЬН'; title='Дальность стрельбы обороны'; sub='Радиус снайперов, турелей, миномётов, рельсотрона'; vals=@('x1','x1.5','x2','max'); labels=@('x1','x1.5','x2','МАКС') },
    @{ key='mega_superweapons';     kind='bool'; tag='УДАРЫ'; title='Мега-супероружие (Ядерка, AC-130, Ракеты)'; sub='Задержка Ядерки 1с, радиус x1.5, орбита AC-130 180с, заряды x5' },
    @{ key='super_medic_buildings'; kind='bool'; tag='МЕДИК'; title='Супер-лекарство и бонусы особых зданий x2'; sub='Радиус вакцины x3, двойные скидки банков, госпиталей и радио' },
    @{ key='no_friendly_fire';      kind='bool'; tag='ОГОНЬ'; title='Защита мирных от огня своих башен'; sub='Отключает дружественный огонь даже на Хардкоре и Ультрахардкоре' },
    @{ key='instant_bridges';       kind='bool'; tag='МОСТЫ'; title='Мгновенный подрыв мостов (1 выстрел)'; sub='Прочность мостов снижена до минимума для быстрого перекрытия' }
)

$Tab2SegItems = @(
    @{ key='money_mode';      tag='ДЕНЬГИ'; title='Бюджет планирования этапа'; sub='Множитель или фиксированные $50 000 на старте'; vals=@('x1','x2','x5','plus_50k'); labels=@('x1','x2','x5','+$50K') },
    @{ key='sp_mode';         tag='НАВЫК';  title='Очки навыков (ОН) оснащения'; sub='Ускоренная прокачка веток способностей и башен'; vals=@('x1','x2','x5','plus_50'); labels=@('x1','x2','x5','+50 ОН') },
    @{ key='horde_size_mode'; tag='ВОЛНЫ';  title='Режиссёр орды (размер волн)'; sub='Слабее для спокойной игры или Мега-орда 200%'; vals=@('25','50','100','200'); labels=@('25%','50%','100%','200%') }
)

$Tab2SplitPairs = @(
    @(
        @{ key='no_mutations';     tag='Alt+7'; hot=$true;  title='Без мутаций / мош-питов'; sub='Убирает щиты, гигантов, взрывных' },
        @{ key='fast_evac';        tag='Alt+8'; hot=$true;  title='Быстрая эвакуация'; sub='Ускоренный вывод мирных жителей' }
    ),
    @(
        @{ key='edge_spawns_safe'; tag='КРАЯ';  hot=$false; title='Очаги с краёв карты'; sub='Без случайных очагов в центре' },
        @{ key='easy_badges';      tag='РУБИН'; hot=$false; title='Лёгкие Рубиновые медали'; sub='Порог Рубина снижен до 1%' }
    )
)

$FeatureDisplayNames = @{
    invulnerable_walls    = 'Неуязвимые стены'
    infinite_ammo         = 'Бесконечный боезапас'
    fast_abilities        = 'Быстрые способности'
    weak_horde            = 'Слабая орда'
    slow_horde            = 'Замедление орды'
    free_defense          = 'Бесплатная оборона'
    mega_superweapons     = 'Мега-супероружие'
    super_medic_buildings = 'Супер-лекарство и здания x2'
    no_friendly_fire      = 'Защита от дружественного огня'
    instant_bridges       = 'Мгновенный подрыв мостов'
    no_mutations          = 'Без мутаций и мош-питов'
    fast_evac             = 'Быстрая эвакуация'
    edge_spawns_safe      = 'Очаги с краёв карты'
    easy_badges           = 'Лёгкие Рубиновые медали'
    unlock_all_arsenal    = 'Полный арсенал со старта'
}

function Get-MiniHudSummary {
    $parts = New-Object System.Collections.Generic.List[string]
    if ($script:state['invulnerable_walls']) { $parts.Add('СТЕНЫ') }
    if ($script:state['infinite_ammo']) { $parts.Add('ПАТРОНЫ') }
    if ($script:state['fast_abilities']) { $parts.Add('КД 3с') }
    if ($script:state['weak_horde']) { $parts.Add('1-ШОТ') }
    if ($script:state['slow_horde']) { $parts.Add('СЛОУ') }
    if ($script:state['free_defense']) { $parts.Add('0$') }
    if ($script:state['arsenal_power_mode'] -ne 'x1') { $parts.Add('УРОН ' + $script:state['arsenal_power_mode']) }
    if ($script:state['arsenal_range_mode'] -ne 'x1') { $parts.Add('ДАЛЬН ' + $script:state['arsenal_range_mode']) }
    if ($script:state['mega_superweapons']) { $parts.Add('МЕГА-УДАРЫ') }
    if ($script:state['super_medic_buildings']) { $parts.Add('МЕДИК x2') }
    if ($script:state['no_friendly_fire']) { $parts.Add('БЕЗ ФФ') }
    if ($script:state['instant_bridges']) { $parts.Add('МОСТЫ') }
    if ($script:state['money_mode'] -eq 'plus_50k') { $parts.Add('+$50K') } elseif ($script:state['money_mode'] -ne 'x1') { $parts.Add('$' + $script:state['money_mode']) }
    if ($script:state['sp_mode'] -eq 'plus_50') { $parts.Add('+50 ОН') } elseif ($script:state['sp_mode'] -ne 'x1') { $parts.Add('ОН ' + $script:state['sp_mode']) }
    if ($script:state['horde_size_mode'] -ne '100') { $parts.Add('ОРДА ' + $script:state['horde_size_mode'] + '%') }
    if ($script:state['no_mutations']) { $parts.Add('БЕЗ МУТ.') }
    if ($script:state['fast_evac']) { $parts.Add('ЭВАК') }
    if ($script:state['edge_spawns_safe']) { $parts.Add('КРАЯ') }
    if ($script:state['easy_badges']) { $parts.Add('РУБИН 1%') }
    if ($script:state['unlock_all_arsenal']) { $parts.Add('АРСЕНАЛ') }
    $hk = [string]$script:state['menu_hotkey']
    if ($parts.Count -eq 0) {
        return "$hk ТЕРМИНАЛ  |  ВАНИЛЛА (0 активных)"
    }
    $maxShown = 6
    $shown = New-Object System.Collections.Generic.List[string]
    for ($k = 0; $k -lt [System.Math]::Min($parts.Count, $maxShown); $k++) {
        $shown.Add($parts[$k])
    }
    $tail = if ($parts.Count -gt $maxShown) { ' +' + ($parts.Count - $maxShown) } else { '' }
    return "$hk ТЕРМИНАЛ  |  " + [string]::Join(' · ', $shown.ToArray()) + $tail
}

# Drawing helpers
function Fill-Rect([System.Drawing.Graphics]$G, [System.Drawing.Color]$Color, [int]$X, [int]$Y, [int]$W, [int]$H) {
    $br = New-Object System.Drawing.SolidBrush($Color)
    try { $G.FillRectangle($br, $X, $Y, $W, $H) } finally { $br.Dispose() }
}

function Draw-Rect([System.Drawing.Graphics]$G, [System.Drawing.Color]$Color, [int]$X, [int]$Y, [int]$W, [int]$H, [float]$Width = 1.0) {
    $pen = New-Object System.Drawing.Pen($Color, $Width)
    try { $G.DrawRectangle($pen, $X, $Y, $W, $H) } finally { $pen.Dispose() }
}

function Draw-Text([System.Drawing.Graphics]$G, [string]$Text, [System.Drawing.Font]$FontObj, [System.Drawing.Color]$Color, [int]$X, [int]$Y, [int]$W, [int]$H, [System.Drawing.StringAlignment]$HAlign, [System.Drawing.StringAlignment]$VAlign) {
    $br = New-Object System.Drawing.SolidBrush($Color)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = $HAlign
    $sf.LineAlignment = $VAlign
    $sf.FormatFlags = [System.Drawing.StringFormatFlags]::NoWrap
    $sf.Trimming = [System.Drawing.StringTrimming]::EllipsisCharacter
    try {
        $rect = New-Object System.Drawing.RectangleF([float]$X, [float]$Y, [float]$W, [float]$H)
        $G.DrawString($Text, $FontObj, $br, $rect, $sf)
    } finally {
        $sf.Dispose()
        $br.Dispose()
    }
}

function Draw-CornerBrackets([System.Drawing.Graphics]$G, [int]$W, [int]$H, [int]$Arm, [System.Drawing.Color]$Color) {
    $pen = New-Object System.Drawing.Pen($Color, [float][System.Math]::Max(2, (S 2)))
    try {
        $G.DrawLine($pen, 1, 1, $Arm, 1)
        $G.DrawLine($pen, 1, 1, 1, $Arm)
        $G.DrawLine($pen, $W - 2, 1, $W - 1 - $Arm, 1)
        $G.DrawLine($pen, $W - 2, 1, $W - 2, $Arm)
        $G.DrawLine($pen, 1, $H - 2, $Arm, $H - 2)
        $G.DrawLine($pen, 1, $H - 2, 1, $H - 1 - $Arm)
        $G.DrawLine($pen, $W - 2, $H - 2, $W - 1 - $Arm, $H - 2)
        $G.DrawLine($pen, $W - 2, $H - 2, $W - 2, $H - 1 - $Arm)
    } finally {
        $pen.Dispose()
    }
}

function Add-HitRegion([string]$Id, [int]$X, [int]$Y, [int]$W, [int]$H, [string]$Action, [string]$Arg1 = '', [string]$Arg2 = '') {
    $script:hitRegions.Add(@{
        id     = $Id
        rect   = New-Object System.Drawing.Rectangle($X, $Y, $W, $H)
        action = $Action
        arg1   = $Arg1
        arg2   = $Arg2
    })
}

function Draw-PillButton([System.Drawing.Graphics]$G, [string]$Id, [string]$Text, [int]$VX, [int]$VY, [int]$VW, [int]$VH, [System.Drawing.Color]$Bg, [System.Drawing.Color]$Brd, [System.Drawing.Color]$Fg, [double]$FontPx, [string]$Action, [string]$Arg1 = '', [string]$Arg2 = '', [string]$FontKind = 'hud') {
    $rx = S $VX; $ry = S $VY; $rw = S $VW; $rh = S $VH
    $fillCol = if ($script:hoverId -eq $Id) {
        [System.Drawing.Color]::FromArgb([System.Math]::Min(255, $Bg.R + 14), [System.Math]::Min(255, $Bg.G + 14), [System.Math]::Min(255, $Bg.B + 14))
    } else { $Bg }
    Fill-Rect $G $fillCol $rx $ry $rw $rh
    Draw-Rect $G $Brd $rx $ry ($rw - 1) ($rh - 1) 1.0
    $f = Get-UiFont $FontKind $FontPx ([System.Drawing.FontStyle]::Bold)
    Draw-Text $G $Text $f $Fg $rx $ry $rw $rh ([System.Drawing.StringAlignment]::Center) ([System.Drawing.StringAlignment]::Center)
    if (-not [string]::IsNullOrEmpty($Action)) {
        Add-HitRegion $Id $rx $ry $rw $rh $Action $Arg1 $Arg2
    }
}

function Draw-RowFrame([System.Drawing.Graphics]$G, [int]$VX, [int]$VY, [int]$VW, [int]$VH, [bool]$Focused) {
    $rx = S $VX; $ry = S $VY; $rw = S $VW; $rh = S $VH
    $bg = if ($Focused) { $C_BgRowFoc } else { $C_BgRow }
    $brd = if ($Focused) { $C_Gold } else { $C_BrdBase }
    Fill-Rect $G $bg $rx $ry $rw $rh
    Draw-Rect $G $brd $rx $ry ($rw - 1) ($rh - 1) 1.0
    if ($Focused) {
        Fill-Rect $G $C_Gold $rx $ry (S 3) $rh
    }
}

function Draw-TagBadge([System.Drawing.Graphics]$G, [string]$Text, [int]$VX, [int]$VY, [int]$VW, [int]$VH, [bool]$IsHotkey) {
    $rx = S $VX; $ry = S $VY; $rw = S $VW; $rh = S $VH
    $bg = if ($IsHotkey) { $C_BgTagHot } else { $C_BgTagCat }
    $brd = if ($IsHotkey) { $C_BrdOff } else { $C_BrdCat }
    $fg = if ($IsHotkey) { $C_Gold } else { $C_Cyan }
    Fill-Rect $G $bg $rx $ry $rw $rh
    Draw-Rect $G $brd $rx $ry ($rw - 1) ($rh - 1) 1.0
    $f = Get-UiFont 'hud' 11 ([System.Drawing.FontStyle]::Bold)
    Draw-Text $G $Text $f $fg $rx $ry $rw $rh ([System.Drawing.StringAlignment]::Center) ([System.Drawing.StringAlignment]::Center)
}

function Render-TerminalCanvas([System.Drawing.Graphics]$G, [int]$PixelW, [int]$PixelH) {
    $G.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $G.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::None
    $script:hitRegions.Clear()

    # Background & outer frame
    Fill-Rect $G $C_BgWin 0 0 $PixelW $PixelH
    Draw-Rect $G $C_BrdBase 0 0 ($PixelW - 1) ($PixelH - 1) 1.0

    # Header
    $hdrH = S 64
    Fill-Rect $G $C_BgChrome 1 1 ($PixelW - 2) ($hdrH - 1)
    Fill-Rect $G $C_Green 1 1 (S 3) ($hdrH - 1)
    $penDiv = New-Object System.Drawing.Pen($C_BrdBase, 1.0)
    try { $G.DrawLine($penDiv, 1, $hdrH, ($PixelW - 2), $hdrH) } finally { $penDiv.Dispose() }

    Fill-Rect $G $C_Green (S 16) (S 18) (S 8) (S 8)
    Draw-Text $G 'ШТАБНОЙ ТЕРМИНАЛ ОБОРОНЫ' (Get-UiFont 'hud' 16 ([System.Drawing.FontStyle]::Bold)) $C_FgMain (S 32) (S 10) (S 420) (S 24) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
    $actCount = Get-ActiveFeatureCount $script:state
    $subHeader = "Zombies Aren't Real v0.45.1  |  АКТИВНО: $actCount  |  ПОДГРУЗКА 0.5с  |  v$ModVersion"
    Draw-Text $G $subHeader (Get-UiFont 'body' 11.5 ([System.Drawing.FontStyle]::Regular)) $C_FgSub (S 32) (S 36) (S 430) (S 20) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)

    # Header status & controls
    $dirValid = Test-ValidGameDir $script:gameDir
    if ($script:gameRunning) {
        Draw-PillButton $G 'hdr_status' 'ИГРА АКТИВНА' 468 16 132 28 $C_BgOn $C_Green $C_Green 11 ''
    } elseif ($dirValid -or $isPreview) {
        Draw-PillButton $G 'hdr_status' 'ОЖИДАНИЕ ИГРЫ' 468 16 132 28 $C_BgWarn $C_Gold $C_GoldHi 11 ''
    } else {
        Draw-PillButton $G 'hdr_status' 'УКАЖИТЕ ПАПКУ' 468 16 132 28 $C_BgDanger $C_DangerBrd $C_DangerFg 10.5 'browse_dir'
    }
    $hkLabel = 'СКРЫТЬ ' + [string]$script:state['menu_hotkey']
    Draw-PillButton $G 'hdr_hide' $hkLabel 608 16 104 28 $C_BgAction $C_BrdAction $C_FgBlue 11 'hide'
    Draw-PillButton $G 'hdr_close' 'X' 720 16 28 28 $C_BgDanger $C_DangerBrd $C_DangerFg 11 'exit'

    # 4 Tabs
    $tabTitles = @('БОЙ И ОБОРОНА', 'АРСЕНАЛ И УДАРЫ', 'ОРДА И КАМПАНИЯ', 'СИСТЕМА')
    for ($t = 0; $t -lt 4; $t++) {
        $tx = 16 + ($t * 183)
        $tw = 178
        $isAct = ($script:activeTab -eq $t)
        $rx = S $tx; $ry = S 74; $rw = S $tw; $rh = S 32
        $bg = if ($isAct) { $C_BgTabAct } elseif ($script:hoverId -eq "tab_$t") { $C_BgRow } else { $C_BgChrome }
        $brd = if ($isAct) { $C_Gold } else { $C_BrdBase }
        $fg = if ($isAct) { $C_GoldHi } else { $C_FgTab }
        Fill-Rect $G $bg $rx $ry $rw $rh
        Draw-Rect $G $brd $rx $ry ($rw - 1) ($rh - 1) 1.0
        if ($isAct) { Fill-Rect $G $C_Gold $rx ($ry + $rh - (S 3)) $rw (S 3) }
        Draw-Text $G $tabTitles[$t] (Get-UiFont 'hud' 11 ([System.Drawing.FontStyle]::Bold)) $fg $rx $ry $rw $rh ([System.Drawing.StringAlignment]::Center) ([System.Drawing.StringAlignment]::Center)
        Add-HitRegion "tab_$t" $rx $ry $rw $rh 'tab' ([string]$t)
    }

    # Content area per active tab
    if ($script:activeTab -eq 0) {
        for ($idx = 0; $idx -lt $Tab0Items.Count; $idx++) {
            $item = $Tab0Items[$idx]
            $ry = 118 + ($idx * 61)
            $isOn = [bool]$script:state[$item.key]
            Draw-RowFrame $G 16 $ry 728 54 ($script:focusIndex -eq $idx)
            Draw-TagBadge $G $item.tag 28 ($ry + 12) 58 30 $true
            Draw-Text $G $item.title (Get-UiFont 'body' 13.5 ([System.Drawing.FontStyle]::Bold)) $C_FgMain (S 100) (S ($ry + 8)) (S 500) (S 20) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
            Draw-Text $G $item.sub (Get-UiFont 'body' 11 ([System.Drawing.FontStyle]::Regular)) $C_FgSub (S 100) (S ($ry + 28)) (S 500) (S 18) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
            $tBg = if ($isOn) { $C_BgOn } else { $C_BgOff }
            $tBrd = if ($isOn) { $C_Green } else { $C_BrdOff }
            $tFg = if ($isOn) { $C_Green } else { $C_FgSub }
            $tLbl = if ($isOn) { 'ВКЛ' } else { 'ВЫКЛ' }
            Draw-PillButton $G ("t0_" + $item.key) $tLbl 632 ($ry + 12) 98 30 $tBg $tBrd $tFg 11 'toggle' $item.key
            Add-HitRegion ("row0_" + $item.key) (S 16) (S $ry) (S 614) (S 54) 'toggle' $item.key
        }
    } elseif ($script:activeTab -eq 1) {
        for ($idx = 0; $idx -lt $Tab1Items.Count; $idx++) {
            $item = $Tab1Items[$idx]
            $ry = 118 + ($idx * 61)
            Draw-RowFrame $G 16 $ry 728 54 ($script:focusIndex -eq $idx)
            Draw-TagBadge $G $item.tag 28 ($ry + 12) 58 30 $false
            if ($item.kind -eq 'seg') {
                Draw-Text $G $item.title (Get-UiFont 'body' 13.5 ([System.Drawing.FontStyle]::Bold)) $C_FgMain (S 100) (S ($ry + 8)) (S 370) (S 20) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
                Draw-Text $G $item.sub (Get-UiFont 'body' 11 ([System.Drawing.FontStyle]::Regular)) $C_FgSub (S 100) (S ($ry + 28)) (S 370) (S 18) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
                $curVal = [string]$script:state[$item.key]
                for ($sIdx = 0; $sIdx -lt $item.vals.Count; $sIdx++) {
                    $v = $item.vals[$sIdx]
                    $lbl = $item.labels[$sIdx]
                    $sx = 486 + ($sIdx * 62)
                    $isSel = ($curVal -eq $v)
                    $sBg = if ($isSel) { $C_BgSegAct } else { $C_BgSegOff }
                    $sBrd = if ($isSel) { $C_BlueHi } else { $C_BrdBase }
                    $sFg = if ($isSel) { $C_FgMain } else { $C_FgSub }
                    Draw-PillButton $G ("seg_" + $item.key + "_" + $v) $lbl $sx ($ry + 12) 58 30 $sBg $sBrd $sFg 11 'set' $item.key $v
                }
            } else {
                $isOn = [bool]$script:state[$item.key]
                Draw-Text $G $item.title (Get-UiFont 'body' 13.5 ([System.Drawing.FontStyle]::Bold)) $C_FgMain (S 100) (S ($ry + 8)) (S 500) (S 20) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
                Draw-Text $G $item.sub (Get-UiFont 'body' 11 ([System.Drawing.FontStyle]::Regular)) $C_FgSub (S 100) (S ($ry + 28)) (S 500) (S 18) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
                $tBg = if ($isOn) { $C_BgOn } else { $C_BgOff }
                $tBrd = if ($isOn) { $C_Green } else { $C_BrdOff }
                $tFg = if ($isOn) { $C_Green } else { $C_FgSub }
                $tLbl = if ($isOn) { 'ВКЛ' } else { 'ВЫКЛ' }
                Draw-PillButton $G ("t1_" + $item.key) $tLbl 632 ($ry + 12) 98 30 $tBg $tBrd $tFg 11 'toggle' $item.key
                Add-HitRegion ("row1_" + $item.key) (S 16) (S $ry) (S 614) (S 54) 'toggle' $item.key
            }
        }
    } elseif ($script:activeTab -eq 2) {
        # Rows 0..2: segmented controls
        for ($idx = 0; $idx -lt $Tab2SegItems.Count; $idx++) {
            $item = $Tab2SegItems[$idx]
            $ry = 118 + ($idx * 61)
            Draw-RowFrame $G 16 $ry 728 54 ($script:focusIndex -eq $idx)
            Draw-TagBadge $G $item.tag 28 ($ry + 12) 62 30 $false
            Draw-Text $G $item.title (Get-UiFont 'body' 13.5 ([System.Drawing.FontStyle]::Bold)) $C_FgMain (S 102) (S ($ry + 8)) (S 360) (S 20) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
            Draw-Text $G $item.sub (Get-UiFont 'body' 11 ([System.Drawing.FontStyle]::Regular)) $C_FgSub (S 102) (S ($ry + 28)) (S 360) (S 18) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
            $curVal = [string]$script:state[$item.key]
            for ($sIdx = 0; $sIdx -lt $item.vals.Count; $sIdx++) {
                $v = $item.vals[$sIdx]
                $lbl = $item.labels[$sIdx]
                $sx = 474 + ($sIdx * 65)
                $isSel = ($curVal -eq $v)
                $sBg = if ($isSel) { $C_BgSegAct } else { $C_BgSegOff }
                $sBrd = if ($isSel) { $C_BlueHi } else { $C_BrdBase }
                $sFg = if ($isSel) { $C_FgMain } else { $C_FgSub }
                Draw-PillButton $G ("seg_" + $item.key + "_" + $v) $lbl $sx ($ry + 12) 61 30 $sBg $sBrd $sFg 10.5 'set' $item.key $v
            }
        }
        # Rows 3..4: split half-width pairs
        for ($pIdx = 0; $pIdx -lt $Tab2SplitPairs.Count; $pIdx++) {
            $pair = $Tab2SplitPairs[$pIdx]
            $ry = 118 + ((3 + $pIdx) * 61)
            for ($side = 0; $side -lt 2; $side++) {
                $item = $pair[$side]
                $cx = if ($side -eq 0) { 16 } else { 384 }
                $fIdx = 3 + ($pIdx * 2) + $side
                $isOn = [bool]$script:state[$item.key]
                Draw-RowFrame $G $cx $ry 360 54 ($script:focusIndex -eq $fIdx)
                Draw-TagBadge $G $item.tag ($cx + 10) ($ry + 12) 52 30 ([bool]$item.hot)
                Draw-Text $G $item.title (Get-UiFont 'body' 12.5 ([System.Drawing.FontStyle]::Bold)) $C_FgMain (S ($cx + 70)) (S ($ry + 8)) (S 208) (S 20) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
                Draw-Text $G $item.sub (Get-UiFont 'body' 10.2 ([System.Drawing.FontStyle]::Regular)) $C_FgSub (S ($cx + 70)) (S ($ry + 28)) (S 208) (S 18) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
                $tBg = if ($isOn) { $C_BgOn } else { $C_BgOff }
                $tBrd = if ($isOn) { $C_Green } else { $C_BrdOff }
                $tFg = if ($isOn) { $C_Green } else { $C_FgSub }
                $tLbl = if ($isOn) { 'ВКЛ' } else { 'ВЫКЛ' }
                Draw-PillButton $G ("t2_" + $item.key) $tLbl ($cx + 282) ($ry + 12) 68 30 $tBg $tBrd $tFg 10.5 'toggle' $item.key
                Add-HitRegion ("row2_" + $item.key) (S $cx) (S $ry) (S 280) (S 54) 'toggle' $item.key
            }
        }
        # Row 5: unlock_all_arsenal + 8 profile perks button
        $ry5 = 118 + (5 * 61)
        $isUnl = [bool]$script:state['unlock_all_arsenal']
        Draw-RowFrame $G 16 $ry5 728 54 ($script:focusIndex -eq 7)
        Draw-TagBadge $G 'ПРОФ.' 28 ($ry5 + 12) 58 30 $false
        Draw-Text $G 'Полный арсенал (51 шт.) и 8 перков' (Get-UiFont 'body' 13.5 ([System.Drawing.FontStyle]::Bold)) $C_FgMain (S 100) (S ($ry5 + 8)) (S 350) (S 20) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
        Draw-Text $G 'Все юниты со старта + запись 8 перков в профиль' (Get-UiFont 'body' 11 ([System.Drawing.FontStyle]::Regular)) $C_FgSub (S 100) (S ($ry5 + 28)) (S 350) (S 18) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
        Draw-PillButton $G 'btn_perks' '+8 ПЕРКОВ В ПРОФИЛЬ' 460 ($ry5 + 12) 164 30 $C_BgAction $C_BrdAction $C_FgBlue 10.2 'unlock_perks'
        $uBg = if ($isUnl) { $C_BgOn } else { $C_BgOff }
        $uBrd = if ($isUnl) { $C_Green } else { $C_BrdOff }
        $uFg = if ($isUnl) { $C_Green } else { $C_FgSub }
        $uLbl = if ($isUnl) { 'ВКЛ' } else { 'ВЫКЛ' }
        Draw-PillButton $G 't2_unlock_all_arsenal' $uLbl 632 ($ry5 + 12) 98 30 $uBg $uBrd $uFg 11 'toggle' 'unlock_all_arsenal'
        Add-HitRegion 'row2_unlock_all_arsenal' (S 16) (S $ry5) (S 440) (S 54) 'toggle' 'unlock_all_arsenal'
    } else {
        # Tab 3: СИСТЕМА (ONLY tab with links!)
        # Panel 1: Presets
        Draw-RowFrame $G 16 118 728 82 $false
        Draw-Text $G 'БЫСТРЫЕ ПРЕСЕТЫ (1 КЛИК)' (Get-UiFont 'hud' 11 ([System.Drawing.FontStyle]::Bold)) $C_Gold (S 30) (S 126) (S 400) (S 18) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
        Draw-PillButton $G 'pre_comfort' 'КОМФОРТ' 30 152 167 34 $C_BgOn $C_Green $C_Green 11 'preset' 'comfort'
        Draw-PillButton $G 'pre_godmode' 'БОГ ОБОРОНЫ' 207 152 167 34 $C_BgAction $C_BrdAction $C_FgBlue 11 'preset' 'godmode'
        Draw-PillButton $G 'pre_sandbox' 'ПЕСОЧНИЦА' 384 152 167 34 $C_BgAction $C_BrdAction $C_FgBlue 11 'preset' 'sandbox'
        Draw-PillButton $G 'pre_vanilla' 'ВАНИЛЛА (Alt+0)' 561 152 169 34 $C_BgDanger $C_DangerBrd $C_DangerFg 11 'preset' 'vanilla'

        # Panel 2: Controls, Scale & Mini-HUD
        Draw-RowFrame $G 16 210 728 104 $false
        Draw-Text $G 'УПРАВЛЕНИЕ, МАСШТАБ И МИНИ-HUD' (Get-UiFont 'hud' 11 ([System.Drawing.FontStyle]::Bold)) $C_Cyan (S 30) (S 218) (S 420) (S 18) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
        Draw-Text $G 'Клавиша вызова меню:' (Get-UiFont 'body' 12 ([System.Drawing.FontStyle]::Regular)) $C_FgMain (S 30) (S 244) (S 160) (S 26) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
        $curHk = [string]$script:state['menu_hotkey']
        for ($hi = 0; $hi -lt $MenuHotkeys.Count; $hi++) {
            $hk = $MenuHotkeys[$hi]
            $isSel = ($curHk -eq $hk)
            $bg = if ($isSel) { $C_BgSegAct } else { $C_BgSegOff }
            $brd = if ($isSel) { $C_BlueHi } else { $C_BrdBase }
            $fg = if ($isSel) { $C_FgMain } else { $C_FgSub }
            Draw-PillButton $G ("hk_" + $hk) $hk (196 + $hi * 72) 244 66 26 $bg $brd $fg 10.5 'set' 'menu_hotkey' $hk
        }
        Draw-Text $G 'Мини-HUD:' (Get-UiFont 'body' 12 ([System.Drawing.FontStyle]::Regular)) $C_FgMain (S 544) (S 244) (S 86) (S 26) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
        $mhOn = [bool]$script:state['mini_hud']
        Draw-PillButton $G 'tog_minihud' $(if ($mhOn) { 'ВКЛ' } else { 'ВЫКЛ' }) 634 244 96 26 $(if ($mhOn) { $C_BgOn } else { $C_BgOff }) $(if ($mhOn) { $C_Green } else { $C_BrdOff }) $(if ($mhOn) { $C_Green } else { $C_FgSub }) 10.5 'toggle_minihud'

        Draw-Text $G 'Масштаб окна оверлея:' (Get-UiFont 'body' 12 ([System.Drawing.FontStyle]::Regular)) $C_FgMain (S 30) (S 278) (S 160) (S 26) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
        $curSc = [int]$script:state['ui_scale']
        for ($si = 0; $si -lt $UiScales.Count; $si++) {
            $scv = $UiScales[$si]
            $isSel = ($curSc -eq $scv)
            $bg = if ($isSel) { $C_BgSegAct } else { $C_BgSegOff }
            $brd = if ($isSel) { $C_BlueHi } else { $C_BrdBase }
            $fg = if ($isSel) { $C_FgMain } else { $C_FgSub }
            Draw-PillButton $G ("sc_" + $scv) ("$scv%") (196 + $si * 96) 278 90 26 $bg $brd $fg 10.5 'set' 'ui_scale' ([string]$scv)
        }
        Draw-Text $G 'Геймпад: L3+R3 · LB/RB' (Get-UiFont 'body' 11.5 ([System.Drawing.FontStyle]::Regular)) $C_FgSub (S 544) (S 278) (S 188) (S 26) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)

        # Panel 3: Save Snapshots & Full Restore
        Draw-RowFrame $G 16 324 728 84 $false
        Draw-Text $G 'СНИМКИ ПРОГРЕССА (steam_cloud) И ПОЛНЫЙ ОТКАТ' (Get-UiFont 'hud' 11 ([System.Drawing.FontStyle]::Bold)) $C_Cyan (S 30) (S 332) (S 500) (S 18) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
        $snapCnt = if (Test-ValidGameDir $script:gameDir) { (Get-SaveSnapshots $script:gameDir).Count } else { 0 }
        Draw-PillButton $G 'btn_snap' 'СОЗДАТЬ СНИМОК СЕЙВА' 30 360 224 34 $C_BgAction $C_BrdAction $C_FgBlue 10.5 'snapshot'
        $rstBg = if ($snapCnt -gt 0) { $C_BgAction } else { $C_BgOff }
        $rstBrd = if ($snapCnt -gt 0) { $C_BrdAction } else { $C_BrdOff }
        $rstFg = if ($snapCnt -gt 0) { $C_FgBlue } else { $C_FgSub }
        Draw-PillButton $G 'btn_restore_snap' "ОТКАТИТЬ СНИМОК ($snapCnt шт.)" 266 360 224 34 $rstBg $rstBrd $rstFg 10.5 'restore_snapshot'
        Draw-PillButton $G 'btn_uninstall' 'ВЕРНУТЬ ОРИГИНАЛ ИГРЫ' 502 360 228 34 $C_BgDanger $C_DangerBrd $C_DangerFg 10.5 'uninstall'

        # Panel 4: Links (ONLY on Tab 3!)
        Draw-RowFrame $G 16 418 728 58 $false
        Draw-Text $G 'neoru-droid · Ссылки и обновления:' (Get-UiFont 'body' 11.5 ([System.Drawing.FontStyle]::Regular)) $C_FgSub (S 30) (S 432) (S 232) (S 30) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
        Draw-PillButton $G 'lnk_site' 'Страница игры' 268 432 114 30 $C_BgChrome $C_BrdBase $C_GoldHi 10.5 'open_url' $SiteOverlayUrl '' 'body'
        Draw-PillButton $G 'lnk_boosty' 'Boosty' 390 432 76 30 $C_BgChrome $C_BrdBase $C_FgBlue 10.5 'open_url' $BoostyUrl '' 'body'
        Draw-PillButton $G 'lnk_tg' 'Telegram @neoru_droid' 474 432 168 30 $C_BgChrome $C_BrdBase $C_FgBlue 10.5 'open_url' $TelegramUrl '' 'body'
        Draw-PillButton $G 'lnk_gh' 'GitHub' 650 432 80 30 $C_BgChrome $C_BrdBase $C_FgBlue 10.5 'open_url' $GithubUrl '' 'body'
    }

    # Footer
    $ftrY = S 486
    Fill-Rect $G $C_BgChrome 1 $ftrY ($PixelW - 2) ($PixelH - $ftrY - 1)
    $penF = New-Object System.Drawing.Pen($C_BrdBase, 1.0)
    try { $G.DrawLine($penF, 1, $ftrY, ($PixelW - 2), $ftrY) } finally { $penF.Dispose() }

    $dotCol = if ($script:statusKind -eq 'err') { $C_DangerBrd } elseif ($script:statusKind -eq 'warn') { $C_Gold } else { $C_Green }
    Fill-Rect $G $dotCol (S 18) (S 509) (S 8) (S 8)
    $statusWidth = if ($dirValid -or $isPreview) { 520 } else { 370 }
    Draw-Text $G $script:statusText (Get-UiFont 'body' 11.5 ([System.Drawing.FontStyle]::Regular)) $C_FgMain (S 34) (S 499) (S $statusWidth) (S 28) ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
    if (-not $dirValid -and (-not $isPreview)) {
        Draw-PillButton $G 'ftr_browse' 'ВЫБРАТЬ ПАПКУ...' 412 498 146 30 $C_BgWarn $C_Gold $C_GoldHi 10.2 'browse_dir'
    }
    Draw-PillButton $G 'ftr_reset' 'СБРОС ВСЕГО (Alt+0)' 566 498 178 30 $C_BgDanger $C_DangerBrd $C_DangerFg 10.5 'preset' 'vanilla'

    # Crisp tactical corner brackets on top
    Draw-CornerBrackets $G $PixelW $PixelH (S 10) $C_Cyan
}

# Main Form
$form = New-Object ZarOverlayNative.OverlayForm
$form.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::None
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::None
$form.TopMost = $true
$form.Text = "$GameTitle - Штабной терминал Обороны v$ModVersion"
$form.BackColor = $C_BgWin
$form.ClientSize = New-Object System.Drawing.Size((S 760), (S 540))
$form.KeyPreview = $true
if ($isPreview) {
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::Manual
    $form.Location = New-Object System.Drawing.Point(-32000, -32000)
    $form.ShowInTaskbar = $false
} else {
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
    $form.ShowInTaskbar = $true
}

$canvas = New-Object ZarOverlayNative.CanvasPanel
$canvas.Dock = [System.Windows.Forms.DockStyle]::Fill
$form.Controls.Add($canvas)

# Mini-HUD Form (top-left, non-activating)
$miniHudForm = New-Object ZarOverlayNative.NoActivateForm
$miniHudForm.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::None
$miniHudForm.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::None
$miniHudForm.TopMost = $true
$miniHudForm.ShowInTaskbar = $false
$miniHudForm.StartPosition = [System.Windows.Forms.FormStartPosition]::Manual
$miniHudForm.Location = New-Object System.Drawing.Point(16, 16)
$miniHudForm.ClientSize = New-Object System.Drawing.Size(440, 34)
$miniHudForm.BackColor = $C_BgWin
$miniHudForm.Cursor = [System.Windows.Forms.Cursors]::Hand

# Toast Form (top-center, non-activating, 2s auto-hide)
$toastForm = New-Object ZarOverlayNative.NoActivateForm
$toastForm.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::None
$toastForm.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::None
$toastForm.TopMost = $true
$toastForm.ShowInTaskbar = $false
$toastForm.StartPosition = [System.Windows.Forms.FormStartPosition]::Manual
$toastForm.ClientSize = New-Object System.Drawing.Size(360, 36)
$toastForm.BackColor = $C_BgChrome

$toastTimer = New-Object System.Windows.Forms.Timer
$toastTimer.Interval = 2000
$toastTimer.Add_Tick({
    $toastTimer.Stop()
    if ($toastForm.IsHandleCreated) {
        [void][ZarOverlayNative.NativeApi]::ShowWindow($toastForm.Handle, [ZarOverlayNative.NativeApi]::SW_HIDE)
    }
    $toastForm.Hide()
})

function Show-OverlayToast([string]$Message) {
    if ($isPreview -or [string]::IsNullOrWhiteSpace($Message)) { return }
    $script:toastText = "> $Message"
    $w = [System.Math]::Max(300, [System.Math]::Min(580, (24 + $script:toastText.Length * 9)))
    $screen = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $toastForm.ClientSize = New-Object System.Drawing.Size($w, 36)
    $toastForm.Location = New-Object System.Drawing.Point([int](($screen.Width - $w) / 2), 16)
    if (-not $toastForm.IsHandleCreated) { $null = $toastForm.Handle }
    [void][ZarOverlayNative.NativeApi]::ShowWindow($toastForm.Handle, [ZarOverlayNative.NativeApi]::SW_SHOWNOACTIVATE)
    $toastForm.Invalidate()
    $toastTimer.Stop()
    $toastTimer.Start()
}

function Update-MiniHudVisibility {
    if ($isPreview) { return }
    $shouldShow = (-not $form.Visible) -and ([bool]$script:state['mini_hud'])
    if ($shouldShow) {
        $txt = Get-MiniHudSummary
        $w = [System.Math]::Max(280, [System.Math]::Min(600, (32 + $txt.Length * 8)))
        $miniHudForm.ClientSize = New-Object System.Drawing.Size($w, 34)
        if (-not $miniHudForm.IsHandleCreated) { $null = $miniHudForm.Handle }
        [void][ZarOverlayNative.NativeApi]::ShowWindow($miniHudForm.Handle, [ZarOverlayNative.NativeApi]::SW_SHOWNOACTIVATE)
        $miniHudForm.Invalidate()
    } else {
        if ($miniHudForm.IsHandleCreated) {
            [void][ZarOverlayNative.NativeApi]::ShowWindow($miniHudForm.Handle, [ZarOverlayNative.NativeApi]::SW_HIDE)
        }
        $miniHudForm.Hide()
    }
}

$miniHudForm.Add_Paint({
    param($sender, $e)
    $g = $e.Graphics
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $w = $miniHudForm.ClientSize.Width
    $h = $miniHudForm.ClientSize.Height
    Fill-Rect $g $C_BgWin 0 0 $w $h
    Draw-Rect $g $C_Green 0 0 ($w - 1) ($h - 1) 1.0
    Fill-Rect $g $C_Green 0 0 4 $h
    Draw-Text $g (Get-MiniHudSummary) (Get-UiFont 'hud' 11.5 ([System.Drawing.FontStyle]::Bold)) $C_FgMain 12 0 ($w - 20) $h ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
})

$miniHudForm.Add_Click({
    $form.Show()
    $form.Activate()
    Update-MiniHudVisibility
    $canvas.Invalidate()
})

$toastForm.Add_Paint({
    param($sender, $e)
    $g = $e.Graphics
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $w = $toastForm.ClientSize.Width
    $h = $toastForm.ClientSize.Height
    Fill-Rect $g $C_BgChrome 0 0 $w $h
    Draw-Rect $g $C_Gold 0 0 ($w - 1) ($h - 1) 1.0
    Fill-Rect $g $C_Gold 0 0 4 $h
    Draw-Text $g $script:toastText (Get-UiFont 'hud' 12 ([System.Drawing.FontStyle]::Bold)) $C_GoldHi 14 0 ($w - 22) $h ([System.Drawing.StringAlignment]::Near) ([System.Drawing.StringAlignment]::Center)
})

function Get-VkForMenuHotkey([string]$Name) {
    switch ($Name) {
        'F1'     { return [uint32]0x70 }
        'F2'     { return [uint32]0x71 }
        'Insert' { return [uint32]0x2D }
        'Home'   { return [uint32]0x24 }
        default  { return [uint32]0x70 }
    }
}

function Unregister-AllOverlayHotkeys {
    if (-not $form.IsHandleCreated) { return }
    foreach ($id in $script:registeredHotkeys) {
        try { [void][ZarOverlayNative.NativeApi]::UnregisterHotKey($form.Handle, $id) } catch {}
    }
    $script:registeredHotkeys.Clear()
}

function Register-AllOverlayHotkeys {
    if ($isPreview -or (-not $form.IsHandleCreated)) { return }
    Unregister-AllOverlayHotkeys
    $hkVk = Get-VkForMenuHotkey ([string]$script:state['menu_hotkey'])
    if ([ZarOverlayNative.NativeApi]::RegisterHotKey($form.Handle, 100, [uint32]0, $hkVk)) {
        $script:registeredHotkeys.Add(100)
    }
    for ($n = 1; $n -le 8; $n++) {
        $vk = [uint32](0x30 + $n)
        if ([ZarOverlayNative.NativeApi]::RegisterHotKey($form.Handle, (100 + $n), [uint32]1, $vk)) {
            $script:registeredHotkeys.Add(100 + $n)
        }
    }
    if ([ZarOverlayNative.NativeApi]::RegisterHotKey($form.Handle, 109, [uint32]1, [uint32]0x30)) {
        $script:registeredHotkeys.Add(109)
    }
}

function Set-OverlayStatus([string]$Text, [string]$Kind = 'ok') {
    $script:statusText = $Text
    $script:statusKind = $Kind
}

function Apply-AndRefresh([string]$ToastMsg = '') {
    try {
        if (Test-ValidGameDir $script:gameDir) {
            Apply-TrainerState $script:gameDir $script:state
            Set-OverlayStatus 'Применено: баланс обновлён, игра подхватит изменения за 0.5 сек' 'ok'
        } else {
            Set-OverlayStatus 'Папка игры не указана: выберите Zombies-Arent-Real для записи изменений' 'warn'
        }
        if (-not [string]::IsNullOrWhiteSpace($ToastMsg)) {
            Show-OverlayToast $ToastMsg
        }
    } catch {
        Set-OverlayStatus ('Ошибка: ' + $_.Exception.Message) 'err'
        Show-OverlayToast ('Ошибка: ' + $_.Exception.Message)
    }
    $canvas.Invalidate()
    Update-MiniHudVisibility
}

function Resize-OverlayForScale {
    $newW = S 760
    $newH = S 540
    $cx = $form.Left + [int]($form.Width / 2)
    $cy = $form.Top + [int]($form.Height / 2)
    $form.ClientSize = New-Object System.Drawing.Size($newW, $newH)
    if (-not $isPreview) {
        $wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
        $nx = [System.Math]::Max(8, [System.Math]::Min($wa.Width - $newW - 8, $cx - [int]($newW / 2)))
        $ny = [System.Math]::Max(8, [System.Math]::Min($wa.Height - $newH - 8, $cy - [int]($newH / 2)))
        $form.Location = New-Object System.Drawing.Point($nx, $ny)
    }
    $canvas.Invalidate()
}

function Select-GameDirDialog {
    $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
    $fbd.Description = "Выберите папку с установленной игрой $GameTitle"
    $fbd.ShowNewFolderButton = $false
    if (-not [string]::IsNullOrWhiteSpace($script:gameDir) -and [System.IO.Directory]::Exists($script:gameDir)) {
        $fbd.SelectedPath = $script:gameDir
    }
    if ($fbd.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) {
        if (Test-ValidGameDir $fbd.SelectedPath) {
            $script:gameDir = [System.IO.Path]::GetFullPath($fbd.SelectedPath)
            $script:state = Load-SavedState $script:gameDir
            Init-Fonts
            Register-AllOverlayHotkeys
            Resize-OverlayForScale
            Set-OverlayStatus "Папка игры выбрана: $($script:gameDir)" 'ok'
            Show-OverlayToast 'Папка игры подключена'
        } else {
            Set-OverlayStatus 'В выбранной папке не найдены balance.ini и unlocks.ini' 'err'
        }
    }
    $fbd.Dispose()
    $canvas.Invalidate()
}

function Invoke-OverlayAction([string]$Action, [string]$Arg1 = '', [string]$Arg2 = '') {
    switch ($Action) {
        'tab' {
            $t = [int]$Arg1
            if ($t -ge 0 -and $t -le 3) {
                $script:activeTab = $t
                $script:focusIndex = 0
                $canvas.Invalidate()
            }
        }
        'hide' {
            $form.Hide()
            Update-MiniHudVisibility
        }
        'show' {
            $form.Show()
            $form.Activate()
            Update-MiniHudVisibility
            $canvas.Invalidate()
        }
        'exit' {
            $form.Close()
        }
        'browse_dir' {
            Select-GameDirDialog
        }
        'open_url' {
            Open-ExternalUrl $Arg1
        }
        'toggle' {
            if ($Arg1 -in $BoolFeatures) {
                $script:state[$Arg1] = -not ([bool]$script:state[$Arg1])
                $lblOn = if ($script:state[$Arg1]) { 'ВКЛ (0.5с)' } else { 'ВЫКЛ (0.5с)' }
                $disp = if ($FeatureDisplayNames.ContainsKey($Arg1)) { $FeatureDisplayNames[$Arg1] } else { $Arg1 }
                Apply-AndRefresh "$($disp): $lblOn"
            } elseif ($Arg1 -eq 'mini_hud') {
                Invoke-OverlayAction 'toggle_minihud'
            } elseif ($Arg1 -eq 'arsenal_power_mode') {
                $ci = [System.Array]::IndexOf($ArsenalPowerModes, [string]$script:state[$Arg1])
                Invoke-OverlayAction 'set' $Arg1 $ArsenalPowerModes[(($ci + 1) % $ArsenalPowerModes.Count)]
            } elseif ($Arg1 -eq 'arsenal_range_mode') {
                $ci = [System.Array]::IndexOf($ArsenalRangeModes, [string]$script:state[$Arg1])
                Invoke-OverlayAction 'set' $Arg1 $ArsenalRangeModes[(($ci + 1) % $ArsenalRangeModes.Count)]
            } elseif ($Arg1 -eq 'money_mode') {
                $ci = [System.Array]::IndexOf($MoneyModes, [string]$script:state[$Arg1])
                Invoke-OverlayAction 'set' $Arg1 $MoneyModes[(($ci + 1) % $MoneyModes.Count)]
            } elseif ($Arg1 -eq 'sp_mode') {
                $ci = [System.Array]::IndexOf($SpModes, [string]$script:state[$Arg1])
                Invoke-OverlayAction 'set' $Arg1 $SpModes[(($ci + 1) % $SpModes.Count)]
            } elseif ($Arg1 -eq 'horde_size_mode') {
                $ci = [System.Array]::IndexOf($HordeSizeModes, [string]$script:state[$Arg1])
                Invoke-OverlayAction 'set' $Arg1 $HordeSizeModes[(($ci + 1) % $HordeSizeModes.Count)]
            }
        }
        'set' {
            if ($Arg1 -eq 'menu_hotkey' -and ($Arg2 -in $MenuHotkeys)) {
                $script:state['menu_hotkey'] = $Arg2
                Register-AllOverlayHotkeys
                Save-UiSettingsOnly $script:gameDir $script:state
                Set-OverlayStatus "Клавиша меню изменена на $Arg2" 'ok'
                Show-OverlayToast "Клавиша меню: $Arg2"
                $canvas.Invalidate()
                Update-MiniHudVisibility
            } elseif ($Arg1 -eq 'ui_scale') {
                $scInt = [int]$Arg2
                if ($scInt -in $UiScales) {
                    $script:state['ui_scale'] = $scInt
                    Save-UiSettingsOnly $script:gameDir $script:state
                    Resize-OverlayForScale
                    Set-OverlayStatus "Масштаб окна установлен: $scInt%" 'ok'
                    Show-OverlayToast "Масштаб: $scInt%"
                }
            } elseif ($Arg1 -eq 'mini_hud') {
                $script:state['mini_hud'] = ($Arg2 -eq '1' -or $Arg2 -eq 'true')
                Save-UiSettingsOnly $script:gameDir $script:state
                Update-MiniHudVisibility
                $canvas.Invalidate()
            } elseif ($Arg1 -in $BoolFeatures) {
                $script:state[$Arg1] = ($Arg2 -eq '1' -or $Arg2 -eq 'true')
                Apply-AndRefresh "$($Arg1): $($script:state[$Arg1])"
            } elseif ($Arg1 -eq 'arsenal_power_mode' -and ($Arg2 -in $ArsenalPowerModes)) {
                $script:state[$Arg1] = $Arg2
                Apply-AndRefresh "Урон арсенала: $Arg2 (0.5с)"
            } elseif ($Arg1 -eq 'arsenal_range_mode' -and ($Arg2 -in $ArsenalRangeModes)) {
                $script:state[$Arg1] = $Arg2
                Apply-AndRefresh "Дальность обороны: $Arg2 (0.5с)"
            } elseif ($Arg1 -eq 'money_mode' -and ($Arg2 -in $MoneyModes)) {
                $script:state[$Arg1] = $Arg2
                Apply-AndRefresh "Бюджет этапа: $Arg2 (0.5с)"
            } elseif ($Arg1 -eq 'sp_mode' -and ($Arg2 -in $SpModes)) {
                $script:state[$Arg1] = $Arg2
                Apply-AndRefresh "Очки навыков: $Arg2 (0.5с)"
            } elseif ($Arg1 -eq 'horde_size_mode' -and ($Arg2 -in $HordeSizeModes)) {
                $script:state[$Arg1] = $Arg2
                Apply-AndRefresh "Размер волн орды: $Arg2% (0.5с)"
            }
        }
        'toggle_minihud' {
            $script:state['mini_hud'] = -not ([bool]$script:state['mini_hud'])
            Save-UiSettingsOnly $script:gameDir $script:state
            $stLbl = if ($script:state['mini_hud']) { 'ВКЛ' } else { 'ВЫКЛ' }
            Set-OverlayStatus "Мини-HUD: $stLbl" 'ok'
            Show-OverlayToast "Мини-HUD: $stLbl"
            $canvas.Invalidate()
            Update-MiniHudVisibility
        }
        'preset' {
            try {
                $script:state = Get-PresetState $Arg1 $script:state
                $pLabel = switch ($Arg1) {
                    'comfort' { 'Комфорт' }
                    'godmode' { 'Бог обороны' }
                    'sandbox' { 'Песочница' }
                    default   { 'Ванилла' }
                }
                Apply-AndRefresh "Пресет: $pLabel (0.5с)"
            } catch {
                Set-OverlayStatus ('Ошибка: ' + $_.Exception.Message) 'err'
                $canvas.Invalidate()
            }
        }
        'unlock_perks' {
            try {
                $added = Unlock-ProfilePerks $script:gameDir
                Set-OverlayStatus "Перки профиля обновлены (добавлено $added шт., бэкап сохранён)" 'ok'
                Show-OverlayToast "8 перков записаны в профиль (+$added)"
            } catch {
                Set-OverlayStatus ('Ошибка: ' + $_.Exception.Message) 'err'
            }
            $canvas.Invalidate()
        }
        'snapshot' {
            try {
                $sp = New-SaveSnapshot $script:gameDir
                $cnt = (Get-SaveSnapshots $script:gameDir).Count
                Set-OverlayStatus "Снимок сейва создан (всего $cnt шт.): $([System.IO.Path]::GetFileName($sp))" 'ok'
                Show-OverlayToast "Снимок сейва создан ($cnt шт.)"
            } catch {
                Set-OverlayStatus ('Ошибка: ' + $_.Exception.Message) 'err'
            }
            $canvas.Invalidate()
        }
        'restore_snapshot' {
            try {
                $res = Restore-LatestSaveSnapshot $script:gameDir
                Set-OverlayStatus "Снимок сейва восстановлен ($($res['count']) файлов)" 'ok'
                Show-OverlayToast "Снимок сейва восстановлен"
            } catch {
                Set-OverlayStatus ('Ошибка: ' + $_.Exception.Message) 'err'
            }
            $canvas.Invalidate()
        }
        'uninstall' {
            try {
                $n = Uninstall-Trainer $script:gameDir
                $script:state = Get-PresetState 'vanilla' $script:state
                if ($n -lt 0) {
                    Set-OverlayStatus 'Оригинальные файлы игры уже используются' 'ok'
                } else {
                    Set-OverlayStatus "Оригинальные файлы восстановлены ($n шт.), бэкап удалён" 'ok'
                    Show-OverlayToast "Оригинал игры восстановлен ($n файлов)"
                }
            } catch {
                Set-OverlayStatus ('Ошибка: ' + $_.Exception.Message) 'err'
            }
            $canvas.Invalidate()
            Update-MiniHudVisibility
        }
    }
}

function Capture-CanvasPng([string]$OutPng) {
    $outDir = [System.IO.Path]::GetDirectoryName([System.IO.Path]::GetFullPath($OutPng))
    if (-not [string]::IsNullOrWhiteSpace($outDir) -and (-not [System.IO.Directory]::Exists($outDir))) {
        [void][System.IO.Directory]::CreateDirectory($outDir)
    }
    $w = S 760
    $h = S 540
    $bmp = New-Object System.Drawing.Bitmap($w, $h)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    try {
        Render-TerminalCanvas $g $w $h
        $bmp.Save($OutPng, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $g.Dispose()
        $bmp.Dispose()
    }
}

# Canvas Paint & Mouse handlers
$canvas.Add_Paint({
    param($sender, $e)
    Render-TerminalCanvas $e.Graphics $canvas.ClientSize.Width $canvas.ClientSize.Height
})

$canvas.Add_MouseDown({
    param($sender, $e)
    if ($e.Button -ne [System.Windows.Forms.MouseButtons]::Left) { return }
    # Check clickable regions first
    for ($r = $script:hitRegions.Count - 1; $r -ge 0; $r--) {
        $reg = $script:hitRegions[$r]
        if ($reg.rect.Contains($e.Location)) {
            Invoke-OverlayAction $reg.action $reg.arg1 $reg.arg2
            return
        }
    }
    # Dragging by header area
    if ($e.Y -le (S 64)) {
        $script:dragging = $true
        $script:dragOffset = New-Object System.Drawing.Point($e.X, $e.Y)
    }
})

$canvas.Add_MouseMove({
    param($sender, $e)
    if ($script:dragging) {
        $screenPt = $canvas.PointToScreen($e.Location)
        $form.Location = New-Object System.Drawing.Point(($screenPt.X - $script:dragOffset.X), ($screenPt.Y - $script:dragOffset.Y))
        return
    }
    $newHover = ''
    for ($r = $script:hitRegions.Count - 1; $r -ge 0; $r--) {
        if ($script:hitRegions[$r].rect.Contains($e.Location)) {
            $newHover = [string]$script:hitRegions[$r].id
            break
        }
    }
    if ($newHover -ne $script:hoverId) {
        $script:hoverId = $newHover
        $canvas.Cursor = if ([string]::IsNullOrEmpty($newHover)) { [System.Windows.Forms.Cursors]::Default } else { [System.Windows.Forms.Cursors]::Hand }
        $canvas.Invalidate()
    }
})

$canvas.Add_MouseUp({
    $script:dragging = $false
})

# Keyboard & Gamepad navigation helper
function Get-TabRowCount([int]$TabIdx) {
    if ($TabIdx -eq 0) { return 6 }
    if ($TabIdx -eq 1) { return 6 }
    if ($TabIdx -eq 2) { return 8 }
    return 0
}

function Step-FocusedRow([int]$Delta) {
    $maxRows = Get-TabRowCount $script:activeTab
    if ($maxRows -le 0) { return }
    $script:focusIndex = ($script:focusIndex + $Delta + $maxRows) % $maxRows
    $canvas.Invalidate()
}

function Activate-FocusedRow([int]$HorizDelta = 0) {
    if ($script:activeTab -eq 0 -and $script:focusIndex -lt $Tab0Items.Count) {
        Invoke-OverlayAction 'toggle' $Tab0Items[$script:focusIndex].key
    } elseif ($script:activeTab -eq 1 -and $script:focusIndex -lt $Tab1Items.Count) {
        $it = $Tab1Items[$script:focusIndex]
        if ($it.kind -eq 'seg') {
            $vals = $it.vals
            $curIdx = [System.Array]::IndexOf($vals, [string]$script:state[$it.key])
            if ($curIdx -lt 0) { $curIdx = 0 }
            $step = if ($HorizDelta -ne 0) { $HorizDelta } else { 1 }
            $nextIdx = ($curIdx + $step + $vals.Count) % $vals.Count
            Invoke-OverlayAction 'set' $it.key $vals[$nextIdx]
        } elseif ($HorizDelta -eq 0) {
            Invoke-OverlayAction 'toggle' $it.key
        }
    } elseif ($script:activeTab -eq 2) {
        if ($script:focusIndex -lt 3) {
            $it = $Tab2SegItems[$script:focusIndex]
            $vals = $it.vals
            $curIdx = [System.Array]::IndexOf($vals, [string]$script:state[$it.key])
            if ($curIdx -lt 0) { $curIdx = 0 }
            $step = if ($HorizDelta -ne 0) { $HorizDelta } else { 1 }
            $nextIdx = ($curIdx + $step + $vals.Count) % $vals.Count
            Invoke-OverlayAction 'set' $it.key $vals[$nextIdx]
        } elseif ($script:focusIndex -eq 3 -and $HorizDelta -eq 0) { Invoke-OverlayAction 'toggle' 'no_mutations' }
        elseif ($script:focusIndex -eq 4 -and $HorizDelta -eq 0) { Invoke-OverlayAction 'toggle' 'fast_evac' }
        elseif ($script:focusIndex -eq 5 -and $HorizDelta -eq 0) { Invoke-OverlayAction 'toggle' 'edge_spawns_safe' }
        elseif ($script:focusIndex -eq 6 -and $HorizDelta -eq 0) { Invoke-OverlayAction 'toggle' 'easy_badges' }
        elseif ($script:focusIndex -eq 7 -and $HorizDelta -eq 0) { Invoke-OverlayAction 'toggle' 'unlock_all_arsenal' }
    }
}

$form.Add_KeyDown({
    param($sender, $e)
    switch ($e.KeyCode) {
        ([System.Windows.Forms.Keys]::Escape) { Invoke-OverlayAction 'hide'; $e.Handled = $true }
        ([System.Windows.Forms.Keys]::Up)     { Step-FocusedRow -1; $e.Handled = $true }
        ([System.Windows.Forms.Keys]::Down)   { Step-FocusedRow 1; $e.Handled = $true }
        ([System.Windows.Forms.Keys]::Left)   { Activate-FocusedRow -1; $e.Handled = $true }
        ([System.Windows.Forms.Keys]::Right)  { Activate-FocusedRow 1; $e.Handled = $true }
        ([System.Windows.Forms.Keys]::Space)  { Activate-FocusedRow 0; $e.Handled = $true }
        ([System.Windows.Forms.Keys]::Enter)  { Activate-FocusedRow 0; $e.Handled = $true }
        ([System.Windows.Forms.Keys]::Tab)    { Invoke-OverlayAction 'tab' ([string](($script:activeTab + 1) % 4)); $e.Handled = $true }
    }
})

# Global Hotkey callback (WM_HOTKEY)
$hotkeyHandler = [System.Action[int]]{
    param([int]$id)
    if ($id -eq 100) {
        if ($form.Visible) { Invoke-OverlayAction 'hide' } else { Invoke-OverlayAction 'show' }
    } elseif ($id -eq 101) { Invoke-OverlayAction 'toggle' 'invulnerable_walls' }
    elseif ($id -eq 102) { Invoke-OverlayAction 'toggle' 'infinite_ammo' }
    elseif ($id -eq 103) { Invoke-OverlayAction 'toggle' 'fast_abilities' }
    elseif ($id -eq 104) { Invoke-OverlayAction 'toggle' 'weak_horde' }
    elseif ($id -eq 105) { Invoke-OverlayAction 'toggle' 'slow_horde' }
    elseif ($id -eq 106) { Invoke-OverlayAction 'toggle' 'free_defense' }
    elseif ($id -eq 107) { Invoke-OverlayAction 'toggle' 'no_mutations' }
    elseif ($id -eq 108) { Invoke-OverlayAction 'toggle' 'fast_evac' }
    elseif ($id -eq 109) { Invoke-OverlayAction 'preset' 'vanilla' }
}
$form.add_HotkeyPressed($hotkeyHandler)

# Render preview mode: saves tab0.png..tab3.png cleanly and exits
if ($isPreview) {
    $outTarget = $previewOut.Trim().Trim('"')
    if ($outTarget.EndsWith('.png', [System.StringComparison]::OrdinalIgnoreCase)) {
        $script:activeTab = 0
        Capture-CanvasPng $outTarget
        Write-Host "Preview saved: $outTarget"
    } else {
        if (-not [System.IO.Directory]::Exists($outTarget)) {
            [void][System.IO.Directory]::CreateDirectory($outTarget)
        }
        for ($t = 0; $t -lt 4; $t++) {
            $script:activeTab = $t
            $script:focusIndex = 0
            $pngPath = [System.IO.Path]::Combine($outTarget, "tab$t.png")
            Capture-CanvasPng $pngPath
            Write-Host "Preview saved: $pngPath"
        }
    }
    $form.Dispose()
    $miniHudForm.Dispose()
    $toastForm.Dispose()
    exit 0
}

# Process watcher timer (2s)
$procTimer = New-Object System.Windows.Forms.Timer
$procTimer.Interval = 2000
$procTimer.Add_Tick({
    $nowRun = Check-GameRunning
    if ($nowRun -ne $script:gameRunning) {
        $script:gameRunning = $nowRun
        $canvas.Invalidate()
    }
})

# XInput gamepad polling timer (50ms)
$padTimer = New-Object System.Windows.Forms.Timer
$padTimer.Interval = 50
$padTimer.Add_Tick({
    $btns = [ZarOverlayNative.NativeApi]::PollGamepadButtons()
    $prev = $script:prevPadButtons
    $script:prevPadButtons = $btns
    $newlyPressed = $btns -band (-bnot $prev)
    if ($newlyPressed -eq 0) { return }
    # L3 (0x0040) + R3 (0x0080)
    $l3r3Now = (($btns -band 0x00C0) -eq 0x00C0)
    $l3r3Prev = (($prev -band 0x00C0) -eq 0x00C0)
    if ($l3r3Now -and (-not $l3r3Prev)) {
        if ($form.Visible) { Invoke-OverlayAction 'hide' } else { Invoke-OverlayAction 'show' }
        return
    }
    if (-not $form.Visible) { return }
    if (($newlyPressed -band 0x0100) -ne 0) { Invoke-OverlayAction 'tab' ([string](($script:activeTab + 3) % 4)) }
    elseif (($newlyPressed -band 0x0200) -ne 0) { Invoke-OverlayAction 'tab' ([string](($script:activeTab + 1) % 4)) }
    elseif (($newlyPressed -band 0x0001) -ne 0) { Step-FocusedRow -1 }
    elseif (($newlyPressed -band 0x0002) -ne 0) { Step-FocusedRow 1 }
    elseif (($newlyPressed -band 0x0004) -ne 0) { Activate-FocusedRow -1 }
    elseif (($newlyPressed -band 0x0008) -ne 0) { Activate-FocusedRow 1 }
    elseif (($newlyPressed -band 0x1000) -ne 0) { Activate-FocusedRow 0 }
    elseif (($newlyPressed -band 0x2000) -ne 0) { Invoke-OverlayAction 'hide' }
})

# QA Bridge timer (250ms, polls neoru_qa_cmd.txt in game dir)
$qaTimer = New-Object System.Windows.Forms.Timer
$qaTimer.Interval = 250
$qaTimer.Add_Tick({
    $qaRoot = if (Test-ValidGameDir $script:gameDir) { $script:gameDir } else { $PSScriptRoot }
    $qaPath = [System.IO.Path]::Combine($qaRoot, $QaCmdFileName)
    if (-not [System.IO.File]::Exists($qaPath)) { return }
    $lines = @()
    try {
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        $rawTxt = [System.IO.File]::ReadAllText($qaPath, $utf8)
        [System.IO.File]::Delete($qaPath)
        $lines = $rawTxt.Replace("`r`n", "`n").Replace("`r", "`n").Split("`n")
    } catch {
        return
    }
    foreach ($ln in $lines) {
        $cmdLine = $ln.Trim()
        if ([string]::IsNullOrEmpty($cmdLine)) { continue }
        $spIdx = $cmdLine.IndexOf(' ')
        $verb = if ($spIdx -gt 0) { $cmdLine.Substring(0, $spIdx).ToUpperInvariant() } else { $cmdLine.ToUpperInvariant() }
        $rest = if ($spIdx -gt 0) { $cmdLine.Substring($spIdx + 1).Trim() } else { '' }
        switch ($verb) {
            'SHOW'             { Invoke-OverlayAction 'show' }
            'HIDE'             { Invoke-OverlayAction 'hide' }
            'TAB'              { Invoke-OverlayAction 'tab' $rest }
            'PRESET'           { Invoke-OverlayAction 'preset' $rest }
            'TOGGLE'           { Invoke-OverlayAction 'toggle' $rest }
            'SET' {
                $parts = $rest.Split([char[]]@(' '), 2, [System.StringSplitOptions]::RemoveEmptyEntries)
                if ($parts.Length -eq 2) { Invoke-OverlayAction 'set' $parts[0] $parts[1] }
            }
            'SCALE'            { Invoke-OverlayAction 'set' 'ui_scale' $rest }
            'MINIHUD'          { Invoke-OverlayAction 'set' 'mini_hud' $rest }
            'TOAST'            { Show-OverlayToast $rest }
            'SNAPSHOT'         { Invoke-OverlayAction 'snapshot' }
            'RESTORE_SNAPSHOT' { Invoke-OverlayAction 'restore_snapshot' }
            'UNLOCK_PERKS'     { Invoke-OverlayAction 'unlock_perks' }
            'CAPTURE'          { if (-not [string]::IsNullOrWhiteSpace($rest)) { Capture-CanvasPng $rest } }
            'DUMP_STATE' {
                if (-not [string]::IsNullOrWhiteSpace($rest)) {
                    $utf8 = New-Object System.Text.UTF8Encoding($false)
                    $dump = [ordered]@{
                        version         = $ModVersion
                        game_version    = $GameVersion
                        game_dir        = $script:gameDir
                        game_running    = $script:gameRunning
                        visible         = $form.Visible
                        active_tab      = $script:activeTab
                        active_count    = (Get-ActiveFeatureCount $script:state)
                        snapshots_count = $(if (Test-ValidGameDir $script:gameDir) { (Get-SaveSnapshots $script:gameDir).Count } else { 0 })
                        state           = $script:state
                    }
                    Write-FileBytesAtomic $rest ($utf8.GetBytes(($dump | ConvertTo-Json -Depth 6)))
                }
            }
            'EXIT'             { $form.Close(); return }
        }
    }
})

$form.Add_Shown({
    Register-AllOverlayHotkeys
    $procTimer.Start()
    $padTimer.Start()
    $qaTimer.Start()
    $canvas.Invalidate()
})

$form.Add_FormClosing({
    $procTimer.Stop()
    $padTimer.Stop()
    $qaTimer.Stop()
    $toastTimer.Stop()
    Unregister-AllOverlayHotkeys
    $miniHudForm.Hide()
    $toastForm.Hide()
})

[void][System.Windows.Forms.Application]::Run($form)

$procTimer.Dispose()
$padTimer.Dispose()
$qaTimer.Dispose()
$toastTimer.Dispose()
$miniHudForm.Dispose()
$toastForm.Dispose()
foreach ($fk in $script:fontCache.Keys) { try { $script:fontCache[$fk].Dispose() } catch {} }
$script:pfc.Dispose()
$form.Dispose()
