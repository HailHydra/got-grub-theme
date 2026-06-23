#!/usr/bin/env bash
set -euo pipefail

THEME_NAME="${THEME_NAME:-got-grub-theme}"
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_PARENT="${DEST_PARENT:-/boot/grub/themes}"
DEST_DIR="${DEST_PARENT}/${THEME_NAME}"
GRUB_DEFAULT="${GRUB_DEFAULT:-/etc/default/grub}"

need_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    echo "Run this installer as root: sudo ./install.sh" >&2
    exit 1
  fi
}

require_files() {
  local missing=0
  for file in theme.txt background.png got_title.png got.pf2; do
    if [[ ! -f "${SOURCE_DIR}/${file}" ]]; then
      echo "Missing required theme file: ${file}" >&2
      missing=1
    fi
  done

  if [[ "${missing}" -ne 0 ]]; then
    exit 1
  fi
}

copy_theme() {
  mkdir -p "${DEST_DIR}"

  find "${DEST_DIR}" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
  cp -a "${SOURCE_DIR}/theme.txt" \
        "${SOURCE_DIR}/background.png" \
        "${SOURCE_DIR}/got_title.png" \
        "${SOURCE_DIR}/GOT_TITLE.png" \
        "${SOURCE_DIR}/got.pf2" \
        "${SOURCE_DIR}/Cinzel-VariableFont_wght.ttf" \
        "${SOURCE_DIR}"/menu_select_*.png \
        "${DEST_DIR}/"
}

configure_grub_theme() {
  if [[ ! -f "${GRUB_DEFAULT}" ]]; then
    echo "Could not find ${GRUB_DEFAULT}" >&2
    exit 1
  fi

  local backup="${GRUB_DEFAULT}.bak.$(date +%Y%m%d%H%M%S)"
  cp -a "${GRUB_DEFAULT}" "${backup}"
  echo "Backed up ${GRUB_DEFAULT} to ${backup}"

  local theme_line="GRUB_THEME=\"${DEST_DIR}/theme.txt\""
  if grep -q '^GRUB_THEME=' "${GRUB_DEFAULT}"; then
    sed -i "s|^GRUB_THEME=.*|${theme_line}|" "${GRUB_DEFAULT}"
  elif grep -q '^#GRUB_THEME=' "${GRUB_DEFAULT}"; then
    sed -i "s|^#GRUB_THEME=.*|${theme_line}|" "${GRUB_DEFAULT}"
  else
    printf '\n%s\n' "${theme_line}" >> "${GRUB_DEFAULT}"
  fi
}

update_grub_config() {
  if command -v update-grub >/dev/null 2>&1; then
    update-grub
  elif command -v grub-mkconfig >/dev/null 2>&1; then
    if [[ -d /boot/grub ]]; then
      grub-mkconfig -o /boot/grub/grub.cfg
    elif [[ -d /boot/grub2 ]]; then
      grub-mkconfig -o /boot/grub2/grub.cfg
    else
      echo "GRUB theme installed, but could not find /boot/grub or /boot/grub2 for grub-mkconfig." >&2
      echo "Run grub-mkconfig manually for your distribution." >&2
      exit 1
    fi
  else
    echo "GRUB theme installed, but neither update-grub nor grub-mkconfig was found." >&2
    echo "Regenerate your GRUB configuration manually." >&2
    exit 1
  fi
}

main() {
  need_root
  require_files
  copy_theme
  configure_grub_theme
  update_grub_config

  echo "Installed ${THEME_NAME} to ${DEST_DIR}"
}

main "$@"
