#!/bin/bash
# ████████╗░█████╗░██╗░░██╗░█████╗░██╗░░░██╗██████╗░███╗░░██╗
# ╚══██╔══╝██╔══██╗██║░██╔╝██╔══██╗██║░░░██║██╔══██╗████╗░██║
# ░░░██║░░░██║░░██║█████═╝░██║░░██║╚██╗░██╔╝██████╔╝██╔██╗██║
# ░░░██║░░░██║░░██║██╔═██╗░██║░░██║░╚████╔╝░██╔═══╝░██║╚████║
# ░░░██║░░░╚█████╔╝██║░╚██╗╚█████╔╝░░╚██╔╝░░██║░░░░░██║░╚███║
# ░░░╚═╝░░░░╚════╝░╚═╝░░╚═╝░╚════╝░░░░╚═╝░░░╚═╝░░░░░╚═╝░░╚══╝

YELLOW='\033[0;33m'
RED='\033[1;91m'
WHITE='\033[1;37m'
BG_HEADER='\033[40;1;37m'
NC='\033[0m'

REPO="https://raw.githubusercontent.com/gemilangkinasih/autoscript/main/"

fun_bar() {
    CMD[0]="$1"
    CMD[1]="$2"
    (
        [[ -e $HOME/fim ]] && rm -f $HOME/fim
        ${CMD[0]} >/dev/null 2>&1
        ${CMD[1]} >/dev/null 2>&1
        touch $HOME/fim
    ) >/dev/null 2>&1 &
    tput civis
    echo -ne "\033[0;33mPlease Wait Loading \033[1;37m- \033[0;33m["
    while true; do
        for ((i = 0; i < 18; i++)); do
            echo -ne "\033[0;32m#"
            sleep 0.1s
        done
        [[ -e $HOME/fim ]] && rm -f $HOME/fim && break
        echo -e "\033[0;33m]"
        sleep 1s
        tput cuu1
        tput dl1
        echo -ne "\033[0;33mPlease Wait Loading \033[1;37m- \033[0;33m["
    done
    echo -e "\033[0;33m]\033[1;37m -\033[1;32m OK !\033[1;37m"
    tput cnorm
}

res1() {
    cd /root
    local t=$(date +%s)

    # --- menu (perilaku lama) ---
    wget -q -O menu.zip "${REPO}menu/menu.zip?v=${t}"
    unzip -o menu.zip >/dev/null 2>&1
    chmod +x menu/* >/dev/null 2>&1
    mv menu/* /usr/local/sbin/ >/dev/null 2>&1
    rm -rf menu menu.zip

    # --- limit IP: vsip / vmip / vlip / vtrip ---
    # service vsip membaca /usr/bin/tendang
    # service vmip membaca /usr/bin/vmess   (dari files/vmessx)
    # service vlip membaca /usr/bin/vless   (dari files/vlessx)
    # service vtrip membaca /usr/bin/trojan (dari files/trojanx)
    wget -q -O /usr/bin/tendang "${REPO}files/tendang?v=${t}"  >/dev/null 2>&1
    wget -q -O /usr/bin/vmess   "${REPO}files/vmessx?v=${t}"   >/dev/null 2>&1
    wget -q -O /usr/bin/vless   "${REPO}files/vlessx?v=${t}"   >/dev/null 2>&1
    wget -q -O /usr/bin/trojan  "${REPO}files/trojanx?v=${t}"  >/dev/null 2>&1
    chmod +x /usr/bin/tendang /usr/bin/vmess /usr/bin/vless /usr/bin/trojan 2>/dev/null

    # --- library tema SC + config tendang ---
    mkdir -p /etc/sc-1forcr /etc/tendang 2>/dev/null
    wget -q -O /etc/sc-1forcr/tema.sh "${REPO}config/sc-tema.sh?v=${t}" >/dev/null 2>&1
    chmod 644 /etc/sc-1forcr/tema.sh 2>/dev/null
    [ -f /etc/tendang/tendang.conf ] || wget -q -O /etc/tendang/tendang.conf "${REPO}config/tendang.conf?v=${t}" >/dev/null 2>&1
    chmod 644 /etc/tendang/tendang.conf 2>/dev/null

    # --- paksa aturan limit IP: MODE=detect, BY=subnet, PREFIX=24 ---
    # (baris lain seperti BOT_GROUP / NOTIFY / WINDOW tidak diubah)
    force_key() {
        local f="$1" k="$2" v="$3"
        mkdir -p "$(dirname "$f")" 2>/dev/null
        [ -f "$f" ] || : > "$f"
        if grep -qE "^${k}=" "$f"; then
            sed -i -E "s|^${k}=.*|${k}=${v}|" "$f"
        else
            echo "${k}=${v}" >> "$f"
        fi
    }
    force_key /etc/tendang/tendang.conf IPLIMIT_MODE detect
    force_key /etc/tendang/tendang.conf IPLIMIT_BY subnet
    force_key /etc/tendang/tendang.conf IPLIMIT_PREFIX 24
    force_key /etc/tendang/vmess.conf VMIP_MODE detect
    force_key /etc/tendang/vmess.conf VMIP_PREFIX 24
    force_key /etc/tendang/vless.conf VLIP_MODE detect
    force_key /etc/tendang/vless.conf VLIP_PREFIX 24
    force_key /etc/tendang/trojan.conf TRIP_MODE detect
    force_key /etc/tendang/trojan.conf TRIP_PREFIX 24

    # --- pastikan unit vsip/vmip/vlip/vtrip terdaftar (kalau belum ada, buat) ---
    local svc
    for svc in vsip vmip vlip vtrip; do
        if [ ! -f "/etc/systemd/system/${svc}.service" ]; then
            case "$svc" in
                vsip) cat > /etc/systemd/system/vsip.service <<'EOF'
[Unit]
Description=Limit IP SSH Service
After=network.target

[Service]
WorkingDirectory=/root
ExecStart=/usr/bin/bash /usr/bin/tendang
Restart=always

[Install]
WantedBy=multi-user.target
EOF
                ;;
                vmip) cat > /etc/systemd/system/vmip.service <<'EOF'
[Unit]
Description=Limit IP VMESS Service
After=network.target

[Service]
WorkingDirectory=/root
ExecStart=/usr/bin/bash vmess
Restart=always

[Install]
WantedBy=multi-user.target
EOF
                ;;
                vlip) cat > /etc/systemd/system/vlip.service <<'EOF'
[Unit]
Description=Limit IP VLESS Service
After=network.target

[Service]
WorkingDirectory=/root
ExecStart=/usr/bin/bash vless
Restart=always

[Install]
WantedBy=multi-user.target
EOF
                ;;
                vtrip) cat > /etc/systemd/system/vtrip.service <<'EOF'
[Unit]
Description=Limit IP TROJAN Service
After=network.target

[Service]
WorkingDirectory=/root
ExecStart=/usr/bin/bash trojan
Restart=always

[Install]
WantedBy=multi-user.target
EOF
                ;;
            esac
            systemctl enable "${svc}" >/dev/null 2>&1
        fi
    done
    systemctl daemon-reload >/dev/null 2>&1

    # --- restart 4 service limit IP agar script baru langsung dipakai ---
    for svc in vsip vmip vlip vtrip; do
        systemctl enable "${svc}" >/dev/null 2>&1
        systemctl restart "${svc}" >/dev/null 2>&1
    done
}

clear
echo -e "${YELLOW}──────────────────────────────────────────${NC}"
echo -e "${BG_HEADER}       UPDATE AUTOSCRIPT IN PROCESS       ${NC}"
echo -e "${YELLOW}──────────────────────────────────────────${NC}"
echo -e ""
echo -e "${RED}Update Script Service${WHITE}"

fun_bar 'res1'

# Restart service firewall/netfilter jika diperlukan
systemctl restart netfilter-persistent >/dev/null 2>&1

# Hapus installer setelah selesai diproses
rm -f update.sh "$0" 2>/dev/null

echo -e "${YELLOW}──────────────────────────────────────────${NC}"
echo -e ""
read -n 1 -s -r -p "Press [ Enter ] To Back On Menu"
menu
