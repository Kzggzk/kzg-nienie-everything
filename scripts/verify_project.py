#!/usr/bin/env python3
"""
NieNie Everything (捏捏万物 · com.kzg.nienie) Static, StoreKit 2, Privacy, Concurrency & CI Verifier.

Enforces:
- Zero force unwraps (!), zero try!, zero as!, zero CoreHaptics / CHHapticEngine,
  zero UITabBar.appearance(), zero .safeAreaInset, zero UIScreen.main,
  zero Dictionary(uniqueKeysWithValues:), zero NavigationView / .navigationBarHidden(),
  zero TODO:/FIXME: stubs in production targets (Sources/, Shared/, Widget/)
- Zero hardcoded API keys, private keys, or leaked secrets across all repository files
- Strict Shared/ isolation (Foundation-only: no SwiftUI/UIKit/WidgetKit/SceneKit/AVFoundation/CoreHaptics)
  and strict NieNieWidget target isolation (compiles ONLY Widget/ + Shared/, never imports
  SceneKit/AVFoundation/CoreHaptics and never references Sources/-only types)
- PrivacyInfo.xcprivacy strictly CA92.1 UserDefaults only (zero tracking, zero collected data)
- Valid Resources/NieNieStoreKit.storekit JSON with exact 23 Non-Consumable IAP SKUs:
  22 x $0.99 premium specimens (com.kzg.nienie.item.<id>) + 1 x $4.99 Complete Vault Pass
  (com.kzg.nienie.vault.all) with bilingual en_US & zh_CN displayName/description
- Valid Info.plist (nienie:// scheme, ITSAppUsesNonExemptEncryption=false, iPhone+iPad orientations,
  UIApplicationSupportsIndirectInputEvents=true, NSPhotoLibraryAddUsageDescription),
  Widget/Info.plist (com.apple.widgetkit-extension), minimal empty entitlements,
  Assets.xcassets JSON, and exact 1024x1024 8-bit opaque RGB AppIcon-1024.png (no alpha / tRNS)
- Balanced Swift delimiters ({ } ( ) [ ]), valid .frame() overloads, and @MainActor discipline
- Valid YAML syntax on project.yml (clean x.xx MARKETING_VERSION & positive integer
  CURRENT_PROJECT_VERSION) and .github/workflows/ios-ci.yml (opt-in inputs all default false)
- bash -n syntax check on every CI workflow run block and standalone .sh script
- python3 -m py_compile on all repository Python scripts
- Bilingual App Store metadata character limit checks (en-US & zh-Hans)
- --bootstrap flag allowing peer-owned directories to be absent during scaffolding
"""

from __future__ import annotations

import argparse
import json
import os
import plistlib
import re
import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

ROOT = Path(__file__).resolve().parent.parent

SKIP_DIRS = {
    ".git",
    "build",
    "DerivedData",
    ".ci_artifacts",
    "__pycache__",
    "NieNieEverything.xcodeproj",
    ".asc",
}

BINARY_SUFFIXES = {
    ".png",
    ".jpg",
    ".jpeg",
    ".gif",
    ".webp",
    ".ico",
    ".icns",
    ".pdf",
    ".zip",
    ".ipa",
    ".p12",
    ".mobileprovision",
    ".ttf",
    ".otf",
    ".woff",
    ".woff2",
    ".mp4",
    ".mov",
    ".wav",
    ".mp3",
    ".pyc",
    ".scn",
    ".usdz",
}

COMMON_STANDARD_TYPE_NAMES = {
    "CodingKeys",
    "Coordinator",
    "Entry",
    "Body",
    "Configuration",
    "Context",
    "ID",
    "RawValue",
    "Element",
    "Value",
    "Key",
    "State",
    "Action",
    "View",
}

EXPECTED_PREMIUM_SPECIMEN_IDS: Tuple[str, ...] = (
    "frozen_strawberry",
    "frozen_blueberry_cluster",
    "frozen_passionfruit",
    "arctic_icicle_prism",
    "frozen_honey_jelly",
    "kohakutou_crystal",
    "caramel_macaron",
    "flaky_croissant",
    "dark_cacao_crunch",
    "freeze_dried_mango",
    "gym_chalk_block",
    "eggshell_porcelain",
    "rose_quartz_geode",
    "wet_terracotta_clay",
    "lavender_artisan_soap",
    "chilled_cucumber",
    "honeycrisp_apple",
    "dried_lotus_pod",
    "roasted_macadamia",
    "molten_wax_seal",
    "crunchy_floam_slime",
    "floral_dry_foam",
)

EXPECTED_VAULT_PRODUCT_ID = "com.kzg.nienie.vault.all"


class VerificationReport:
    def __init__(self) -> None:
        self.passed: List[str] = []
        self.warnings: List[str] = []
        self.errors: List[str] = []

    def ok(self, msg: str) -> None:
        self.passed.append(msg)

    def warn(self, msg: str) -> None:
        self.warnings.append(msg)

    def fail(self, msg: str) -> None:
        self.errors.append(msg)


def parse_yaml_file(path: Path) -> Tuple[Optional[Any], Optional[str]]:
    """Parse YAML using PyYAML if available, falling back to Ruby stdlib YAML (macOS + Linux)."""
    try:
        import yaml  # type: ignore

        with path.open("r", encoding="utf-8") as f:
            return yaml.safe_load(f), None
    except ModuleNotFoundError:
        pass
    except Exception as exc:
        return None, str(exc)

    ruby = shutil.which("ruby")
    if ruby:
        script = (
            "require 'date'; require 'yaml'; require 'json'; "
            "data = YAML.safe_load(File.read(ARGV[0]), permitted_classes: [Date, Time], aliases: true); "
            "puts JSON.generate(data)"
        )
        res = subprocess.run([ruby, "-e", script, str(path)], capture_output=True, text=True)
        if res.returncode != 0:
            return None, (res.stderr or res.stdout).strip()
        try:
            return json.loads(res.stdout), None
        except Exception as exc:
            return None, f"Ruby YAML->JSON decode error: {exc}"

    return None, "Neither PyYAML nor ruby is available to validate YAML syntax"


def strip_swift_comments_and_strings(source: str) -> Tuple[str, List[str]]:
    """
    Swift lexer returning code with comments & string literal interiors blanked out,
    while checking balanced quotes and preserving line numbers and \\(...) interpolation code.
    """
    out: List[str] = []
    errors: List[str] = []
    i = 0
    n = len(source)
    line = 1

    while i < n:
        ch = source[i]
        nxt = source[i + 1] if i + 1 < n else ""

        # Line comment
        if ch == "/" and nxt == "/":
            while i < n and source[i] != "\n":
                i += 1
            continue

        # Nested block comment /* ... */
        if ch == "/" and nxt == "*":
            depth = 1
            start_line = line
            i += 2
            while i < n and depth > 0:
                if source[i] == "\n":
                    line += 1
                    out.append("\n")
                if i + 1 < n and source[i] == "/" and source[i + 1] == "*":
                    depth += 1
                    i += 2
                elif i + 1 < n and source[i] == "*" and source[i + 1] == "/":
                    depth -= 1
                    i += 2
                else:
                    i += 1
            if depth != 0:
                errors.append(f"Unclosed block comment starting at line {start_line}")
            continue

        # Raw strings #"..."# or #"""..."""#
        if ch == "#":
            hash_count = 0
            j = i
            while j < n and source[j] == "#":
                hash_count += 1
                j += 1
            if j < n and source[j : j + 3] == '"""':
                start_line = line
                i = j + 3
                closing = '"""' + ("#" * hash_count)
                out.append('""')
                closed = False
                while i < n:
                    if source[i] == "\n":
                        line += 1
                        out.append("\n")
                    if source[i : i + len(closing)] == closing:
                        i += len(closing)
                        closed = True
                        break
                    i += 1
                if not closed:
                    errors.append(f"Unclosed raw multiline string starting at line {start_line}")
                continue
            if j < n and source[j] == '"':
                start_line = line
                i = j + 1
                closing = '"' + ("#" * hash_count)
                out.append('""')
                closed = False
                while i < n:
                    if source[i] == "\n":
                        errors.append(f"Unclosed raw string literal on line {start_line}")
                        line += 1
                        out.append("\n")
                        i += 1
                        closed = True
                        break
                    if source[i : i + len(closing)] == closing:
                        i += len(closing)
                        closed = True
                        break
                    i += 1
                if not closed:
                    errors.append(f"Unclosed raw string literal at EOF (started line {start_line})")
                continue

        # Multiline string """..."""
        if source[i : i + 3] == '"""':
            start_line = line
            i += 3
            out.append('""')
            closed = False
            while i < n:
                if source[i] == "\n":
                    line += 1
                    out.append("\n")
                if source[i : i + 3] == '"""' and source[i - 1] != "\\":
                    i += 3
                    closed = True
                    break
                i += 1
            if not closed:
                errors.append(f"Unclosed multiline string starting at line {start_line}")
            continue

        # Standard string literal "..." (handling escapes and \(...))
        if ch == '"':
            start_line = line
            i += 1
            out.append('"')
            closed = False
            while i < n:
                c = source[i]
                if c == "\\":
                    if i + 1 < n and source[i + 1] == "(":
                        out.append('"')
                        i += 2
                        out.append("(")
                        paren_depth = 1
                        while i < n and paren_depth > 0:
                            ic = source[i]
                            if ic == "\n":
                                line += 1
                            if ic == '"':
                                out.append('"')
                                i += 1
                                while i < n:
                                    if source[i] == "\\" and i + 1 < n:
                                        i += 2
                                        continue
                                    if source[i] == '"':
                                        out.append('"')
                                        i += 1
                                        break
                                    i += 1
                                continue
                            if ic == "(":
                                paren_depth += 1
                            elif ic == ")":
                                paren_depth -= 1
                            out.append(ic)
                            i += 1
                        out.append('"')
                        continue
                    i += 2
                    continue
                if c == '"':
                    out.append('"')
                    i += 1
                    closed = True
                    break
                if c == "\n":
                    errors.append(f"Unclosed string literal on line {start_line}")
                    line += 1
                    out.append("\n")
                    i += 1
                    closed = True
                    break
                i += 1
            if not closed:
                errors.append(f"Unclosed string literal at EOF (started line {start_line})")
            continue

        if ch == "\n":
            line += 1
        out.append(ch)
        i += 1

    return "".join(out), errors


def check_balanced_delimiters(code: str, rel_path: str, report: VerificationReport) -> None:
    stack: List[Tuple[str, int]] = []
    pairs = {"}": "{", ")": "(", "]": "["}
    line = 1
    for ch in code:
        if ch == "\n":
            line += 1
        elif ch in "{([":
            stack.append((ch, line))
        elif ch in "})]":
            if not stack or stack[-1][0] != pairs[ch]:
                report.fail(f"{rel_path}:{line}: Unmatched closing '{ch}'")
                return
            stack.pop()
    if stack:
        ch, ln = stack[-1]
        report.fail(f"{rel_path}:{ln}: Unclosed '{ch}'")


def check_swift_safety_rules(code: str, rel_path: str, report: VerificationReport) -> None:
    for idx, line in enumerate(code.splitlines(), 1):
        if re.search(r"\btry!", line):
            report.fail(f"{rel_path}:{idx}: Forbidden force-try 'try!'")
        if re.search(r"\bas!", line):
            report.fail(f"{rel_path}:{idx}: Forbidden force-cast 'as!'")
        for _ in re.finditer(r"([A-Za-z0-9_\)\]])!(?!=)", line):
            report.fail(f"{rel_path}:{idx}: Forbidden force-unwrap '!' near '{line.strip()}'")
            break

        if re.search(r"\bCoreHaptics\b|\bCHHapticEngine\b", line):
            report.fail(f"{rel_path}:{idx}: Forbidden CoreHaptics/CHHapticEngine usage (use pure UIKit feedback generators)")
        if re.search(r"\bUITabBar\.appearance\s*\(", line):
            report.fail(f"{rel_path}:{idx}: Forbidden UITabBar.appearance() usage")
        if re.search(r"\.safeAreaInset\s*\(", line):
            report.fail(f"{rel_path}:{idx}: Forbidden .safeAreaInset(...) usage")
        if re.search(r"\bDictionary\s*\(\s*uniqueKeysWithValues\s*:", line):
            report.fail(f"{rel_path}:{idx}: Forbidden Dictionary(uniqueKeysWithValues:) (use uniquingKeysWith: or safe loop)")

        if re.search(r"\bUIScreen\.main\b", line):
            report.fail(f"{rel_path}:{idx}: Deprecated UIScreen.main usage")
        if re.search(r"\bNavigationView\b", line):
            report.fail(f"{rel_path}:{idx}: Deprecated NavigationView usage (use NavigationStack/NavigationSplitView)")
        if re.search(r"\.navigationBarHidden\s*\(", line):
            report.fail(f"{rel_path}:{idx}: Deprecated .navigationBarHidden() usage")

    # Invalid SwiftUI .frame(...) mixing fixed width/height with flexible min/ideal/max args
    for m in re.finditer(r"\.frame\(([^()]*)\)", code):
        args = m.group(1)
        has_fixed = bool(re.search(r"(?<![A-Za-z])(?:width|height)\s*:", args))
        has_flex = bool(re.search(r"\b(?:minWidth|idealWidth|maxWidth|minHeight|idealHeight|maxHeight)\s*:", args))
        if has_fixed and has_flex:
            ln = code[: m.start()].count("\n") + 1
            report.fail(f"{rel_path}:{ln}: Invalid SwiftUI .frame() mixing fixed & flexible args: '{args.strip()}'")


def scan_all_files_for_secrets(report: VerificationReport) -> None:
    """Scan all non-binary repository files for hardcoded private keys, tokens, or API keys."""
    self_rel = Path("scripts/verify_project.py")
    secret_patterns: List[Tuple[re.Pattern[str], str]] = [
        (re.compile(r"BEGIN (?:RSA |EC |OPENSSH |ENCRYPTED )?PRIVATE KEY"), "Hardcoded private key"),
        (re.compile(r"\bsk-(?:proj-)?[A-Za-z0-9_-]{20,}\b"), "Hardcoded sk- API key"),
        (re.compile(r"\b(?:ghp|gho|ghu|ghs)_[A-Za-z0-9]{20,}\b"), "Hardcoded GitHub token"),
        (re.compile(r"\bgithub_pat_[A-Za-z0-9_]{20,}\b"), "Hardcoded GitHub fine-grained PAT"),
        (re.compile(r"\bAKIA[0-9A-Z]{16}\b"), "Hardcoded AWS access key"),
        (
            re.compile(r'\b(?:apiKey|api_key|secretKey|secret_key|accessToken|access_token)\s*[:=]\s*["\'](?!YOUR_|REPLACE_|EXAMPLE|TEST_|DEMO|placeholder|sample|mock|<|\$)([A-Za-z0-9_\-]{24,})["\']'),
            "Hardcoded credential literal",
        ),
    ]

    scanned = 0
    found = 0
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for fname in filenames:
            fp = Path(dirpath) / fname
            rel = fp.relative_to(ROOT)
            if rel == self_rel:
                continue
            if fp.suffix.lower() in BINARY_SUFFIXES:
                continue
            try:
                raw = fp.read_text(encoding="utf-8")
            except (UnicodeDecodeError, OSError):
                continue
            scanned += 1
            for pat, label in secret_patterns:
                if pat.search(raw):
                    report.fail(f"{rel}: {label} detected!")
                    found += 1

    if found == 0:
        report.ok(f"Secret & credential hygiene verified across {scanned} text files (0 hardcoded keys/secrets)")


def verify_project_yml(report: VerificationReport, bootstrap: bool) -> None:
    proj_path = ROOT / "project.yml"
    if not proj_path.exists():
        report.fail("Missing project.yml")
        return

    parsed, err = parse_yaml_file(proj_path)
    if err or not isinstance(parsed, dict):
        report.fail(f"Invalid YAML syntax in project.yml: {err or 'root must be mapping'}")
        return

    if parsed.get("name") != "NieNieEverything":
        report.fail(f"project.yml name must be 'NieNieEverything', got {parsed.get('name')!r}")

    targets = parsed.get("targets", {})
    expected_targets = ("NieNieEverything", "NieNieWidget", "NieNieTests", "NieNieUITests")
    for tgt in expected_targets:
        if tgt not in targets:
            report.fail(f"project.yml missing required target: {tgt}")

    base_settings = parsed.get("settings", {}).get("base", {})
    if str(base_settings.get("DEVELOPMENT_TEAM", "")) != "M28HS2882B":
        report.fail(f"project.yml DEVELOPMENT_TEAM must be M28HS2882B, got {base_settings.get('DEVELOPMENT_TEAM')!r}")
    if str(base_settings.get("TARGETED_DEVICE_FAMILY", "")) != "1,2":
        report.fail(f"project.yml TARGETED_DEVICE_FAMILY must be '1,2', got {base_settings.get('TARGETED_DEVICE_FAMILY')!r}")
    if str(base_settings.get("IPHONEOS_DEPLOYMENT_TARGET", "")) != "17.0":
        report.fail(f"project.yml IPHONEOS_DEPLOYMENT_TARGET must be '17.0', got {base_settings.get('IPHONEOS_DEPLOYMENT_TARGET')!r}")
    if str(base_settings.get("SWIFT_STRICT_CONCURRENCY", "")) != "complete":
        report.fail("project.yml SWIFT_STRICT_CONCURRENCY must be complete")

    marketing_version = str(base_settings.get("MARKETING_VERSION", "")).strip()
    if not re.fullmatch(r"[1-9]\.\d{2}(?:\.\d+)?", marketing_version):
        report.fail(
            f"project.yml MARKETING_VERSION must be a clean semantic version (e.g. '1.32' .. '2.92'), got {marketing_version!r}"
        )

    build_version = str(base_settings.get("CURRENT_PROJECT_VERSION", "")).strip()
    if not re.fullmatch(r"[1-9]\d*", build_version):
        report.fail(
            f"project.yml CURRENT_PROJECT_VERSION must be a positive integer, got {build_version!r}"
        )

    app_base = targets.get("NieNieEverything", {}).get("settings", {}).get("base", {})
    widget_base = targets.get("NieNieWidget", {}).get("settings", {}).get("base", {})
    if app_base.get("PRODUCT_BUNDLE_IDENTIFIER") != "com.kzg.nienie":
        report.fail("project.yml NieNieEverything PRODUCT_BUNDLE_IDENTIFIER must be com.kzg.nienie")
    if widget_base.get("PRODUCT_BUNDLE_IDENTIFIER") != "com.kzg.nienie.widget":
        report.fail("project.yml NieNieWidget PRODUCT_BUNDLE_IDENTIFIER must be com.kzg.nienie.widget")

    # Verify required frameworks & embedded widget dependency on main app target
    app_deps = targets.get("NieNieEverything", {}).get("dependencies", [])
    app_sdks = {d.get("sdk") for d in app_deps if isinstance(d, dict) and "sdk" in d}
    for req_sdk in (
        "SceneKit.framework",
        "AVFoundation.framework",
        "StoreKit.framework",
        "UIKit.framework",
        "SwiftUI.framework",
    ):
        if req_sdk not in app_sdks:
            report.fail(f"project.yml NieNieEverything missing required SDK framework dependency: {req_sdk}")
    embeds_widget = any(
        isinstance(d, dict) and d.get("target") == "NieNieWidget" and d.get("embed") is True
        for d in app_deps
    )
    if not embeds_widget:
        report.fail("project.yml NieNieEverything must embed NieNieWidget")

    # Verify StoreKit testing config is referenced cleanly (and never copied into production app bundle)
    app_sources = targets.get("NieNieEverything", {}).get("sources", [])
    storekit_entry = next(
        (s for s in app_sources if isinstance(s, dict) and s.get("path") == "Resources/NieNieStoreKit.storekit"),
        None,
    )
    if storekit_entry is None:
        report.fail("project.yml NieNieEverything must reference Resources/NieNieStoreKit.storekit")
    elif storekit_entry.get("buildPhase") == "resources":
        report.fail("project.yml Resources/NieNieStoreKit.storekit should use buildPhase: none so test StoreKit file does not ship inside Release .ipa")

    # Verify NieNieWidget SDKs and strict source isolation (ONLY Shared/ + Widget/ + assets/privacy, ZERO Sources/)
    widget_deps = targets.get("NieNieWidget", {}).get("dependencies", [])
    widget_sdks = {d.get("sdk") for d in widget_deps if isinstance(d, dict) and "sdk" in d}
    for req_sdk in ("WidgetKit.framework", "SwiftUI.framework"):
        if req_sdk not in widget_sdks:
            report.fail(f"project.yml NieNieWidget missing required SDK framework dependency: {req_sdk}")

    widget_sources = targets.get("NieNieWidget", {}).get("sources", [])
    for ws in widget_sources:
        ws_path = ws.get("path", "") if isinstance(ws, dict) else str(ws)
        if ws_path == "Sources" or ws_path.startswith("Sources/"):
            report.fail(f"project.yml NieNieWidget must never compile Sources/ (found '{ws_path}')")

    widget_dir_entry = next((s for s in widget_sources if isinstance(s, dict) and s.get("path") == "Widget"), None)
    widget_excludes = set(widget_dir_entry.get("excludes", [])) if isinstance(widget_dir_entry, dict) else set()
    for req_excl in ("Info.plist", "PrivacyInfo.xcprivacy", "NieNieWidget.entitlements"):
        if req_excl not in widget_excludes:
            report.fail(f"project.yml NieNieWidget must exclude {req_excl} from Widget source glob")

    # Verify Debug Automatic / Release Manual signing config
    for tgt in ("NieNieEverything", "NieNieWidget"):
        dbg_cfg = targets.get(tgt, {}).get("settings", {}).get("configs", {}).get("Debug", {})
        if dbg_cfg.get("CODE_SIGN_STYLE") != "Automatic":
            report.fail(f"project.yml {tgt} Debug config must set CODE_SIGN_STYLE: Automatic")
        rel_cfg = targets.get(tgt, {}).get("settings", {}).get("configs", {}).get("Release", {})
        if (
            rel_cfg.get("CODE_SIGN_STYLE") != "Manual"
            or rel_cfg.get("CODE_SIGN_IDENTITY") != "Apple Distribution"
            or not rel_cfg.get("PROVISIONING_PROFILE_SPECIFIER")
        ):
            report.fail(f"project.yml {tgt} Release config must set Manual / Apple Distribution / PROVISIONING_PROFILE_SPECIFIER")

    # Verify referenced paths exist
    text = proj_path.read_text(encoding="utf-8")
    paths = re.findall(r"^\s*-?\s*path:\s*([^\s#]+)", text, flags=re.MULTILINE)
    missing_paths = sorted(set(p for p in paths if not (ROOT / p).exists()))
    if missing_paths:
        if bootstrap:
            report.warn(f"project.yml source paths pending peer workers (--bootstrap): {missing_paths}")
        else:
            for p in missing_paths:
                report.fail(f"project.yml references nonexistent path: {p}")

    report.ok(
        f"project.yml YAML valid: 4 targets ({', '.join(expected_targets)}), "
        f"iOS 17.0 Universal (1,2), team M28HS2882B, MARKETING_VERSION={marketing_version}, "
        f"CURRENT_PROJECT_VERSION={build_version}, Debug Automatic / Release Manual signing & Widget isolation verified"
    )


def verify_storekit_config(report: VerificationReport) -> None:
    sk_path = ROOT / "Resources/NieNieStoreKit.storekit"
    if not sk_path.exists():
        report.fail("Missing required StoreKit 2 config: Resources/NieNieStoreKit.storekit")
        return

    try:
        data = json.loads(sk_path.read_text(encoding="utf-8"))
    except Exception as exc:
        report.fail(f"Invalid JSON in Resources/NieNieStoreKit.storekit: {exc}")
        return

    if not isinstance(data, dict):
        report.fail("Resources/NieNieStoreKit.storekit root must be a JSON object")
        return

    ver = data.get("version", {})
    if not isinstance(ver, dict) or int(ver.get("major", 0)) < 3:
        report.fail(f"Resources/NieNieStoreKit.storekit version.major must be >= 3, got {ver!r}")

    products = data.get("products")
    if not isinstance(products, list):
        report.fail("Resources/NieNieStoreKit.storekit missing 'products' array")
        return

    expected_item_skus = {f"com.kzg.nienie.item.{sid}" for sid in EXPECTED_PREMIUM_SPECIMEN_IDS}
    expected_all_skus = expected_item_skus | {EXPECTED_VAULT_PRODUCT_ID}

    if len(products) != 23:
        report.fail(f"Resources/NieNieStoreKit.storekit must define exact 23 products (22 items + 1 vault pass), got {len(products)}")

    seen_ids: Set[str] = set()
    seen_internal_ids: Set[str] = set()
    item_count = 0
    vault_count = 0

    for prod in products:
        if not isinstance(prod, dict):
            report.fail("Resources/NieNieStoreKit.storekit contains non-object product entry")
            continue
        pid = str(prod.get("productID", ""))
        iid = str(prod.get("internalID", ""))
        ptype = prod.get("type")
        price = str(prod.get("displayPrice", ""))
        ref_name = str(prod.get("referenceName", "")).strip()

        if not pid:
            report.fail("Resources/NieNieStoreKit.storekit product missing productID")
            continue
        if pid in seen_ids:
            report.fail(f"Duplicate productID in NieNieStoreKit.storekit: {pid}")
        seen_ids.add(pid)

        if not iid:
            report.fail(f"{pid}: missing internalID in NieNieStoreKit.storekit")
        elif iid in seen_internal_ids:
            report.fail(f"{pid}: duplicate internalID '{iid}' in NieNieStoreKit.storekit")
        seen_internal_ids.add(iid)

        if ptype != "NonConsumable":
            report.fail(f"{pid}: product type must be 'NonConsumable', got {ptype!r}")
        if not ref_name:
            report.fail(f"{pid}: missing referenceName")

        if pid == EXPECTED_VAULT_PRODUCT_ID:
            vault_count += 1
            if price != "4.99":
                report.fail(f"{pid}: Complete Vault Pass displayPrice must be '4.99', got {price!r}")
        elif pid in expected_item_skus:
            item_count += 1
            if price != "0.99":
                report.fail(f"{pid}: specimen displayPrice must be '0.99', got {price!r}")
        else:
            report.fail(f"Unexpected productID in NieNieStoreKit.storekit: {pid}")

        locs = prod.get("localizations", [])
        loc_map = {
            str(entry.get("locale", "")): entry
            for entry in locs
            if isinstance(entry, dict)
        }
        for req_locale in ("en_US", "zh_CN"):
            loc = loc_map.get(req_locale)
            if not loc:
                report.fail(f"{pid}: missing required '{req_locale}' localization")
                continue
            dname = str(loc.get("displayName", "")).strip()
            desc = str(loc.get("description", "")).strip()
            if not dname:
                report.fail(f"{pid} ({req_locale}): empty displayName")
            elif len(dname) > 30:
                report.fail(f"{pid} ({req_locale}): displayName exceeds 30 chars ({len(dname)}): {dname!r}")
            if not desc:
                report.fail(f"{pid} ({req_locale}): empty description")
            elif len(desc) > 55:
                report.fail(f"{pid} ({req_locale}): description exceeds Apple IAP 55-char limit ({len(desc)}): {desc!r}")

    missing_skus = sorted(expected_all_skus - seen_ids)
    if missing_skus:
        report.fail(f"Resources/NieNieStoreKit.storekit missing expected product IDs: {missing_skus}")

    if item_count == 22 and vault_count == 1 and not missing_skus:
        report.ok(
            "Resources/NieNieStoreKit.storekit JSON valid: exact 23 Non-Consumable IAP SKUs "
            "(22 x $0.99 specimens + 1 x $4.99 com.kzg.nienie.vault.all), bilingual en_US & zh_CN verified"
        )


def verify_plists_entitlements_and_assets(report: VerificationReport, bootstrap: bool) -> None:
    # 1. PrivacyInfo.xcprivacy strictly CA92.1-only
    for rel in ("Resources/PrivacyInfo.xcprivacy", "Widget/PrivacyInfo.xcprivacy"):
        p = ROOT / rel
        if not p.exists():
            report.fail(f"Missing required privacy manifest: {rel}")
            continue
        try:
            with p.open("rb") as f:
                data = plistlib.load(f)
        except Exception as exc:
            report.fail(f"Invalid XML/plist in {rel}: {exc}")
            continue

        if data.get("NSPrivacyTracking") is not False:
            report.fail(f"{rel}: NSPrivacyTracking must be false")
        if data.get("NSPrivacyTrackingDomains") != []:
            report.fail(f"{rel}: NSPrivacyTrackingDomains must be empty array")
        if data.get("NSPrivacyCollectedDataTypes") != []:
            report.fail(f"{rel}: NSPrivacyCollectedDataTypes must be empty array")

        apis = data.get("NSPrivacyAccessedAPITypes")
        if not isinstance(apis, list) or len(apis) != 1:
            report.fail(f"{rel}: NSPrivacyAccessedAPITypes must contain strictly 1 entry (UserDefaults CA92.1), got {apis!r}")
        else:
            api = apis[0]
            if api.get("NSPrivacyAccessedAPIType") != "NSPrivacyAccessedAPICategoryUserDefaults":
                report.fail(f"{rel}: Unexpected API category {api.get('NSPrivacyAccessedAPIType')!r}")
            if api.get("NSPrivacyAccessedAPITypeReasons") != ["CA92.1"]:
                report.fail(f"{rel}: Must declare strictly ['CA92.1'], got {api.get('NSPrivacyAccessedAPITypeReasons')!r}")

    # 2. Resources/Info.plist
    app_plist = ROOT / "Resources/Info.plist"
    if not app_plist.exists():
        report.fail("Missing Resources/Info.plist")
    else:
        try:
            with app_plist.open("rb") as f:
                data = plistlib.load(f)
            if data.get("ITSAppUsesNonExemptEncryption") is not False:
                report.fail("Resources/Info.plist: ITSAppUsesNonExemptEncryption must be false")
            if data.get("UIApplicationSupportsIndirectInputEvents") is not True:
                report.fail("Resources/Info.plist: UIApplicationSupportsIndirectInputEvents must be true")
            if not str(data.get("NSPhotoLibraryAddUsageDescription", "")).strip():
                report.fail("Resources/Info.plist: Missing NSPhotoLibraryAddUsageDescription")
            if data.get("UIUserInterfaceStyle") == "Dark":
                report.fail("Resources/Info.plist: Must not force UIUserInterfaceStyle=Dark (adaptive Studio Obsidian + Carrara Atelier required)")
            schemes = [s for u in data.get("CFBundleURLTypes", []) for s in u.get("CFBundleURLSchemes", [])]
            if "nienie" not in schemes:
                report.fail("Resources/Info.plist: Missing 'nienie' URL scheme in CFBundleURLTypes")
            if not data.get("UISupportedInterfaceOrientations") or not data.get("UISupportedInterfaceOrientations~ipad"):
                report.fail("Resources/Info.plist: Must define both iPhone and iPad UISupportedInterfaceOrientations")
        except Exception as exc:
            report.fail(f"Invalid XML/plist in Resources/Info.plist: {exc}")

    # 3. Widget/Info.plist
    widget_plist = ROOT / "Widget/Info.plist"
    if not widget_plist.exists():
        report.fail("Missing Widget/Info.plist")
    else:
        try:
            with widget_plist.open("rb") as f:
                wdata = plistlib.load(f)
            ext_id = wdata.get("NSExtension", {}).get("NSExtensionPointIdentifier")
            if ext_id != "com.apple.widgetkit-extension":
                report.fail(f"Widget/Info.plist: NSExtensionPointIdentifier must be com.apple.widgetkit-extension, got {ext_id!r}")
        except Exception as exc:
            report.fail(f"Invalid XML/plist in Widget/Info.plist: {exc}")

    # 4. Minimal empty entitlements (zero mismatched capabilities)
    for rel in ("Resources/NieNieEverything.entitlements", "Widget/NieNieWidget.entitlements"):
        ep = ROOT / rel
        if not ep.exists():
            report.fail(f"Missing required entitlements file: {rel}")
            continue
        try:
            with ep.open("rb") as f:
                edata = plistlib.load(f)
            if not isinstance(edata, dict):
                report.fail(f"{rel}: Root plist element must be a dict")
            elif len(edata) != 0:
                report.fail(f"{rel}: Expected minimal empty <dict/> entitlements (zero mismatched capabilities), got keys {sorted(edata.keys())}")
        except Exception as exc:
            report.fail(f"Invalid XML/plist in {rel}: {exc}")

    report.ok("Plists (Info.plist, Widget/Info.plist), minimal empty entitlements, and PrivacyInfo.xcprivacy (strictly CA92.1-only) verified")

    # 5. Assets.xcassets & exact 1024x1024 opaque 8-bit RGB AppIcon check
    assets_dir = ROOT / "Resources/Assets.xcassets"
    if not assets_dir.exists():
        if bootstrap:
            report.warn("Resources/Assets.xcassets pending icon-and-legal worker (--bootstrap)")
        else:
            report.fail("Missing Resources/Assets.xcassets")
        return

    asset_jsons = sorted(assets_dir.rglob("*.json"))
    for jf in asset_jsons:
        try:
            json.loads(jf.read_text(encoding="utf-8"))
        except Exception as exc:
            report.fail(f"Invalid JSON in {jf.relative_to(ROOT)}: {exc}")

    appicon_dir = assets_dir / "AppIcon.appiconset"
    required_icon = appicon_dir / "AppIcon-1024.png"
    icon_candidates = sorted(appicon_dir.glob("*.png")) if appicon_dir.exists() else []
    if not required_icon.exists():
        if bootstrap:
            report.warn("AppIcon-1024.png pending icon-and-legal worker (--bootstrap)")
        else:
            report.fail("Missing required 1024x1024 AppIcon-1024.png in Resources/Assets.xcassets/AppIcon.appiconset/")
    else:
        for icon in icon_candidates:
            raw_bytes = icon.read_bytes()
            if len(raw_bytes) < 33 or raw_bytes[:8] != b"\x89PNG\r\n\x1a\n":
                report.fail(f"{icon.relative_to(ROOT)} is not a valid PNG")
                continue
            _, ihdr_type = struct.unpack(">I4s", raw_bytes[8:16])
            if ihdr_type != b"IHDR":
                report.fail(f"{icon.relative_to(ROOT)} missing valid IHDR chunk")
                continue
            w, h, bit_depth, color_type = struct.unpack(">IIBB", raw_bytes[16:26])
            has_trns = False
            pos = 8
            while pos + 8 <= len(raw_bytes):
                chunk_len = int.from_bytes(raw_bytes[pos : pos + 4], "big")
                chunk_type = raw_bytes[pos + 4 : pos + 8]
                if chunk_type == b"tRNS":
                    has_trns = True
                    break
                pos += 12 + chunk_len
                if chunk_type == b"IEND":
                    break
            if (w, h) != (1024, 1024) or bit_depth != 8 or color_type != 2 or has_trns:
                report.fail(
                    f"{icon.relative_to(ROOT)} invalid for App Store: {w}x{h}, bit_depth={bit_depth}, "
                    f"color_type={color_type}, tRNS={has_trns} (must be exact 1024x1024 8-bit opaque RGB with zero alpha/tRNS)"
                )
            else:
                report.ok(
                    f"AppIcon verified: {icon.relative_to(ROOT)} (exact 1024x1024 opaque RGB, 0 alpha, 0 tRNS) + {len(asset_jsons)} asset JSONs"
                )


def collect_swift_files() -> Dict[str, List[Path]]:
    def rglob_swift(sub: str) -> List[Path]:
        d = ROOT / sub
        return sorted(d.rglob("*.swift")) if d.exists() else []

    return {
        "Shared": rglob_swift("Shared"),
        "Sources": rglob_swift("Sources"),
        "Widget": rglob_swift("Widget"),
        "Tests": rglob_swift("Tests/NieNieTests"),
        "UITests": rglob_swift("Tests/NieNieUITests"),
    }


def extract_top_level_accessible_types(files: List[Path]) -> Set[str]:
    """Extract non-private top-level Swift type declarations to verify cross-target isolation accurately."""
    types: Set[str] = set()
    decl_re = re.compile(
        r"^(?:@[A-Za-z_][A-Za-z0-9_]*(?:\([^)]*\))?\s+)*"
        r"(?P<mods>(?:(?:public|internal|open|final|indirect|nonisolated|private|fileprivate)\s+)*)"
        r"(?:struct|class|enum|actor|protocol|typealias)\s+([A-Za-z_][A-Za-z0-9_]*)",
        re.MULTILINE,
    )
    for path in files:
        code, _ = strip_swift_comments_and_strings(path.read_text(encoding="utf-8"))
        for m in decl_re.finditer(code):
            mods = m.group("mods") or ""
            if "private" in mods.split() or "fileprivate" in mods.split():
                continue
            name = m.group(2)
            if name not in COMMON_STANDARD_TYPE_NAMES:
                types.add(name)
    return types


def verify_swift_sources(report: VerificationReport, bootstrap: bool) -> int:
    groups = collect_swift_files()
    all_swift = [f for files in groups.values() for f in files]

    if not all_swift:
        if bootstrap:
            report.warn("No Swift files present yet (--bootstrap mode); Swift checks armed and ready")
            return 0
        report.fail("No Swift files found across Shared/, Sources/, Widget/, Tests/")
        return 0

    if not bootstrap:
        for grp_name in ("Shared", "Sources", "Widget", "Tests", "UITests"):
            if not groups[grp_name]:
                report.fail(f"No Swift files found in required target group: {grp_name}")

    for sf in all_swift:
        rel = str(sf.relative_to(ROOT))
        raw = sf.read_text(encoding="utf-8")
        code, lex_errs = strip_swift_comments_and_strings(raw)
        for le in lex_errs:
            report.fail(f"{rel}: {le}")
        check_balanced_delimiters(code, rel, report)
        check_swift_safety_rules(code, rel, report)

    # Zero TODO: / FIXME: unfinished markers in production targets (Sources/, Shared/, Widget/)
    todo_re = re.compile(r"\b(?:TODO|FIXME)\s*[:(\[]|(?://|/\*)\s*(?:TODO|FIXME)\b")
    for prod_group in ("Sources", "Shared", "Widget"):
        for sf in groups[prod_group]:
            rel = str(sf.relative_to(ROOT))
            raw = sf.read_text(encoding="utf-8")
            for idx, line in enumerate(raw.splitlines(), 1):
                if todo_re.search(line):
                    report.fail(f"{rel}:{idx}: Unfinished TODO/FIXME marker detected: '{line.strip()}'")

    # Target isolation:
    # - Shared/ must be Foundation-only (never import SwiftUI/UIKit/WidgetKit/SceneKit/AVFoundation/CoreHaptics/Charts)
    # - NieNieWidget (Widget/) must never import SceneKit/AVFoundation/CoreHaptics/Charts or reference Sources/-only types
    forbidden_shared_imports = {"SwiftUI", "UIKit", "WidgetKit", "SceneKit", "AVFoundation", "CoreHaptics", "Charts"}
    forbidden_widget_imports = {"SceneKit", "AVFoundation", "CoreHaptics", "Charts"}
    shared_types = extract_top_level_accessible_types(groups["Shared"])
    sources_types = extract_top_level_accessible_types(groups["Sources"])
    widget_types = extract_top_level_accessible_types(groups["Widget"])

    sources_only_for_shared = sources_types - shared_types
    for sf in groups["Shared"]:
        rel = str(sf.relative_to(ROOT))
        code, _ = strip_swift_comments_and_strings(sf.read_text(encoding="utf-8"))
        for imp in re.findall(r"^\s*import\s+([A-Za-z_][A-Za-z0-9_]*)", code, flags=re.MULTILINE):
            if imp in forbidden_shared_imports:
                report.fail(f"Shared/ import isolation violation: {rel} imports forbidden module '{imp}'")
        for forbidden_t in sorted(sources_only_for_shared):
            if re.search(rf"\b{re.escape(forbidden_t)}\b", code):
                report.fail(f"Target boundary violation: {rel} references Sources-only type '{forbidden_t}'")

    sources_only_for_widget = sources_types - shared_types - widget_types
    for wf in groups["Widget"]:
        rel = str(wf.relative_to(ROOT))
        code, _ = strip_swift_comments_and_strings(wf.read_text(encoding="utf-8"))
        for imp in re.findall(r"^\s*import\s+([A-Za-z_][A-Za-z0-9_]*)", code, flags=re.MULTILINE):
            if imp in forbidden_widget_imports:
                report.fail(f"NieNieWidget import isolation violation: {rel} imports forbidden module '{imp}'")
        for forbidden_t in sorted(sources_only_for_widget):
            if re.search(rf"\b{re.escape(forbidden_t)}\b", code):
                report.fail(f"NieNieWidget target isolation violation: {rel} references Sources-only type '{forbidden_t}'")

    # @MainActor discipline on ViewModels and NieNieHapticsEngine
    main_actor_checked = 0
    for sf in groups["Sources"]:
        rel = str(sf.relative_to(ROOT))
        code, _ = strip_swift_comments_and_strings(sf.read_text(encoding="utf-8"))
        requires_main_actor = (
            "ViewModels/" in rel
            or rel.endswith("NieNieHapticsEngine.swift")
            or rel.endswith("HapticsManager.swift")
        )
        if requires_main_actor:
            main_actor_checked += 1
            if "@MainActor" not in code:
                report.fail(f"Missing @MainActor isolation in {rel}")

    report.ok(
        f"Swift static audit passed across {len(all_swift)} file(s): balanced delimiters, 0 force unwraps/try!/as!, "
        f"0 UIScreen.main/CoreHaptics/UITabBar.appearance/safeAreaInset/TODO/FIXME, "
        f"Shared/NieNieWidget isolation clean, @MainActor verified on {main_actor_checked} VM/Haptics file(s)"
    )
    return len(all_swift)


def verify_ci_workflow_and_scripts(report: VerificationReport) -> None:
    # 1. .github/workflows/ios-ci.yml YAML syntax + required CI gates + bash -n on every run block
    ci_path = ROOT / ".github/workflows/ios-ci.yml"
    if not ci_path.exists():
        report.fail("Missing .github/workflows/ios-ci.yml")
    else:
        parsed_ci, err = parse_yaml_file(ci_path)
        if err or not isinstance(parsed_ci, dict):
            report.fail(f"Invalid YAML syntax in .github/workflows/ios-ci.yml: {err or 'root must be mapping'}")
        else:
            jobs = parsed_ci.get("jobs", {})
            for job_name in ("build-and-test", "archive-and-upload"):
                if job_name not in jobs:
                    report.fail(f"ios-ci.yml missing required job: {job_name}")

            # Verify workflow_dispatch opt-in gates all default to false
            # (PyYAML parses YAML 1.1 'on' as True; Ruby YAML->JSON stringifies it to "true")
            on_block = parsed_ci.get("on") or parsed_ci.get(True) or parsed_ci.get("true") or {}
            dispatch_inputs = (
                on_block.get("workflow_dispatch", {}).get("inputs", {})
                if isinstance(on_block, dict)
                else {}
            )
            for gate in ("archive_verify_only", "release_testflight", "submit_appstore"):
                if gate not in dispatch_inputs:
                    report.fail(f"ios-ci.yml missing workflow_dispatch input: {gate}")
                elif dispatch_inputs[gate].get("default") is not False:
                    report.fail(f"ios-ci.yml workflow_dispatch input '{gate}' must default to false")

        ci_text = ci_path.read_text(encoding="utf-8")
        for req in (
            "macos-15",
            "xcodegen generate",
            "xcodebuild test",
            "NieNieTests",
            "NieNieUITests",
            "iPhone 16 Pro",
            "iPad Pro 13-inch (M4)",
            "nienie-screenshots-and-logs",
            "nienie-signed-ipa-verification-report",
            "archive_verify_only",
            "release_testflight",
            "submit_appstore",
            "IOS_CERT_P12_BASE64",
            "IOS_CERT_PASSWORD",
            "IOS_APP_PROFILE_BASE64",
            "IOS_WIDGET_PROFILE_BASE64",
            "codesign --verify --deep --strict",
            "CA92.1",
            "asc publish testflight",
            "asc validate",
        ):
            if req not in ci_text:
                report.fail(f"ios-ci.yml missing required entry: {req}")

        if re.search(r"\$\(\s*python3\s+-\s+<<", ci_text):
            report.fail("ios-ci.yml contains macOS Bash 3.2 $(python3 - <<...) heredoc-in-subshell trap")

        # Extract all run: blocks and validate with bash -n
        ci_lines = ci_text.splitlines()
        run_blocks: List[Tuple[str, str]] = []
        idx = 0
        cur_step = "unnamed"
        while idx < len(ci_lines):
            line = ci_lines[idx]
            m_step = re.match(r"^\s*-\s*name:\s*(.+)$", line)
            if m_step:
                cur_step = m_step.group(1).strip()
            m_multi = re.match(r"^(\s*)run:\s*\|\s*$", line)
            m_single = re.match(r"^(\s*)run:\s*(.+)$", line)
            if m_multi:
                base_indent = len(m_multi.group(1))
                idx += 1
                body: List[str] = []
                block_indent: Optional[int] = None
                while idx < len(ci_lines):
                    bl = ci_lines[idx]
                    if bl.strip() == "":
                        body.append("")
                        idx += 1
                        continue
                    indent = len(bl) - len(bl.lstrip(" "))
                    if indent <= base_indent:
                        break
                    if block_indent is None:
                        block_indent = indent
                    body.append(bl[block_indent:] if len(bl) >= block_indent else bl.lstrip(" "))
                    idx += 1
                run_blocks.append((cur_step, "\n".join(body)))
                continue
            if m_single and not m_single.group(2).strip().startswith("|"):
                run_blocks.append((cur_step, m_single.group(2).strip()))
            idx += 1

        bash_failures = 0
        for step_name, script in run_blocks:
            cleaned = re.sub(r"\$\{\{[^}]+\}\}", "PLACEHOLDER", script)
            with tempfile.NamedTemporaryFile("w", suffix=".sh", delete=False, encoding="utf-8") as tf:
                tf.write(cleaned + "\n")
                tmp_path = tf.name
            try:
                res = subprocess.run(["bash", "-n", tmp_path], capture_output=True, text=True)
                if res.returncode != 0:
                    report.fail(f"ios-ci.yml bash -n syntax error in '{step_name}': {res.stderr.strip()}")
                    bash_failures += 1
            finally:
                os.unlink(tmp_path)

        if bash_failures == 0:
            report.ok(f"ios-ci.yml YAML valid & all {len(run_blocks)}/{len(run_blocks)} run blocks passed bash -n (0 Bash 3.2 traps)")

    # 2. bash -n on any standalone .sh scripts in repository
    sh_scripts: List[Path] = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for fname in filenames:
            if fname.endswith(".sh"):
                sh_scripts.append(Path(dirpath) / fname)

    sh_failed = 0
    for shp in sorted(sh_scripts):
        res = subprocess.run(["bash", "-n", str(shp)], capture_output=True, text=True)
        if res.returncode != 0:
            report.fail(f"bash -n failed on {shp.relative_to(ROOT)}: {res.stderr.strip()}")
            sh_failed += 1
    if sh_scripts and sh_failed == 0:
        report.ok(f"Standalone shell scripts verified with bash -n ({len(sh_scripts)}/{len(sh_scripts)} PASS)")

    # 3. python3 -m py_compile on all repo .py files
    py_files: List[Path] = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for fname in filenames:
            if fname.endswith(".py"):
                py_files.append(Path(dirpath) / fname)

    py_failed = 0
    with tempfile.TemporaryDirectory(prefix="nienie_pycache_") as pycache_dir:
        py_env = {**os.environ, "PYTHONPYCACHEPREFIX": pycache_dir}
        for pyf in sorted(py_files):
            res = subprocess.run(
                [sys.executable, "-m", "py_compile", str(pyf)],
                capture_output=True,
                text=True,
                env=py_env,
            )
            if res.returncode != 0:
                report.fail(f"python3 -m py_compile failed on {pyf.relative_to(ROOT)}: {res.stderr.strip()}")
                py_failed += 1
    if py_files and py_failed == 0:
        report.ok(f"Python syntax verified via py_compile ({len(py_files)}/{len(py_files)} PASS)")


def verify_metadata(report: VerificationReport, bootstrap: bool) -> None:
    meta_dir = ROOT / "metadata"
    if not meta_dir.exists():
        if bootstrap:
            report.warn("metadata/ pending icon-and-legal worker (--bootstrap)")
        else:
            report.warn("metadata/ directory not found; skipping App Store Connect text limit checks")
        return

    limits = {
        "name.txt": 30,
        "subtitle.txt": 30,
        "keywords.txt": 100,
        "promotional_text.txt": 170,
        "description.txt": 4000,
        "release_notes.txt": 4000,
        "review_notes.txt": 4000,
    }
    checked = 0
    for locale in ("en-US", "zh-Hans"):
        loc_dir = meta_dir / locale
        if not loc_dir.exists():
            if not bootstrap:
                report.fail(f"Missing metadata locale directory: metadata/{locale}")
            continue
        for fname, max_len in limits.items():
            fp = loc_dir / fname
            if not fp.exists():
                if not bootstrap:
                    report.fail(f"Missing metadata file: metadata/{locale}/{fname}")
                continue
            val = fp.read_text(encoding="utf-8").strip()
            checked += 1
            if not val:
                report.fail(f"Empty metadata file: metadata/{locale}/{fname}")
            elif len(val) > max_len:
                report.fail(f"metadata/{locale}/{fname} exceeds character limit ({len(val)} > {max_len})")
            if fname in ("description.txt", "release_notes.txt", "review_notes.txt"):
                byte_len = len(val.encode("utf-8"))
                if byte_len > max_len:
                    report.fail(f"metadata/{locale}/{fname} exceeds UTF-8 byte limit ({byte_len} > {max_len})")
        for md_name in ("privacy_policy.md", "support.md"):
            mfp = loc_dir / md_name
            if not mfp.exists():
                if not bootstrap:
                    report.fail(f"Missing metadata file: metadata/{locale}/{md_name}")
            elif not mfp.read_text(encoding="utf-8").strip():
                report.fail(f"Empty metadata file: metadata/{locale}/{md_name}")

    if checked > 0:
        report.ok(f"App Store Connect metadata limits verified ({checked} localized fields within Apple limits)")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="NieNie Everything static, StoreKit 2, security, privacy, concurrency & CI verifier."
    )
    parser.add_argument(
        "--bootstrap",
        action="store_true",
        help="Allow peer-owned source/asset/metadata directories to be absent during parallel scaffolding.",
    )
    args = parser.parse_args()

    report = VerificationReport()
    verify_project_yml(report, bootstrap=args.bootstrap)
    verify_storekit_config(report)
    verify_plists_entitlements_and_assets(report, bootstrap=args.bootstrap)
    swift_count = verify_swift_sources(report, bootstrap=args.bootstrap)
    scan_all_files_for_secrets(report)
    verify_ci_workflow_and_scripts(report)
    verify_metadata(report, bootstrap=args.bootstrap)

    print("=" * 72)
    print(f"NIENIE EVERYTHING VERIFIER SUMMARY — {swift_count} Swift file(s) audited")
    print("=" * 72)
    for p in report.passed:
        print(f"  [PASS] {p}")
    for w in report.warnings:
        print(f"  [WARN] {w}")
    for e in report.errors:
        print(f"  [FAIL] {e}")
    print("-" * 72)
    print(f"Passed: {len(report.passed)} | Warnings: {len(report.warnings)} | Failures: {len(report.errors)}")
    return 0 if not report.errors else 1


if __name__ == "__main__":
    sys.exit(main())
