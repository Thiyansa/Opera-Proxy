#!/bin/bash

BINARY_PATH="/usr/local/bin/opera-proxy"
DOWNLOAD_URL="https://github.com/Thiyansa/Opera-Proxy/releases/latest/download/opera-proxy.linux-amd64"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
GRAY='\033[0;90m'
NC='\033[0m' # No Color

start_proxies() {
    echo -e "${YELLOW}[*] Stopping existing opera-proxy screen sessions (if any)...${NC}"
    screen -X -S opera-eu quit 2>/dev/null || true
    screen -X -S opera-as quit 2>/dev/null || true
    screen -X -S opera-am quit 2>/dev/null || true

    echo -e "${CYAN}[*] Starting Opera Proxy for all 3 regions...${NC}"
    screen -dmS opera-eu "$BINARY_PATH" -country EU -bind-address 127.0.0.1:18081
    screen -dmS opera-as "$BINARY_PATH" -country AS -bind-address 127.0.0.1:18082
    screen -dmS opera-am "$BINARY_PATH" -country AM -bind-address 127.0.0.1:18083
    sleep 2
}

install_opera() {
    echo -e "\n${CYAN}[1/3] Checking required packages (wget, screen)...${NC}"
    if ! command -v wget &> /dev/null || ! command -v screen &> /dev/null; then
        sudo apt-get update -y
        sudo apt-get install -y wget screen
    fi

    echo -e "${CYAN}[2/3] Downloading opera-proxy...${NC}"
    if sudo wget -q --show-progress -O "$BINARY_PATH" "$DOWNLOAD_URL"; then
        sudo chmod +x "$BINARY_PATH"
    else
        echo -e "${RED}[✘] Download failed! Please check the URL or network.${NC}"
        exit 1
    fi

    echo -e "${CYAN}[3/3] Starting services...${NC}"
    start_proxies

    echo -e "\n${GREEN}[✔] Installation and startup successful!${NC}"
    check_status
}

check_status() {
    echo ""
    echo -e "${CYAN}┌─────────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${WHITE}                   OPERA PROXY STATUS                    ${CYAN}│${NC}"
    echo -e "${CYAN}├─────────────────────────────────────────────────────────┤${NC}"

    if [ -f "$BINARY_PATH" ]; then
        printf "${CYAN}│${NC} Binary : ${GREEN}%-46s${NC} ${CYAN}│${NC}\n" "Installed ($BINARY_PATH)"
    else
        printf "${CYAN}│${NC} Binary : ${RED}%-46s${NC} ${CYAN}│${NC}\n" "Not Installed"
    fi

    echo -e "${CYAN}├─────────────────┬────────────┬──────────────────────────┤${NC}"
    printf "${CYAN}│${WHITE} %-15s ${CYAN}│${WHITE} %-10s ${CYAN}│${WHITE} %-24s ${CYAN}│${NC}\n" "Region" "Status" "Proxy Address"
    echo -e "${CYAN}├─────────────────┼────────────┼──────────────────────────┤${NC}"

    for region in "opera-eu:18081:Europe (EU)" "opera-as:18082:Asia (AS)" "opera-am:18083:Americas (AM)"; do
        IFS=":" read -r name port label <<< "$region"
        if screen -list | grep -q "\.${name}[[:space:]]"; then
            printf "${CYAN}│${NC} %-15s ${CYAN}│${GREEN} %-10s ${CYAN}│${YELLOW} %-24s ${CYAN}│${NC}\n" "$label" "● RUNNING" "http://127.0.0.1:${port}"
        else
            printf "${CYAN}│${NC} %-15s ${CYAN}│${RED} %-10s ${CYAN}│${GRAY} %-24s ${CYAN}│${NC}\n" "$label" "● STOPPED" "-"
        fi
    done

    echo -e "${CYAN}└─────────────────┴────────────┴──────────────────────────┘${NC}"
    echo ""
}

uninstall_opera() {
    echo -e "\n${YELLOW}[*] Stopping all opera-proxy screen sessions...${NC}"
    screen -X -S opera-eu quit 2>/dev/null || true
    screen -X -S opera-as quit 2>/dev/null || true
    screen -X -S opera-am quit 2>/dev/null || true

    echo -e "${YELLOW}[*] Removing opera-proxy binary...${NC}"
    sudo rm -f "$BINARY_PATH"

    echo -e "\n${GREEN}[✔] Opera Proxy has been completely uninstalled!${NC}\n"
}

show_menu() {
    clear
    echo -e "${CYAN}╔═════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${WHITE}              OPERA PROXY MANAGER (LINUX)                ${CYAN}║${NC}"
    echo -e "${CYAN}╠═════════════════════════════════════════════════════════╣${NC}"
    echo -e "${CYAN}║${NC}  ${GREEN}1)${NC} Install / Update & Start Opera Proxy                ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}  ${BLUE}2)${NC} Check Status                                        ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}  ${YELLOW}3)${NC} Restart Proxies                                     ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}  ${RED}4)${NC} Uninstall Opera Proxy                               ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}  ${GRAY}0)${NC} Exit                                                ${CYAN}║${NC}"
    echo -e "${CYAN}╚═════════════════════════════════════════════════════════╝${NC}"
    echo -ne "${WHITE}Select an option [0-4]: ${NC}"
    read -r choice < /dev/tty

    case "$choice" in
        1) install_opera ;;
        2) check_status ;;
        3)
            if [ -f "$BINARY_PATH" ]; then
                start_proxies
                check_status
            else
                echo -e "\n${RED}[✘] Opera Proxy is not installed. Please select option 1 first.${NC}\n"
            fi
            ;;
        4) uninstall_opera ;;
        0) echo -e "${CYAN}Exiting...${NC}"; exit 0 ;;
        *) echo -e "\n${RED}[✘] Invalid option! Please choose between 0 and 4.${NC}\n" ;;
    esac
}

show_menu
