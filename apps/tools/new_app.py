#!/usr/bin/env python3
"""Creates the project files for one app in apps/<slug>. Safe to re-run: it rewrites only project files."""
import sys, os, shutil

slug, name, package, bg = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
root = os.path.join(os.path.dirname(__file__), "..", slug)
os.makedirs(root, exist_ok=True)

project = f"""; Engine configuration file.

config_version=5

[application]

config/name="{name}"
run/main_scene="res://main.tscn"
config/version="1.0.0"
config/icon="res://icon/icon_192.png"
boot_splash/bg_color=Color(0.09, 0.1, 0.14, 1)
boot_splash/show_image=false
config/features=PackedStringArray("4.6", "GL Compatibility")
config/quit_on_go_back=false

[autoload]

Save="*res://kit/save.gd"
Sfx="*res://kit/sfx.gd"

[debug]

gdscript/warnings/untyped_declaration=1

[display]

window/size/viewport_width=1080
window/size/viewport_height=1920
window/size/window_width_override=540
window/size/window_height_override=960
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"
window/handheld/orientation=1

[input_devices]

pointing/emulate_touch_from_mouse=true

[rendering]

renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
textures/vram_compression/import_etc2_astc=true
"""
open(os.path.join(root, "project.godot"), "w").write(project)

presets = f"""[preset.0]

name="Android"
platform="Android"
runnable=true
advanced_options=false
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter="tests/*, tools/*, addons/*"
export_path="build/{slug}.apk"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.0.options]

custom_template/debug=""
custom_template/release=""
gradle_build/use_gradle_build=false
gradle_build/gradle_build_directory=""
gradle_build/android_source_template=""
gradle_build/compress_native_libraries=false
gradle_build/export_format=0
gradle_build/min_sdk=""
gradle_build/target_sdk=""
gradle_build/custom_theme_attributes={{}}
architectures/armeabi-v7a=true
architectures/arm64-v8a=true
architectures/x86=false
architectures/x86_64=false
version/code=1
version/name=""
package/unique_name="{package}"
package/name="{name}"
package/signed=false
package/app_category=2
package/retain_data_on_uninstall=false
package/exclude_from_recents=false
package/show_in_android_tv=false
package/show_in_app_library=true
package/show_as_launcher_app=false
launcher_icons/main_192x192="res://icon/icon_192.png"
launcher_icons/adaptive_foreground_432x432="res://icon/foreground.png"
launcher_icons/adaptive_background_432x432="res://icon/background.png"
launcher_icons/adaptive_monochrome_432x432=""
graphics/opengl_debug=false
xr_features/xr_mode=0
screen/immersive_mode=true
screen/edge_to_edge=false
screen/support_small=true
screen/support_normal=true
screen/support_large=true
screen/support_xlarge=true
screen/background_color=Color(0.09, 0.1, 0.14, 1)
user_data_backup/allow=false
command_line/extra_args=""
apk_expansion/enable=false
apk_expansion/SALT=""
apk_expansion/public_key=""
permissions/custom_permissions=PackedStringArray()
permissions/vibrate=true
"""
open(os.path.join(root, "export_presets.cfg"), "w").write(presets)

scene = """[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://main.gd" id="1"]

[node name="Main" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")
"""
open(os.path.join(root, "main.tscn"), "w").write(scene)

open(os.path.join(root, ".gitignore"), "w").write(".godot/\nbuild/\naddons/\n")

kit = os.path.join(root, "kit")
if os.path.isdir(kit):
    shutil.rmtree(kit)
shutil.copytree(os.path.join(os.path.dirname(__file__), "..", "_kit"), kit,
                ignore=shutil.ignore_patterns("*.uid", "*.import"))

# Launcher icon: a rounded tile in the accent colour with a simple mark drawn by draw_icon.py.
from draw_icon import draw
draw(slug, bg, os.path.join(root, "icon"))
