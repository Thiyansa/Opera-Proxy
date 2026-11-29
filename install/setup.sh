cat << 'EOF' > install_opera.sh
#!/bin/bash

set -e

echo "1. Checking required packages (wget, screen)..."
if ! command -v wget &> /dev/null || ! command -v screen &> /dev/null; then
    sudo apt-get update -y
    sudo apt-get install -y wget screen
fi

echo "2. Downloading opera-proxy..."
sudo wget -O /usr/local/bin/opera-proxy https://github.com/Thiyansa/opera-proxy/releases/latest/download/opera-proxy.linux-amd64
sudo chmod +x /usr/local/bin/opera-proxy

echo "3. Stopping existing opera-proxy screen sessions (if any)..."
screen -X -S opera-eu quit 2>/dev/null || true
screen -X -S opera-as quit 2>/dev/null || true
screen -X -S opera-am quit 2>/dev/null || true

echo "4. Starting Opera Proxy for all 3 regions..."
screen -dmS opera-eu /usr/local/bin/opera-proxy -country EU -bind-address 127.0.0.1:18081
screen -dmS opera-as /usr/local/bin/opera-proxy -country AS -bind-address 127.0.0.1:18082
screen -dmS opera-am /usr/local/bin/opera-proxy -country AM -bind-address 127.0.0.1:18083

sleep 2
echo "-----------------------------------------"
echo "Installation and startup successful!"
echo "EU Proxy: http://127.0.0.1:18081"
echo "AS Proxy: http://127.0.0.1:18082"
echo "AM Proxy: http://127.0.0.1:18083"
echo "-----------------------------------------"
screen -ls
EOF
