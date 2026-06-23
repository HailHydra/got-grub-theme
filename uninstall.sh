#!/usr/bin/env bash
set -euo pipefail

THEME_NAME="${THEME_NAME:-got-grub-theme}"
DEST_PARENT="${DEST_PARENT:-/boot/grub/themes}"
DEST_DIR="${DEST_PARENT}/${THEME_NAME}"
GRUB_DEFAULT="${GRUB_DEFAULT:-/etc/default/grub}"

need_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    echo "Run this uninstaller as root: sudo ./uninstall.sh" >&2
    exit 1
  fi
}

remove_theme_files() {
  if [[ -d "${DEST_DIR}" ]]; then
    rm -rf "${DEST_DIR}"
    echo "Removed ${DEST_DIR}"
  else
    echo "Theme directory not found: ${DEST_DIR}"
  fi
}

remove_grub_theme_setting() {
  if [[ ! -f "${GRUB_DEFAULT}" ]]; then
    echo "Could not find ${GRUB_DEFAULT}; skipping GRUB setting cleanup." >&2
    return
  fi

  local backup="${GRUB_DEFAULT}.bak.$(date +%Y%m%d%H%M%S)"
  cp -a "${GRUB_DEFAULT}" "${backup}"
  echo "Backed up ${GRUB_DEFAULT} to ${backup}"

  sed -i "\|^GRUB_THEME=\"${DEST_DIR}/theme.txt\"|d" "${GRUB_DEFAULT}"
  sed -i "\|^GRUB_THEME=${DEST_DIR}/theme.txt|d" "${GRUB_DEFAULT}"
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
      echo "Theme removed, but could not find /boot/grub or /boot/grub2 for grub-mkconfig." >&2
      echo "Run grub-mkconfig manually for your distribution." >&2
      exit 1
    fi
  else
    echo "Theme removed, but neither update-grub nor grub-mkconfig was found." >&2
    echo "Regenerate your GRUB configuration manually." >&2
    exit 1
  fi
}

main() {
  need_root
  remove_theme_files
  remove_grub_theme_setting
  update_grub_config

  echo "Uninstalled ${THEME_NAME}"
}

main "$@"
