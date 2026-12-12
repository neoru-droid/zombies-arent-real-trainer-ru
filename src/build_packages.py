"""Zero-EXE package builder and validator for Zombies Aren't Real Mod-Menu v2.0."""

from __future__ import annotations

import argparse
from dataclasses import dataclass
from pathlib import Path
import re
import shutil
import zipfile

try:
    from .zar_trainer_core import GAME_VERSION, MOD_VERSION
except ImportError:  # pragma: no cover
    from zar_trainer_core import GAME_VERSION, MOD_VERSION

PACKAGE_NAMES = (
    f"ZombiesArentReal-ModMenu-RU-v{MOD_VERSION}.zip",
)

LEGACY_V1_ZIPS = (
    "ZombiesArentReal-Trainer-RU-v1.0.zip",
    "ZombiesArentReal-CheatMod-v1.0.zip",
    "ZombiesArentReal-Trainer-RU-v2.0.zip",
    "ZombiesArentReal-CheatMod-RU-v2.0.zip",
    "ZombiesArentReal-ModMenu-RU-v2.1.zip",
    "ZombiesArentReal-CheatTable-RU-v2.0.zip",
    "ZombiesArentReal_RU_v2.0.CT",
)

EXPECTED_MEMBERS = (
    "ZombiesArentReal-Trainer.bat",
    "ZombiesArentReal-Trainer.ps1",
    "Tactical_HUD.ttf",
    "Tactical_HUD-OFL.txt",
    "install-steamdeck.sh",
    "README_RU.txt",
)

FORBIDDEN_EXTENSIONS = (".exe", ".dll", ".url", ".html", ".htm")

FORBIDDEN_README_RE = re.compile(
    r"[\u2014\u2013]|cloudtips|NEO1\.|чит-мод|телеметри|без\s+\.exe|бесплатно[\s,/]+без\s+регистрац|бесплатно[\s,/]+без\s+подписк|"
    r"достижени[яй]\s+в\s+steam|безопасность\s+и\s+честность|прозрачные\s+пакеты|"
    r"побайтно\s+восстанавлива|в\s+штатном\s+режиме|чистый\s+интерфейс|простое\s+удаление|"
    r"вычит|добровольц",
    flags=re.IGNORECASE,
)

FIXED_ZIP_TIME = (2026, 12, 12, 12, 0, 0)


@dataclass(frozen=True)
class PackageEntry:
    arcname: str
    data: bytes
    mode: int


def render_readme_ru() -> str:
    return (
        f"Zombies Aren't Real - Мод-меню v{MOD_VERSION} «Штабной терминал Обороны»\n"
        f"Под патч {GAME_VERSION}\n"
        "\n"
        "Живой игровой оверлей поверх Zombies Aren't Real на русском языке без сторонних программ и без Cheat Engine.\n"
        "Сделал его под патч 0.46.6: 20 переключателей баланса, 4 пресета, 8 перков в профиль и снимки сейвов.\n"
        "Все правки balance.ini игра подхватывает на лету за 0.5 секунды прямо во время планирования или после нажатия «Заново».\n"
        "\n"
        "Установка и запуск (Windows 10 / 11):\n"
        "1. Распакуй весь архив в любую папку (не запускай прямо из ZIP).\n"
        "2. Запусти ZombiesArentReal-Trainer.bat - откроется окно «Штабной терминал Обороны» поверх игры.\n"
        "3. Если игра стоит в нестандартной папке, нажми «ВЫБРАТЬ ПАПКУ» и укажи Zombies-Arent-Real.\n"
        "4. Включай нужные пункты мышкой, горячими клавишами или геймпадом.\n"
        "5. Чтобы вернуть исходные файлы игры, открой вкладку «СИСТЕМА» и нажми «ВЕРНУТЬ ОРИГИНАЛ ИГРЫ»\n"
        "   (либо запусти ZombiesArentReal-Trainer.bat --uninstall). Бэкап хранится отдельно в trainer_backup_orig\n"
        "   и не конфликтует с русификатором текста (ru_backup_orig).\n"
        "\n"
        "Запуск на Steam Deck и Linux (Proton):\n"
        "1. Распакуй архив целиком в отдельную папку.\n"
        "2. Открой терминал и запусти: sh install-steamdeck.sh\n"
        "   Поддерживаются флаги --preset comfort|godmode|sandbox|vanilla, --unlock-perks, --snapshot,\n"
        "   --restore-snapshot, --reset, --uninstall и --status.\n"
        "\n"
        "Горячие клавиши и геймпад:\n"
        "- F1 (можно переключить на F2, Insert или Home во вкладке «СИСТЕМА») - показать или скрыть оверлей\n"
        "- Alt+1 .. Alt+6 - стены, боезапас, быстрые способности, слабая орда, замедление, бесплатная оборона\n"
        "- Alt+7 / Alt+8 - без мутаций и мош-питов / быстрая эвакуация мирных жителей\n"
        "- Alt+0 - мгновенный сброс всех 20 параметров к обычным правилам\n"
        "- Геймпад XInput: L3+R3 открыть/скрыть, LB/RB вкладки, крестовина и A/B управление\n"
        "\n"
        "Все 20 функций по вкладкам:\n"
        "1. БОЙ И ОБОРОНА:\n"
        "   - Неуязвимые стены и мгновенная стройка (999 999 HP, без износа от орды и взрывных зомби)\n"
        "   - Бесконечный боезапас и перезарядка 0.05с для всех 11 видов башен и техники\n"
        "   - Быстрые боевые способности (откат 3с, готовность со старта и прилёт 0.5с для всех 19 ударов)\n"
        "   - Слабая орда (0.1 HP у зомби, мутантов и гигантов, снятие щитов)\n"
        "   - Замедление орды до 30% скорости и замедление пловцов в воде\n"
        "   - Бесплатная оборона и 99 безопасных зон до 100% площади карты\n"
        "2. АРСЕНАЛ И УДАРЫ:\n"
        "   - Урон и темп стрельбы арсенала (x1 / x2 / x5 / x10 для всех 11 типов башен и техники)\n"
        "   - Дальность стрельбы обороны (x1 / x1.5 / x2 / МАКС x4)\n"
        "   - Мега-супероружие (Ядерка с задержкой 1с и радиусом x1.5, AC-130 на 180с, ракеты и заряды x5)\n"
        "   - Супер-лекарство (радиус x3, длительность 45с) и двойные бонусы банков, госпиталей и радио\n"
        "   - Защита мирных от огня своих башен на всех сложностях, включая Ультрахардкор\n"
        "   - Мгновенный подрыв мостов с 1 выстрела\n"
        "3. ОРДА И КАМПАНИЯ:\n"
        "   - Бюджет планирования этапа (x1 / x2 / x5 / +$50 000)\n"
        "   - Очки навыков оснащения (x1 / x2 / x5 / +50 ОН)\n"
        "   - Режиссёр орды: размер волн (25% / 50% / 100% / 200%)\n"
        "   - Без мутаций и мош-питов (Alt+7)\n"
        "   - Быстрая эвакуация мирных жителей (Alt+8)\n"
        "   - Очаги только с краёв карты\n"
        "   - Лёгкие Рубиновые медали (победа с 0.1%, Рубин с 1% выживших)\n"
        "   - Полный арсенал (все 51 пункт из unlocks.ini со старта) + кнопка записи 8 перков в профиль\n"
        "4. СИСТЕМА:\n"
        "   - 4 пресета в один клик: «Комфорт», «Бог обороны», «Песочница», «Ванилла»\n"
        "   - Выбор клавиши меню, масштаб 85% / 100% / 120% и компактный Мини-HUD\n"
        "   - Снимки сохранений steam_cloud (создать и откатить в один клик) и полный возврат оригиналов\n"
        "\n"
        f"Чем Мод-меню v{MOD_VERSION} отличается от таблицы Cheat Engine (.CT):\n"
        "- Таблица .CT даёт 5 базовых функций и требует установленного Cheat Engine.\n"
        f"- Мод-меню v{MOD_VERSION} даёт все 20 функций, 4 пресета, 8 перков профиля, снимки сейвов, наглядный оверлей\n"
        "  с масштабированием и поддержкой геймпада, работает без Cheat Engine и обновляется за 0.5 секунды.\n"
        "\n"
        "Ссылки и обновления под патчи:\n"
        "- Страница игры (скриншоты и свежие версии): https://neoru-droid.github.io/games/zombies-arent-real/\n"
        "- Boosty (релизы и поддержка): https://boosty.to/cd_tixo\n"
        "- Все переводы и моды: https://neoru-droid.github.io/\n"
        "- Telegram (анонсы и фиксы под патчи): https://t.me/neoru_droid\n"
        "- Исходный код на GitHub: https://github.com/neoru-droid/zombies-arent-real-trainer-ru\n"
    )


def _archive_legacy_v1_zips(dist_dir: Path) -> list[str]:
    archive_dir = dist_dir / "archive_legacy"
    moved: list[str] = []
    for name in LEGACY_V1_ZIPS:
        src = dist_dir / name
        if src.is_file():
            archive_dir.mkdir(parents=True, exist_ok=True)
            dst = archive_dir / name
            if dst.exists():
                dst.unlink()
            shutil.move(str(src), str(dst))
            moved.append(name)
    return moved


def _resolve_font_path(project_root: Path, filename: str) -> Path:
    local = project_root / "installer_src" / "fonts" / filename
    if local.is_file():
        return local
    fallback = Path("/Users/konstantin/Documents/zombies-arent-real-ru/dist/fonts") / filename
    if fallback.is_file():
        return fallback
    raise FileNotFoundError(f"Font asset not found: {filename}")


def _collect_entries(project_root: Path) -> list[PackageEntry]:
    inst_dir = project_root / "installer_src"
    readme_bytes = render_readme_ru().replace("\r\n", "\n").replace("\n", "\r\n").encode("utf-8")
    return [
        PackageEntry("ZombiesArentReal-Trainer.bat", (inst_dir / "ZombiesArentReal-Trainer.bat").read_bytes(), 0o100644),
        PackageEntry("ZombiesArentReal-Trainer.ps1", (inst_dir / "ZombiesArentReal-Trainer.ps1").read_bytes(), 0o100644),
        PackageEntry("Tactical_HUD.ttf", _resolve_font_path(project_root, "Tactical_HUD.ttf").read_bytes(), 0o100644),
        PackageEntry("Tactical_HUD-OFL.txt", _resolve_font_path(project_root, "Tactical_HUD-OFL.txt").read_bytes(), 0o100644),
        PackageEntry("install-steamdeck.sh", (inst_dir / "install-steamdeck.sh").read_bytes(), 0o100755),
        PackageEntry("README_RU.txt", readme_bytes, 0o100644),
    ]


def _write_deterministic_zip(zip_path: Path, entries: list[PackageEntry]) -> None:
    zip_path.parent.mkdir(parents=True, exist_ok=True)
    tmp_path = zip_path.parent / f".{zip_path.name}.tmp"
    try:
        with zipfile.ZipFile(tmp_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
            for item in entries:
                info = zipfile.ZipInfo(item.arcname, date_time=FIXED_ZIP_TIME)
                info.compress_type = zipfile.ZIP_DEFLATED
                info.create_system = 3
                info.external_attr = item.mode << 16
                zf.writestr(info, item.data)
        tmp_path.replace(zip_path)
    finally:
        tmp_path.unlink(missing_ok=True)


def _assert_crlf_only(raw: bytes, label: str) -> None:
    if b"\r\n" not in raw or b"\n" in raw.replace(b"\r\n", b""):
        raise ValueError(f"{label} must use CRLF line endings")


def validate_package_zip(zip_path: Path) -> None:
    with zipfile.ZipFile(zip_path, "r") as zf:
        infos = {info.filename: info for info in zf.infolist()}
        for name in infos:
            if name.lower().endswith(FORBIDDEN_EXTENSIONS):
                raise ValueError(f"Forbidden file type inside {zip_path.name}: {name}")
        if set(infos.keys()) != set(EXPECTED_MEMBERS):
            raise ValueError(f"Unexpected members in {zip_path.name}: {sorted(infos.keys())}")
        if (infos["install-steamdeck.sh"].external_attr >> 16) != 0o100755:
            raise ValueError("install-steamdeck.sh must have 0755 permissions inside zip")
        ps1_raw = zf.read("ZombiesArentReal-Trainer.ps1")
        if not ps1_raw.startswith(b"\xef\xbb\xbf"):
            raise ValueError("ZombiesArentReal-Trainer.ps1 must have UTF-8 BOM inside zip")
        _assert_crlf_only(ps1_raw, "ZombiesArentReal-Trainer.ps1")
        bat_raw = zf.read("ZombiesArentReal-Trainer.bat")
        if bat_raw.startswith(b"\xef\xbb\xbf"):
            raise ValueError("ZombiesArentReal-Trainer.bat must NOT have UTF-8 BOM inside zip")
        _assert_crlf_only(bat_raw, "ZombiesArentReal-Trainer.bat")
        readme_text = zf.read("README_RU.txt").decode("utf-8")
        hit = FORBIDDEN_README_RE.search(readme_text)
        if hit is not None:
            raise ValueError(f"Forbidden token {hit.group(0)!r} found in README_RU.txt")


def build_all_packages(project_root: Path, dist_dir: Path | None = None) -> dict[str, object]:
    target_dist = dist_dir if dist_dir is not None else (project_root / "dist")
    target_dist.mkdir(parents=True, exist_ok=True)
    archived = _archive_legacy_v1_zips(target_dist)
    entries = _collect_entries(project_root)
    built: dict[str, int] = {}
    for pkg_name in PACKAGE_NAMES:
        out_zip = target_dist / pkg_name
        _write_deterministic_zip(out_zip, entries)
        validate_package_zip(out_zip)
        built[pkg_name] = out_zip.stat().st_size
    return {"archived": archived, "built": built, "dist_dir": str(target_dist)}


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Build zero-EXE v2.0 Mod-Menu packages")
    parser.add_argument("--project-root", default=str(Path(__file__).resolve().parents[1]))
    parser.add_argument("--dist-dir", default="")
    args = parser.parse_args(argv)
    root = Path(args.project_root).resolve()
    dist = Path(args.dist_dir).resolve() if args.dist_dir else None
    summary = build_all_packages(root, dist)
    print(f"Built packages in {summary['dist_dir']}:")
    for name, size in summary["built"].items():  # type: ignore[union-attr]
        print(f"  - {name} ({size} bytes)")
    if summary["archived"]:
        print(f"Archived legacy v1.0 zips: {', '.join(summary['archived'])}")  # type: ignore[arg-type]
    return 0


if __name__ == "__main__":  # pragma: no cover
    raise SystemExit(main())
