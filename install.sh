#!/bin/bash
set -e

BRAND="MrDaku95"
PANEL_DIR="/var/www/pterodactyl"

clear
echo "======================================"
echo "🔥 $BRAND PTERODACTYL INSTALLER 🔥"
echo "======================================"

if [ "$EUID" -ne 0 ]; then
  echo "❌ Run as root (sudo -i)"
  exit 1
fi

pause(){ read -rp "Press Enter to continue..."; }

check_panel(){
  if [ ! -d "$PANEL_DIR" ]; then
    echo "❌ Pterodactyl panel not found!"
    exit 1
  fi
}

install_deps(){
  apt update -y
  apt install -y curl wget git unzip redis-server cron jq nginx
  curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
  apt install -y nodejs
  systemctl enable redis-server cron nginx
  systemctl start redis-server cron nginx
  echo "✅ Dependencies installed"
}

install_blueprint(){
  curl -L https://github.com/BlueprintFramework/framework/releases/latest/download/blueprint.phar \
    -o /usr/local/bin/blueprint
  chmod +x /usr/local/bin/blueprint
  echo "✅ Blueprint installed"
}

install_theme(){
  check_panel
  echo "🎨 Choose Theme"
  echo "1) Blueprint Example Theme"
  echo "2) Skip"
  read -rp "Choice: " t
  cd "$PANEL_DIR"
  if [ "$t" = "1" ]; then
    rm -rf /tmp/theme
    git clone https://github.com/BlueprintFramework/example-theme.git /tmp/theme
    cp -r /tmp/theme/* resources/
    echo "✅ Theme installed"
  fi
}

rebuild(){
  check_panel
  cd "$PANEL_DIR"
  php artisan optimize:clear
  php artisan migrate --force
  npm install
  npm run build:production
  chown -R www-data:www-data "$PANEL_DIR"
  echo "✅ Panel rebuilt"
}

while true; do
  clear
  echo "🔥 $BRAND MENU 🔥"
  echo "1) Install Dependencies"
  echo "2) Install Blueprint"
  echo "3) Install Theme"
  echo "4) Rebuild Panel"
  echo "5) Exit"
  read -rp "Select: " c
  case $c in
    1) install_deps; pause ;;
    2) install_blueprint; pause ;;
    3) install_theme; pause ;;
    4) rebuild; pause ;;
    5) echo "👋 Bye from $BRAND"; exit 0 ;;
    *) echo "❌ Invalid"; pause ;;
  esac
done
