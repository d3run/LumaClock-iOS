#!/usr/bin/env python3
"""Generates LumaClock.xcodeproj/project.pbxproj from the source tree.

The project compiles the shared LumaClockCore / LumaClockUI sources directly into
both the app and the widget extension (no local Swift package dependency), so
`xcodebuild` works without resolving packages. Run this script after adding or
removing source files:

    python3 scripts/generate_xcodeproj.py
"""

from __future__ import annotations

import hashlib
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROJECT = "LumaClock"
BUNDLE_ID = "com.lumaclock.app"
MARKETING_VERSION = "1.0.0"
BUILD_NUMBER = "1"
DEPLOYMENT_TARGET = "17.0"


def uid(key: str) -> str:
    return hashlib.md5(key.encode()).hexdigest()[:24].upper()


def quote(value: str) -> str:
    safe = all(c.isalnum() or c in "._$/" for c in value)
    if safe and value:
        return value
    escaped = value.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")
    return f'"{escaped}"'


def swift_files(directory: str) -> list[str]:
    base = ROOT / directory
    if not base.exists():
        return []
    return sorted(
        str(p.relative_to(ROOT)) for p in base.rglob("*.swift") if p.is_file()
    )


CORE = swift_files("LumaClockKit/Sources/LumaClockCore")
UI = swift_files("LumaClockKit/Sources/LumaClockUI")
APP = swift_files("LumaClock")
WIDGET = swift_files("LumaClockWidget")
TESTS = swift_files("LumaClockTests")

PROJECT_ID = uid("project")
MAIN_GROUP = uid("group:main")
PRODUCTS_GROUP = uid("group:Products")
CONFIG_GROUP = uid("group:Config")
KIT_GROUP = uid("group:LumaClockKit")
CORE_GROUP = uid("group:LumaClockCore")
UI_GROUP = uid("group:LumaClockUI")
APP_GROUP = uid("group:LumaClock")
WIDGET_GROUP = uid("group:LumaClockWidget")
TESTS_GROUP = uid("group:LumaClockTests")

APP_TARGET = uid("target:app")
WIDGET_TARGET = uid("target:widget")
TESTS_TARGET = uid("target:tests")

APP_PRODUCT = uid("product:app")
WIDGET_PRODUCT = uid("product:widget")
TESTS_PRODUCT = uid("product:tests")

APP_SOURCES = uid("phase:app:sources")
APP_FRAMEWORKS = uid("phase:app:frameworks")
APP_RESOURCES = uid("phase:app:resources")
APP_EMBED = uid("phase:app:embed")
WIDGET_SOURCES = uid("phase:widget:sources")
WIDGET_FRAMEWORKS = uid("phase:widget:frameworks")
WIDGET_RESOURCES = uid("phase:widget:resources")
TESTS_SOURCES = uid("phase:tests:sources")
TESTS_FRAMEWORKS = uid("phase:tests:frameworks")
TESTS_RESOURCES = uid("phase:tests:resources")

APP_DEP_PROXY = uid("proxy:app->widget")
APP_DEP = uid("dep:app->widget")
TESTS_DEP_PROXY = uid("proxy:tests->app")
TESTS_DEP = uid("dep:tests->app")

ASSETS = "LumaClock/Assets.xcassets"
PLISTS = [
    "Config/LumaClock-Info.plist",
    "Config/LumaClockWidget-Info.plist",
    "Config/LumaClock.entitlements",
    "Config/LumaClockWidget.entitlements",
]

build_files: list[str] = []
file_refs: list[str] = []


def file_type(path: str) -> str:
    if path.endswith(".swift"):
        return "sourcecode.swift"
    if path.endswith(".xcassets"):
        return "folder.assetcatalog"
    if path.endswith(".entitlements"):
        return "text.plist.entitlements"
    if path.endswith(".plist"):
        return "text.plist.xml"
    return "text"


def add_file_ref(key: str, path: str, name: str | None = None, explicit: str | None = None, include_index: int = 1) -> str:
    ref = uid(f"fileref:{key}")
    file_name = name or os.path.basename(path)
    relative_path = os.path.basename(path)
    lines = [
        f"\t\t{ref} /* {file_name} */ = {{isa = PBXFileReference; "
        + (f"explicitFileType = {explicit}; " if explicit else f"lastKnownFileType = {file_type(path)}; ")
        + f"includeInIndex = {include_index}; path = {quote(relative_path)}; sourceTree = \"<group>\"; }};"
    ]
    file_refs.append("\n".join(lines))
    return ref


def add_build_file(key: str, ref: str, name: str, settings: str | None = None) -> str:
    build = uid(f"buildfile:{key}")
    if settings:
        build_files.append(
            f"\t\t{build} /* {name} in {key} */ = {{isa = PBXBuildFile; fileRef = {ref} /* {name} */; settings = {{{settings}}}; }};"
        )
    else:
        build_files.append(
            f"\t\t{build} /* {name} in {key} */ = {{isa = PBXBuildFile; fileRef = {ref} /* {name} */; }};"
        )
    return build


# --- File references ---------------------------------------------------------

refs: dict[str, str] = {}
for path in sorted(set(CORE + UI + APP + WIDGET + TESTS + PLISTS + [ASSETS])):
    refs[path] = add_file_ref(path, path)

app_product_ref = uid("fileref:product:app")
widget_product_ref = uid("fileref:product:widget")
tests_product_ref = uid("fileref:product:tests")
file_refs.append(
    f"\t\t{app_product_ref} /* LumaClock.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = LumaClock.app; sourceTree = BUILT_PRODUCTS_DIR; }};"
)
file_refs.append(
    f"\t\t{widget_product_ref} /* LumaClockWidget.appex */ = {{isa = PBXFileReference; explicitFileType = \"wrapper.app-extension\"; includeInIndex = 0; path = LumaClockWidget.appex; sourceTree = BUILT_PRODUCTS_DIR; }};"
)
file_refs.append(
    f"\t\t{tests_product_ref} /* LumaClockTests.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = LumaClockTests.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};"
)

# --- Build files -------------------------------------------------------------

app_source_builds = [add_build_file("app", refs[p], os.path.basename(p)) for p in APP + CORE + UI]
widget_source_builds = [add_build_file("widget", refs[p], os.path.basename(p)) for p in WIDGET + CORE + UI]
test_source_builds = [add_build_file("tests", refs[p], os.path.basename(p)) for p in TESTS]
app_resource_builds = [add_build_file("app-resources", refs[ASSETS], os.path.basename(ASSETS))]
widget_embed_build = uid("buildfile:embed-widget")
build_files.append(
    f"\t\t{widget_embed_build} /* LumaClockWidget.appex in Embed Foundation Extensions */ = {{isa = PBXBuildFile; fileRef = {widget_product_ref} /* LumaClockWidget.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};"
)


def group(gid: str, name: str | None, path: str | None, children: list[tuple[str, str]], source_tree: str = '"<group>"') -> str:
    lines = [f"\t\t{gid} /* {name or path} */ = {{", "\t\t\tisa = PBXGroup;", "\t\t\tchildren = ("]
    for child_id, child_name in children:
        lines.append(f"\t\t\t\t{child_id} /* {child_name} */,")
    lines.append("\t\t\t);")
    if name:
        lines.append(f"\t\t\tname = {quote(name)};")
    if path:
        lines.append(f"\t\t\tpath = {quote(path)};")
    lines.append(f"\t\t\tsourceTree = {source_tree};")
    lines.append("\t\t};")
    return "\n".join(lines)


def children_for(paths: list[str]) -> list[tuple[str, str]]:
    return [(refs[p], os.path.basename(p)) for p in paths]


groups = [
    group(MAIN_GROUP, None, None, [
        (APP_GROUP, "LumaClock"),
        (WIDGET_GROUP, "LumaClockWidget"),
        (KIT_GROUP, "LumaClockKit"),
        (TESTS_GROUP, "LumaClockTests"),
        (CONFIG_GROUP, "Config"),
        (PRODUCTS_GROUP, "Products"),
    ]),
    group(APP_GROUP, "LumaClock", "LumaClock", children_for(APP + [ASSETS])),
    group(WIDGET_GROUP, "LumaClockWidget", "LumaClockWidget", children_for(WIDGET)),
    group(KIT_GROUP, "LumaClockKit", "LumaClockKit", [
        (CORE_GROUP, "LumaClockCore"),
        (UI_GROUP, "LumaClockUI"),
    ]),
    group(CORE_GROUP, "LumaClockCore", "Sources/LumaClockCore", children_for(CORE)),
    group(UI_GROUP, "LumaClockUI", "Sources/LumaClockUI", children_for(UI)),
    group(TESTS_GROUP, "LumaClockTests", "LumaClockTests", children_for(TESTS)),
    group(CONFIG_GROUP, "Config", "Config", children_for(PLISTS)),
    group(PRODUCTS_GROUP, "Products", None, [
        (app_product_ref, "LumaClock.app"),
        (widget_product_ref, "LumaClockWidget.appex"),
        (tests_product_ref, "LumaClockTests.xctest"),
    ]),
]

# --- Build configurations ----------------------------------------------------

PROJECT_COMMON = {
    "ALWAYS_SEARCH_USER_PATHS": "NO",
    "CLANG_ANALYZER_NONNULL": "YES",
    "CLANG_CXX_LANGUAGE_STANDARD": '"gnu++20"',
    "CLANG_ENABLE_MODULES": "YES",
    "CLANG_ENABLE_OBJC_ARC": "YES",
    "CLANG_ENABLE_OBJC_WEAK": "YES",
    "COPY_PHASE_STRIP": "NO",
    "ENABLE_STRICT_OBJC_MSGSEND": "YES",
    "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
    "GCC_C_LANGUAGE_STANDARD": "gnu17",
    "GCC_NO_COMMON_BLOCKS": "YES",
    "IPHONEOS_DEPLOYMENT_TARGET": DEPLOYMENT_TARGET,
    "OTHER_SWIFT_FLAGS": '"-disable-sandbox"',
    "SDKROOT": "iphoneos",
    "SWIFT_STRICT_CONCURRENCY": "minimal",
    "SWIFT_VERSION": "5.0",
    "TARGETED_DEVICE_FAMILY": '"1,2"',
}

PROJECT_DEBUG = {
    **PROJECT_COMMON,
    "DEBUG_INFORMATION_FORMAT": "dwarf",
    "ENABLE_TESTABILITY": "YES",
    "GCC_DYNAMIC_NO_PIC": "NO",
    "GCC_OPTIMIZATION_LEVEL": "0",
    "GCC_PREPROCESSOR_DEFINITIONS": '(\n\t\t\t\t\t"DEBUG=1",\n\t\t\t\t\t"$(inherited)",\n\t\t\t\t)',
    "MTL_ENABLE_DEBUG_INFO": "INCLUDE_SOURCE",
    "ONLY_ACTIVE_ARCH": "YES",
    "SWIFT_ACTIVE_COMPILATION_CONDITIONS": '"DEBUG $(inherited)"',
    "SWIFT_OPTIMIZATION_LEVEL": '"-Onone"',
}

PROJECT_RELEASE = {
    **PROJECT_COMMON,
    "DEBUG_INFORMATION_FORMAT": '"dwarf-with-dsym"',
    "ENABLE_NS_ASSERTIONS": "NO",
    "MTL_ENABLE_DEBUG_INFO": "NO",
    "SWIFT_COMPILATION_MODE": "wholemodule",
    "SWIFT_OPTIMIZATION_LEVEL": '"-O"',
    "VALIDATE_PRODUCT": "YES",
}

APP_SETTINGS = {
    "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
    "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
    "CODE_SIGN_ENTITLEMENTS": "Config/LumaClock.entitlements",
    "CODE_SIGN_STYLE": "Automatic",
    "CURRENT_PROJECT_VERSION": BUILD_NUMBER,
    "DEVELOPMENT_TEAM": '""',
    "GENERATE_INFOPLIST_FILE": "NO",
    "INFOPLIST_FILE": "Config/LumaClock-Info.plist",
    "LD_RUNPATH_SEARCH_PATHS": '(\n\t\t\t\t\t"$(inherited)",\n\t\t\t\t\t"@executable_path/Frameworks",\n\t\t\t\t)',
    "MARKETING_VERSION": MARKETING_VERSION,
    "PRODUCT_BUNDLE_IDENTIFIER": f"{BUNDLE_ID}",
    "PRODUCT_NAME": '"$(TARGET_NAME)"',
    "SWIFT_EMIT_LOC_STRINGS": "YES",
}

WIDGET_SETTINGS = {
    "APPLICATION_EXTENSION_API_ONLY": "YES",
    "CODE_SIGN_ENTITLEMENTS": "Config/LumaClockWidget.entitlements",
    "CODE_SIGN_STYLE": "Automatic",
    "CURRENT_PROJECT_VERSION": BUILD_NUMBER,
    "DEVELOPMENT_TEAM": '""',
    "GENERATE_INFOPLIST_FILE": "NO",
    "INFOPLIST_FILE": "Config/LumaClockWidget-Info.plist",
    "LD_RUNPATH_SEARCH_PATHS": '(\n\t\t\t\t\t"$(inherited)",\n\t\t\t\t\t"@executable_path/Frameworks",\n\t\t\t\t\t"@executable_path/../../Frameworks",\n\t\t\t\t)',
    "MARKETING_VERSION": MARKETING_VERSION,
    "PRODUCT_BUNDLE_IDENTIFIER": f"{BUNDLE_ID}.widget",
    "PRODUCT_NAME": '"$(TARGET_NAME)"',
    "SKIP_INSTALL": "YES",
    "SWIFT_EMIT_LOC_STRINGS": "YES",
}

TESTS_SETTINGS = {
    "BUNDLE_LOADER": '"$(TEST_HOST)"',
    "CODE_SIGN_STYLE": "Automatic",
    "CURRENT_PROJECT_VERSION": BUILD_NUMBER,
    "DEVELOPMENT_TEAM": '""',
    "GENERATE_INFOPLIST_FILE": "YES",
    "MARKETING_VERSION": MARKETING_VERSION,
    "PRODUCT_BUNDLE_IDENTIFIER": f"{BUNDLE_ID}.tests",
    "PRODUCT_NAME": '"$(TARGET_NAME)"',
    "SWIFT_EMIT_LOC_STRINGS": "NO",
    "TEST_HOST": '"$(BUILT_PRODUCTS_DIR)/LumaClock.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/LumaClock"',
}


def settings_block(settings: dict[str, str]) -> str:
    lines = []
    for key in sorted(settings):
        value = settings[key]
        lines.append(f"\t\t\t\t{key} = {value};")
    return "\n".join(lines)


configs: list[str] = []


def add_config(key: str, name: str, settings: dict[str, str]) -> str:
    cid = uid(f"config:{key}:{name}")
    configs.append(
        f"\t\t{cid} /* {name} */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n{settings_block(settings)}\n\t\t\t}};\n\t\t\tname = {name};\n\t\t}};"
    )
    return cid


proj_debug = add_config("project", "Debug", PROJECT_DEBUG)
proj_release = add_config("project", "Release", PROJECT_RELEASE)
app_debug = add_config("app", "Debug", APP_SETTINGS)
app_release = add_config("app", "Release", APP_SETTINGS)
widget_debug = add_config("widget", "Debug", WIDGET_SETTINGS)
widget_release = add_config("widget", "Release", WIDGET_SETTINGS)
tests_debug = add_config("tests", "Debug", TESTS_SETTINGS)
tests_release = add_config("tests", "Release", TESTS_SETTINGS)

config_lists = [
    ("project", [(proj_debug, "Debug"), (proj_release, "Release")]),
    ("app", [(app_debug, "Debug"), (app_release, "Release")]),
    ("widget", [(widget_debug, "Debug"), (widget_release, "Release")]),
    ("tests", [(tests_debug, "Debug"), (tests_release, "Release")]),
]
config_list_entries = []
for key, entries in config_lists:
    cid = uid(f"configlist:{key}")
    config_list_entries.append(
        "\t\t"
        + cid
        + " /* Build configuration list for "
        + key
        + " */ = {\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = (\n"
        + "".join(f"\t\t\t\t{eid} /* {name} */,\n" for eid, name in entries)
        + "\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;\n\t\t\tdefaultConfigurationName = Release;\n\t\t};"
    )

project_config_list = uid("configlist:project")
app_config_list = uid("configlist:app")
widget_config_list = uid("configlist:widget")
tests_config_list = uid("configlist:tests")


def phase(pid: str, isa: str, files: list[str], extra: str = "") -> str:
    lines = [f"\t\t{pid} /* {isa} */ = {{", f"\t\t\tisa = {isa};", "\t\t\tbuildActionMask = 2147483647;", "\t\t\tfiles = ("]
    for f in files:
        lines.append(f"\t\t\t\t{f},")
    lines.append("\t\t\t);")
    if extra:
        lines.append(extra)
    lines.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    lines.append("\t\t};")
    return "\n".join(lines)


def build_file_line(bfid: str) -> str:
    for entry in build_files:
        if entry.lstrip().startswith(bfid + " "):
            comment = entry.split("/* ", 1)[1].split(" */", 1)[0]
            return f"\t\t\t\t{bfid} /* {comment} */,"
    return f"\t\t\t\t{bfid},"


def phase_with_comments(pid: str, isa: str, ids: list[str], extra_lines: list[str] | None = None) -> str:
    lines = [f"\t\t{pid} = {{", f"\t\t\tisa = {isa};", "\t\t\tbuildActionMask = 2147483647;", "\t\t\tfiles = ("]
    for bfid in ids:
        lines.append(build_file_line(bfid))
    lines.append("\t\t\t);")
    for extra in extra_lines or []:
        lines.append(extra)
    lines.append("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    lines.append("\t\t};")
    return "\n".join(lines)


app_source_ids = [uid(f"buildfile:app") for _ in APP + CORE + UI]
# Build file ids are keyed by target + path to stay unique across targets.
def build_id(target: str, path: str) -> str:
    return uid(f"buildfile:{target}:{path}")


# Rewrite build files with per-target path keys (unique ids).
build_files = []
app_source_ids = [add_build_file(f"app:{p}", refs[p], os.path.basename(p)) for p in APP + CORE + UI]
widget_source_ids = [add_build_file(f"widget:{p}", refs[p], os.path.basename(p)) for p in WIDGET + CORE + UI]
test_source_ids = [add_build_file(f"tests:{p}", refs[p], os.path.basename(p)) for p in TESTS]
app_resource_ids = [add_build_file(f"app-resources:{ASSETS}", refs[ASSETS], os.path.basename(ASSETS))]
widget_embed_build = uid("buildfile:embed-widget")
build_files.append(
    f"\t\t{widget_embed_build} /* LumaClockWidget.appex in Embed Foundation Extensions */ = {{isa = PBXBuildFile; fileRef = {widget_product_ref} /* LumaClockWidget.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};"
)

phases = [
    phase_with_comments(APP_SOURCES, "PBXSourcesBuildPhase", app_source_ids),
    phase_with_comments(APP_FRAMEWORKS, "PBXFrameworksBuildPhase", []),
    phase_with_comments(APP_RESOURCES, "PBXResourcesBuildPhase", app_resource_ids),
    phase_with_comments(APP_EMBED, "PBXCopyFilesBuildPhase", [widget_embed_build], [
        "\t\t\tdstPath = \"\";",
        "\t\t\tdstSubfolderSpec = 13;",
        "\t\t\tname = \"Embed Foundation Extensions\";",
    ]),
    phase_with_comments(WIDGET_SOURCES, "PBXSourcesBuildPhase", widget_source_ids),
    phase_with_comments(WIDGET_FRAMEWORKS, "PBXFrameworksBuildPhase", []),
    phase_with_comments(WIDGET_RESOURCES, "PBXResourcesBuildPhase", []),
    phase_with_comments(TESTS_SOURCES, "PBXSourcesBuildPhase", test_source_ids),
    phase_with_comments(TESTS_FRAMEWORKS, "PBXFrameworksBuildPhase", []),
    phase_with_comments(TESTS_RESOURCES, "PBXResourcesBuildPhase", []),
]

targets = [
    f"""\t\t{APP_TARGET} /* LumaClock */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {app_config_list} /* Build configuration list for PBXNativeTarget "LumaClock" */;
\t\t\tbuildPhases = (
\t\t\t\t{APP_SOURCES} /* Sources */,
\t\t\t\t{APP_FRAMEWORKS} /* Frameworks */,
\t\t\t\t{APP_RESOURCES} /* Resources */,
\t\t\t\t{APP_EMBED} /* Embed Foundation Extensions */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t\t{APP_DEP} /* PBXTargetDependency */,
\t\t\t);
\t\t\tname = LumaClock;
\t\t\tproductName = LumaClock;
\t\t\tproductReference = {app_product_ref} /* LumaClock.app */;
\t\t\tproductType = "com.apple.product-type.application";
\t\t}};""",
    f"""\t\t{WIDGET_TARGET} /* LumaClockWidget */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {widget_config_list} /* Build configuration list for PBXNativeTarget "LumaClockWidget" */;
\t\t\tbuildPhases = (
\t\t\t\t{WIDGET_SOURCES} /* Sources */,
\t\t\t\t{WIDGET_FRAMEWORKS} /* Frameworks */,
\t\t\t\t{WIDGET_RESOURCES} /* Resources */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t);
\t\t\tname = LumaClockWidget;
\t\t\tproductName = LumaClockWidget;
\t\t\tproductReference = {widget_product_ref} /* LumaClockWidget.appex */;
\t\t\tproductType = "com.apple.product-type.app-extension";
\t\t}};""",
    f"""\t\t{TESTS_TARGET} /* LumaClockTests */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {tests_config_list} /* Build configuration list for PBXNativeTarget "LumaClockTests" */;
\t\t\tbuildPhases = (
\t\t\t\t{TESTS_SOURCES} /* Sources */,
\t\t\t\t{TESTS_FRAMEWORKS} /* Frameworks */,
\t\t\t\t{TESTS_RESOURCES} /* Resources */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t\t{TESTS_DEP} /* PBXTargetDependency */,
\t\t\t);
\t\t\tname = LumaClockTests;
\t\t\tproductName = LumaClockTests;
\t\t\tproductReference = {tests_product_ref} /* LumaClockTests.xctest */;
\t\t\tproductType = "com.apple.product-type.bundle.unit-test";
\t\t}};""",
]

proxies = [
    f"""\t\t{APP_DEP_PROXY} /* PBXContainerItemProxy */ = {{
\t\t\tisa = PBXContainerItemProxy;
\t\t\tcontainerPortal = {PROJECT_ID} /* Project object */;
\t\t\tproxyType = 1;
\t\t\tremoteGlobalIDString = {WIDGET_TARGET};
\t\t\tremoteInfo = LumaClockWidget;
\t\t}};""",
    f"""\t\t{TESTS_DEP_PROXY} /* PBXContainerItemProxy */ = {{
\t\t\tisa = PBXContainerItemProxy;
\t\t\tcontainerPortal = {PROJECT_ID} /* Project object */;
\t\t\tproxyType = 1;
\t\t\tremoteGlobalIDString = {APP_TARGET};
\t\t\tremoteInfo = LumaClock;
\t\t}};""",
]

dependencies = [
    f"""\t\t{APP_DEP} /* PBXTargetDependency */ = {{
\t\t\tisa = PBXTargetDependency;
\t\t\ttarget = {WIDGET_TARGET} /* LumaClockWidget */;
\t\t\ttargetProxy = {APP_DEP_PROXY} /* PBXContainerItemProxy */;
\t\t}};""",
    f"""\t\t{TESTS_DEP} /* PBXTargetDependency */ = {{
\t\t\tisa = PBXTargetDependency;
\t\t\ttarget = {APP_TARGET} /* LumaClock */;
\t\t\ttargetProxy = {TESTS_DEP_PROXY} /* PBXContainerItemProxy */;
\t\t}};""",
]

project = f"""\t\t{PROJECT_ID} /* Project object */ = {{
\t\t\tisa = PBXProject;
\t\t\tattributes = {{
\t\t\t\tBuildIndependentTargetsInParallel = 1;
\t\t\t\tLastSwiftUpdateCheck = 2700;
\t\t\t\tLastUpgradeCheck = 2700;
\t\t\t\tTargetAttributes = {{
\t\t\t\t\t{APP_TARGET} = {{
\t\t\t\t\t\tCreatedOnToolsVersion = 27.0;
\t\t\t\t\t}};
\t\t\t\t\t{WIDGET_TARGET} = {{
\t\t\t\t\t\tCreatedOnToolsVersion = 27.0;
\t\t\t\t\t}};
\t\t\t\t\t{TESTS_TARGET} = {{
\t\t\t\t\t\tCreatedOnToolsVersion = 27.0;
\t\t\t\t\t\tTestTargetID = {APP_TARGET};
\t\t\t\t\t}};
\t\t\t\t}};
\t\t\t}};
\t\t\tbuildConfigurationList = {project_config_list} /* Build configuration list for PBXProject "LumaClock" */;
\t\t\tcompatibilityVersion = "Xcode 14.0";
\t\t\tdevelopmentRegion = en;
\t\t\thasScannedForEncodings = 0;
\t\t\tknownRegions = (
\t\t\t\ten,
\t\t\t\tBase,
\t\t\t);
\t\t\tmainGroup = {MAIN_GROUP};
\t\t\tproductRefGroup = {PRODUCTS_GROUP} /* Products */;
\t\t\tprojectDirPath = "";
\t\t\tprojectRoot = "";
\t\t\ttargets = (
\t\t\t\t{APP_TARGET} /* LumaClock */,
\t\t\t\t{WIDGET_TARGET} /* LumaClockWidget */,
\t\t\t\t{TESTS_TARGET} /* LumaClockTests */,
\t\t\t);
\t\t}};"""

pbxproj = f"""// !$*UTF8*$!
{{
\tarchiveVersion = 1;
\tclasses = {{
\t}};
\tobjectVersion = 56;
\tobjects = {{

/* Begin PBXBuildFile section */
{chr(10).join(build_files)}
/* End PBXBuildFile section */

/* Begin PBXContainerItemProxy section */
{chr(10).join(proxies)}
/* End PBXContainerItemProxy section */

/* Begin PBXCopyFilesBuildPhase section */
{chr(10).join(p for p in phases if "PBXCopyFilesBuildPhase" in p)}
/* End PBXCopyFilesBuildPhase section */

/* Begin PBXFileReference section */
{chr(10).join(file_refs)}
/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
{chr(10).join(p for p in phases if "PBXFrameworksBuildPhase" in p)}
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
{chr(10).join(groups)}
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
{chr(10).join(targets)}
/* End PBXNativeTarget section */

/* Begin PBXProject section */
{project}
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
{chr(10).join(p for p in phases if "PBXResourcesBuildPhase" in p)}
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
{chr(10).join(p for p in phases if "PBXSourcesBuildPhase" in p)}
/* End PBXSourcesBuildPhase section */

/* Begin PBXTargetDependency section */
{chr(10).join(dependencies)}
/* End PBXTargetDependency section */

/* Begin XCBuildConfiguration section */
{chr(10).join(configs)}
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
{chr(10).join(config_list_entries)}
/* End XCConfigurationList section */
\t}};
\trootObject = {PROJECT_ID} /* Project object */;
}}
"""

xcodeproj = ROOT / "LumaClock.xcodeproj"
if not xcodeproj.exists():
    xcodeproj.mkdir()
(xcodeproj / "project.pbxproj").write_text(pbxproj)

# --- Shared scheme -----------------------------------------------------------

scheme = f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "2700"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{APP_TARGET}"
               BuildableName = "LumaClock.app"
               BlueprintName = "LumaClock"
               ReferencedContainer = "container:LumaClock.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES"
      shouldAutocreateTestPlan = "YES">
      <Testables>
         <TestableReference
            skipped = "NO"
            parallelizable = "NO">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{TESTS_TARGET}"
               BuildableName = "LumaClockTests.xctest"
               BlueprintName = "LumaClockTests"
               ReferencedContainer = "container:LumaClock.xcodeproj">
            </BuildableReference>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{APP_TARGET}"
            BuildableName = "LumaClock.app"
            BlueprintName = "LumaClock"
            ReferencedContainer = "container:LumaClock.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{APP_TARGET}"
            BuildableName = "LumaClock.app"
            BlueprintName = "LumaClock"
            ReferencedContainer = "container:LumaClock.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""

schemes = xcodeproj / "xcshareddata" / "xcschemes"
if not schemes.exists():
    schemes.mkdir(parents=True)
(schemes / "LumaClock.xcscheme").write_text(scheme)

print(
    f"Generated {xcodeproj / 'project.pbxproj'} "
    f"(app: {len(APP)} + {len(CORE)} + {len(UI)} sources, widget: {len(WIDGET)} + {len(CORE)} + {len(UI)} sources, tests: {len(TESTS)} sources)"
)
