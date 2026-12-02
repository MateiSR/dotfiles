#!/usr/bin/env bash
# Builds ironbar against patched hyprland and system-tray crates into ~/.local/bin (shadows the package).
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
src=$HOME/.local/src/ironbar-patched

rm -rf "$src"
mkdir -p "$src"
git clone -q --depth 1 --branch v0.19.1 https://github.com/JakeStanger/ironbar.git "$src/ironbar"
git clone -q --depth 1 --branch 0.4.0-beta.3 https://github.com/hyprland-community/hyprland-rs.git "$src/hyprland-rs"
git clone -q --depth 1 --branch v0.8.9 https://github.com/JakeStanger/system-tray.git "$src/system-tray"
git -C "$src/hyprland-rs" apply "$here/hyprland-rs-special-workspaces.patch"
git -C "$src/system-tray" apply "$here/system-tray-slow-items.patch"
printf '\n[patch.crates-io]\nhyprland = { path = "../hyprland-rs" }\nsystem-tray = { path = "../system-tray" }\n' >>"$src/ironbar/Cargo.toml"

cd "$src/ironbar"
cargo build --release
install -Dm755 target/release/ironbar "$HOME/.local/bin/ironbar"
