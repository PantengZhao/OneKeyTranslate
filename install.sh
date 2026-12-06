#!/bin/bash
# Installs or updates 一键译 (OneKeyTranslate.app) from the latest GitHub release:
#
#   curl -fsSL https://raw.githubusercontent.com/PantengZhao/OneKeyTranslate/main/install.sh | bash
#
# An existing copy in /Applications or ~/Applications is updated where it is; otherwise the app goes into
# /Applications, or ~/Applications when /Applications isn't writable. It then opens the app.
#   ONEKEYTRANSLATE_DIR=<folder>   install into that folder instead
#   ONEKEYTRANSLATE_NO_OPEN=1      don't open the app afterwards
set -euo pipefail

REPO="PantengZhao/OneKeyTranslate"
NAME="OneKeyTranslate.app"

say() { printf '%s\n' "$*"; }
die() { printf '一键译安装失败：%s\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || die "只支持 macOS"
major=$(sw_vers -productVersion | cut -d. -f1)
[ "$major" -ge 13 ] || die "需要 macOS 13 或更新，这台是 $(sw_vers -productVersion)"

if [ -n "${ONEKEYTRANSLATE_DIR:-}" ]; then
    DIR="$ONEKEYTRANSLATE_DIR"
elif [ -d "/Applications/$NAME" ]; then
    DIR="/Applications"
elif [ -d "$HOME/Applications/$NAME" ]; then
    DIR="$HOME/Applications"
elif [ -w "/Applications" ]; then
    DIR="/Applications"
else
    DIR="$HOME/Applications"
fi
mkdir -p "$DIR"
TARGET="$DIR/$NAME"

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

say "查找最新版本……"
curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" -o "$WORK/release.json" ||
    die "连不上 GitHub，稍后再试"
TAG=$(plutil -extract tag_name raw -o - "$WORK/release.json" 2>/dev/null) || die "没读到版本号"
URL="" DIGEST=""
for i in 0 1 2 3 4 5 6 7 8 9; do
    asset=$(plutil -extract "assets.$i.browser_download_url" raw -o - "$WORK/release.json" 2>/dev/null) || break
    case "$asset" in
        *.zip)
            URL="$asset"
            DIGEST=$(plutil -extract "assets.$i.digest" raw -o - "$WORK/release.json" 2>/dev/null || true)
            break ;;
    esac
done
[ -n "$URL" ] || die "$TAG 里没有安装包"

say "下载 $TAG ……"
curl -fL --progress-bar "$URL" -o "$WORK/app.zip" || die "下载失败"
if [ -n "$DIGEST" ] && [ "${DIGEST%%:*}" = "sha256" ]; then
    actual=$(shasum -a 256 "$WORK/app.zip" | cut -d' ' -f1)
    [ "$actual" = "${DIGEST#sha256:}" ] || die "安装包校验不通过（SHA-256 不一致），请重试"
    say "SHA-256 校验通过"
fi
ditto -x -k "$WORK/app.zip" "$WORK/unzipped"
[ -d "$WORK/unzipped/$NAME" ] || die "安装包里没有 $NAME"
codesign --verify --strict "$WORK/unzipped/$NAME" 2>/dev/null || die "安装包签名不完整，请重新下载"

# Quit the copy being replaced, so the new one can take over the shortcuts.
for pid in $(pgrep -x OneKeyTranslate || true); do
    case "$(ps -o comm= -p "$pid" 2>/dev/null)" in
        "$TARGET"/*) kill "$pid" 2>/dev/null || true; sleep 1 ;;
    esac
done

rm -rf "$TARGET"
ditto "$WORK/unzipped/$NAME" "$TARGET"
# Downloaded with curl it carries no quarantine flag; clear it anyway in case the folder adds one.
xattr -dr com.apple.quarantine "$TARGET" 2>/dev/null || true
say "已安装到 $TARGET（$TAG）"

if [ -z "${ONEKEYTRANSLATE_NO_OPEN:-}" ]; then
    open "$TARGET"
    say "已经打开，菜单栏右上角会出现「译」。"
fi
say ""
say "还剩两步要你自己点："
say "  1. 菜单栏「译」→「模型」选一个，再「设置 … API Key」粘贴你的 Key（只存在本机钥匙串）。"
say "  2. 系统设置 → 隐私与安全性 → 辅助功能，打开 OneKeyTranslate。"
say "     更新后如果提示没有权限：在那里先删掉 OneKeyTranslate，再重新添加一次。"
