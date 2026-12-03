#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
用法:
  quick-install.sh [all|retro|atelier]

参数:
  all      安装全部 12 款屏保（默认：Retro 4 款 + Atelier 8 款）
  retro    仅安装 Macintosh Retro Savers（4 款）
  atelier  仅安装 Atelier macOS Savers（8 款）

环境变量:
  VERSION  指定要安装的 Release 版本（默认为 latest，也可设为如 v2.0.1）
EOF
}

download_file() {
  local url="$1"
  local dest="$2"
  curl --fail --location --show-error --silent \
    --proto '=https' --tlsv1.2 \
    --retry 3 --connect-timeout 15 --speed-time 30 --speed-limit 1024 \
    "$url" -o "$dest"
}

resolve_latest_tag() {
  local repo="$1"
  local effective_url
  effective_url="$(
    curl --fail --location --show-error --silent --head \
      --proto '=https' --tlsv1.2 \
      --retry 3 --connect-timeout 15 --max-time 30 \
      -o /dev/null -w '%{url_effective}' \
      "https://github.com/${repo}/releases/latest"
  )"
  local tag="${effective_url##*/}"
  if [[ -z "$tag" || ! "$tag" =~ ^v[0-9A-Za-z._-]+$ ]]; then
    return 1
  fi
  printf '%s\n' "$tag"
}

main() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "错误：本安装脚本仅支持 macOS。" >&2
    exit 1
  fi

  local suite="${1:-all}"
  case "$suite" in
    all|retro|atelier) ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "错误：未知参数 '$suite'。" >&2
      usage
      exit 1
      ;;
  esac

  if [[ $# -gt 1 ]]; then
    echo "错误：参数过多。" >&2
    usage
    exit 1
  fi

  local version="${VERSION:-latest}"
  if [[ "$version" != "latest" && ! "$version" =~ ^v[0-9A-Za-z._-]+$ ]]; then
    echo "错误：非法的 VERSION 值 '$version'，仅支持 'latest' 或以 'v' 开头的版本号（如 v1.0.0）。" >&2
    exit 1
  fi

  local repo="seaskyx2/macintosh-retro-savers"
  local resolved_version="$version"
  if [[ "$version" == "latest" ]]; then
    echo "==> 正在解析最新 Release 版本..."
    if ! resolved_version="$(resolve_latest_tag "$repo")"; then
      echo "错误：无法解析最新 Release 版本。" >&2
      echo "提示：Release 可能仍在 GitHub Actions 构建中，请稍候前往 https://github.com/${repo}/releases 查看。" >&2
      exit 1
    fi
  fi

  local base_url="https://github.com/${repo}/releases/download/${resolved_version}"

  TMPDIR_WORK="$(mktemp -d)"
  STAGE_DIR=""
  BACKUP_DIR=""
  SWAPPED_NAMES=()
  INSTALL_COMMITTED=0

  cleanup() {
    local status=$?
    if [[ "$INSTALL_COMMITTED" -eq 0 && -n "${BACKUP_DIR:-}" && -d "$BACKUP_DIR" ]]; then
      if [[ ${#SWAPPED_NAMES[@]} -gt 0 ]]; then
        local name
        for name in "${SWAPPED_NAMES[@]}"; do
          rm -rf "${DEST:?}/${name}" 2>/dev/null || true
          if [[ -d "${BACKUP_DIR}/${name}" ]]; then
            mv "${BACKUP_DIR}/${name}" "${DEST}/${name}" 2>/dev/null || true
          fi
        done
      fi
    fi
    if [[ -n "${STAGE_DIR:-}" && -d "$STAGE_DIR" ]]; then
      rm -rf "$STAGE_DIR" 2>/dev/null || true
    fi
    if [[ -n "${BACKUP_DIR:-}" && -d "$BACKUP_DIR" ]]; then
      rm -rf "$BACKUP_DIR" 2>/dev/null || true
    fi
    if [[ -n "${TMPDIR_WORK:-}" && -d "$TMPDIR_WORK" ]]; then
      rm -rf "$TMPDIR_WORK" 2>/dev/null || true
    fi
    return "$status"
  }
  trap cleanup EXIT INT TERM

  echo "==> 正在获取校验清单 (VERSION=${resolved_version})..."
  if ! download_file "${base_url}/SHA256SUMS.txt" "$TMPDIR_WORK/SHA256SUMS.txt"; then
    echo "错误：无法下载 SHA256SUMS.txt。" >&2
    echo "提示：Release 可能仍在 GitHub Actions 构建中，请稍候前往 https://github.com/${repo}/releases 查看。" >&2
    exit 1
  fi

  local atelier_zip="AtelierSavers-All-macOS-Universal.zip"
  if ! awk -v target="$atelier_zip" '{ gsub(/\r$/, "", $2); if ($2 == target || $2 == ("*" target)) { found=1; exit } } END { exit !found }' "$TMPDIR_WORK/SHA256SUMS.txt"; then
    if awk -v target="AtelierSavers-All-6-macOS-Universal.zip" '{ gsub(/\r$/, "", $2); if ($2 == target || $2 == ("*" target)) { found=1; exit } } END { exit !found }' "$TMPDIR_WORK/SHA256SUMS.txt"; then
      atelier_zip="AtelierSavers-All-6-macOS-Universal.zip"
    fi
  fi

  local zips=()
  case "$suite" in
    retro)
      zips=("MacintoshRetroSavers-All-macOS-Universal.zip")
      ;;
    atelier)
      zips=("$atelier_zip")
      ;;
    all)
      zips=(
        "MacintoshRetroSavers-All-macOS-Universal.zip"
        "$atelier_zip"
      )
      ;;
  esac

  shopt -s nullglob

  local validated_savers=()
  local zip_name
  for zip_name in "${zips[@]}"; do
    local zip_path="$TMPDIR_WORK/$zip_name"
    echo "==> 正在下载 ${zip_name}..."
    download_file "${base_url}/${zip_name}" "$zip_path"

    local expected_sha
    expected_sha="$(awk -v target="$zip_name" '{ gsub(/\r$/, "", $2); if ($2 == target || $2 == ("*" target)) { print tolower($1); exit } }' "$TMPDIR_WORK/SHA256SUMS.txt")"
    if [[ -z "$expected_sha" || ! "$expected_sha" =~ ^[0-9a-f]{64}$ ]]; then
      echo "错误：SHA256SUMS.txt 中未找到 ${zip_name} 的有效校验值。" >&2
      exit 1
    fi

    local actual_sha
    actual_sha="$(shasum -a 256 "$zip_path" | awk '{print tolower($1)}')"
    if [[ "$actual_sha" != "$expected_sha" ]]; then
      echo "错误：${zip_name} SHA256 校验失败（期望 ${expected_sha}，实际 ${actual_sha}）。" >&2
      exit 1
    fi
    echo "    SHA256 校验通过。"

    local extract_dir="$TMPDIR_WORK/extract_${zip_name%.zip}"
    mkdir -p "$extract_dir"
    ditto -x -k "$zip_path" "$extract_dir"

    local zip_saver_count=0
    local saver
    for saver in "$extract_dir"/*.saver; do
      if [[ ! -d "$saver" || -L "$saver" ]]; then
        echo "错误：跳过非标准目录项 $saver" >&2
        exit 1
      fi
      local name
      name="$(basename "$saver")"
      if [[ ! "$name" =~ ^[A-Za-z0-9._-]+\.saver$ ]]; then
        echo "错误：非法的屏保包名称 '$name'" >&2
        exit 1
      fi
      if [[ ! -f "$saver/Contents/Info.plist" ]]; then
        echo "错误：屏保包缺少 Contents/Info.plist：$name" >&2
        exit 1
      fi
      if [[ -n "$(find "$saver" -type l 2>/dev/null)" ]]; then
        echo "错误：屏保包内包含非法符号链接：$name" >&2
        exit 1
      fi
      validated_savers+=("$saver")
      zip_saver_count=$((zip_saver_count + 1))
    done

    if [[ "$zip_saver_count" -eq 0 ]]; then
      echo "错误：压缩包 ${zip_name} 中未找到任何有效的 .saver 文件。" >&2
      exit 1
    fi
  done

  if [[ ${#validated_savers[@]} -eq 0 ]]; then
    echo "错误：未找到任何可安装的 .saver 文件。" >&2
    exit 1
  fi

  DEST="${HOME:?HOME 未设置}/Library/Screen Savers"
  mkdir -p "$DEST"

  STAGE_DIR="$(mktemp -d "${DEST}/.quick-install-stage.XXXXXX")"
  BACKUP_DIR="$(mktemp -d "${DEST}/.quick-install-backup.XXXXXX")"

  local saver
  for saver in "${validated_savers[@]}"; do
    local name
    name="$(basename "$saver")"
    ditto "$saver" "${STAGE_DIR}/${name}"
    xattr -dr com.apple.quarantine "${STAGE_DIR}/${name}" 2>/dev/null || true
  done

  local installed_count=0
  for saver in "${validated_savers[@]}"; do
    local name
    name="$(basename "$saver")"
    echo "==> 正在安装 ${name} -> ${DEST}/"
    SWAPPED_NAMES+=("$name")
    if [[ -e "${DEST}/${name}" ]]; then
      mv "${DEST}/${name}" "${BACKUP_DIR}/${name}"
    fi
    mv "${STAGE_DIR}/${name}" "${DEST}/${name}"
    installed_count=$((installed_count + 1))
  done

  # When installing v2.0+ Atelier suite, cleanly retire deprecated v1.0 bundles
  if [[ "$suite" != "retro" && "$atelier_zip" == "AtelierSavers-All-macOS-Universal.zip" ]]; then
    local legacy
    for legacy in "ChronoFlip.saver" "LuminTypo.saver" "MacintoshAtelier.saver" "SilkAurora.saver"; do
      if [[ -e "${DEST}/${legacy}" ]]; then
        SWAPPED_NAMES+=("$legacy")
        mv "${DEST}/${legacy}" "${BACKUP_DIR}/${legacy}"
      fi
    done
  fi

  INSTALL_COMMITTED=1
  rm -rf "$STAGE_DIR" "$BACKUP_DIR"
  STAGE_DIR=""
  BACKUP_DIR=""

  killall legacyScreenSaver 2>/dev/null || true
  killall ScreenSaverEngine 2>/dev/null || true

  echo ""
  echo "安装完成！共安装 ${installed_count} 款屏保（版本 ${resolved_version}）到：${DEST}"
  echo "请打开「系统设置 → 屏幕保护程序 → 其他」选择启用。"
}

main "$@"
