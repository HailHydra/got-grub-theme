# GOT GRUB Theme

A Game of Thrones inspired custom GRUB boot menu theme.

## Preview

![GOT GRUB theme preview](/home/aditya22/Downloads/preview.jpeg)

The theme uses:

- `background.png` as the full-screen background.
- `got_title.png` as the title image.
- `got.pf2` and `Cinzel-VariableFont_wght.ttf` for the Cinzel-style text.
- `menu_select_*.png` files for the selected boot entry frame.

## Install

From this directory, run:

```bash
sudo ./install.sh
```

The installer copies the theme to:

```text
/boot/grub/themes/got-grub-theme
```

It then sets this line in `/etc/default/grub`:

```bash
GRUB_THEME="/boot/grub/themes/got-grub-theme/theme.txt"
```

Finally, it regenerates the GRUB configuration with `update-grub` or `grub-mkconfig`.

## Uninstall

Run:

```bash
sudo ./uninstall.sh
```

The uninstaller removes the installed theme directory, removes the matching `GRUB_THEME` setting, and regenerates the GRUB configuration.

## Customize the Theme

Edit `theme.txt` to change the GRUB menu layout, colors, fonts, and images.

Common settings:

```text
desktop-image: "background.png"

+ boot_menu {
    left = 28%
    top = 32%
    width = 44%
    height = 38%
    item_font = "Cinzel Regular 18"
    item_color = "#ffffff"
    selected_item_color = "#ffd700"
    item_height = 54
    item_padding = 16
    selected_item_pixmap_style = "menu_select_*.png"
}
```

After editing, reinstall the theme:

```bash
sudo ./install.sh
```

## Add Your Menu Notes Here

Use this space to document your custom boot menu entries, order, labels, or distro-specific GRUB changes.

```text
Menu entry notes:

1.
2.
3.

Custom GRUB files changed:

- /etc/default/grub:
- /etc/grub.d/40_custom:

Extra commands:

```

## Add Custom GRUB Menu Entries

Custom entries usually go in:

```text
/etc/grub.d/40_custom
```

After editing custom entries, regenerate GRUB:

```bash
sudo update-grub
```

If your distribution does not have `update-grub`, use:

```bash
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

Some distributions use `/boot/grub2/grub.cfg` instead.

## Manual Install

If you prefer to install manually:

```bash
sudo mkdir -p /boot/grub/themes/got-grub-theme
sudo cp -a theme.txt background.png got_title.png GOT_TITLE.png got.pf2 Cinzel-VariableFont_wght.ttf menu_select_*.png /boot/grub/themes/got-grub-theme/
sudo nano /etc/default/grub
```

Add or update:

```bash
GRUB_THEME="/boot/grub/themes/got-grub-theme/theme.txt"
```

Then regenerate GRUB:

```bash
sudo update-grub
```
