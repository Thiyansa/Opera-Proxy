#!/bin/bash

BINARY_PATH="/usr/local/bin/opera-proxy"
DOWNLOAD_URL="https://github.com/Thiyansa/Opera-Proxy/releases/latest/download/opera-proxy.linux-amd64"

start_proxies() {
    echo "Stopping existing opera-proxy screen sessions (if any)..."
    screen -X -S opera-eu quit 2>/dev/null || true
    screen -X -S opera-as quit 2>/dev/null || true
    screen -X -S opera-am quit 2>/dev/null || true

    echo "Starting Opera Proxy for all 3 regions..."
    screen -dmS opera-eu "$BINARY_PATH" -country EU -bind-address 127.0.0.1:18081
    screen -dmS opera-as "$BINARY_PATH" -country AS -bind-address 127.0.0.1:18082
    screen -dmS opera-am "$BINARY_PATH" -country AM -bind-address 127.0.0.1:18083
    sleep 2
}

install_opera() {
    echo "1. Checking required packages (wget, screen)..."
    if ! command -v wget &> /dev/null || ! command -v screen &> /dev/null; then
        sudo apt-get update -y
        sudo apt-get install -y wget screen
    fi

    echo "2. Downloading opera-proxy..."
    sudo wget -O "$BINARY_PATH" "$DOWNLOAD_URL"
    sudo chmod +x "$BINARY_PATH"

    echo "3. Starting services..."
    start_proxies

    echo "-----------------------------------------"
    echo "Installation and startup successful!"
    echo "EU Proxy: http://127.0.0.1:18081"
    echo "AS Proxy: http://127.0.0.1:18082"
    echo "AM Proxy: http://127.0.0.1:18083"
    echo "-----------------------------------------"
    check_status
}

check_status() {
    echo "========================================="
    echo "        Opera Proxy Status               "
    echo "========================================="
    if [ -f "$BINARY_PATH" ]; then
        echo "Binary: Installed ($BINARY_PATH)"
    else
        echo "Binary: Not Installed"
    fi
    echo "-----------------------------------------"

    for region in "opera-eu:18081:Europe (EU)" "opera-as:18082:Asia (AS)" "opera-am:18083:Americas (AM)"; do
        IFS=":" read -r name port label <<< "$region"
        if screen -list | grep -q "\.${name}[[:space:]]"; then
            echo -e "[$label]  : RUNNING  -> http://127.0.0.1:${port}"
        else
            echo -e "[$label]  : STOPPED"
        fi
    done
    echo "========================================="
}

uninstall_opera() {
    echo "Stopping all opera-proxy screen sessions..."
    screen -X -S opera-eu quit 2>/dev/null || true
    screen -X -S opera-as quit 2>/dev/null || true
    screen -X -S opera-am quit 2>/dev/null || true

    echo "Removing opera-proxy binary..."
    sudo rm -f "$BINARY_PATH"

    echo "-----------------------------------------"
    echo "Opera Proxy has been completely uninstalled!"
    echo "-----------------------------------------"
}

show_menu() {
    clear
    echo "========================================="
    echo "      Opera Proxy Manager (Linux)        "
    echo "========================================="
    echo "1) Install / Update & Start Opera Proxy"
    echo "2) Check Status"
    echo "3) Restart Proxies"
    echo "4) Uninstall Opera Proxy"
    echo "0) Exit"
    echo "========================================="
    read -p "Select an option [0-4]: " choice < /dev/tty

    case "$choice" in
        1) install_opera ;;
        2) check_status ;;
        3)
            if [ -f "$BINARY_PATH" ]; then
                start_proxies
                check_status
            else
                echo "Opera Proxy is not installed. Please select option 1 first."
            fi
            ;;
        4) uninstall_opera ;;
        0) echo "Exiting..."; exit 0 ;;
        *) echo "Invalid option!" ;;
    esac
}

show_menu
