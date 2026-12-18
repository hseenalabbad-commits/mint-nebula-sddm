#!/bin/bash
THEME_DIR="/usr/share/sddm/themes/mint-nebula-sddm"
sudo mkdir -p "$THEME_DIR" /usr/share/icons/blank-cursor/cursors
sudo cp -r ./* "$THEME_DIR/"
sudo tee /usr/share/icons/blank-cursor/index.theme > /dev/null << 'EOT'
[Icon Theme]
Name=Blank Cursor
EOT
sudo sed -i 's/^Current=.*/Current=mint-nebula-sddm/' /etc/sddm.conf
sudo sed -i 's/^CursorTheme=.*/CursorTheme=blank-cursor/' /etc/sddm.conf
echo "Mint Nebula SDDM installed! Run: sddm-greeter --test-mode --theme $THEME_DIR"
