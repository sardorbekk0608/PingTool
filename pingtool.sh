#!/bin/bash

TARGET=""

ping_host() {
    local ip="${1:-$TARGET}"
    local ping_output
    local avg_rtt
    if [[ -z "$ip" ]]; then
        echo "[!] Xato: Target belgilanmagan."
        return 1
    fi
    echo "Target: $ip"
    ping_output=$(ping -c 3 -W 2 "$ip" 2>/dev/null)
    if [[ $? -eq 0 ]]; then
        echo "[✓] Host TIRIK!"
        avg_rtt=$(echo "$ping_output" | grep -oP 'avg = \K[0-9.]+' 2>/dev/null || \
                  echo "$ping_output" | grep -oP 'min/avg/max.*= [0-9.]+/\K[0-9.]+' 2>/dev/null)
        if [[ -n "$avg_rtt" ]]; then
            printf "[+] O'rtacha RTT: %sms\n" "$avg_rtt"
        else
            avg_rtt=$(echo "$ping_output" | grep "rtt\|round-trip" | grep -oP '[0-9.]+/[0-9.]+' | cut -d'/' -f2)
            [[ -n "$avg_rtt" ]] && printf "[+] O'rtacha RTT: %sms\n" "$avg_rtt"
        fi
    else
        echo "[✗] Host JAVOB BERMADI!"
    fi
}

port_scan() {
    local ip="${1:-$TARGET}"
    local ports=(21 22 23 25 53 80 443 445 3306 3389)
    local open_count=0
    local closed_count=0
    if [[ -z "$ip" ]]; then
        echo "[!] Xato: Target belgilanmagan."
        return 1
    fi
    echo "Target: $ip"
    printf "%-6s %-12s %-8s\n" "PORT" "SERVIS" "HOLAT"
    printf "%-6s %-12s %-8s\n" "------" "------------" "--------"
    for port in "${ports[@]}"; do
        local servis
        case $port in
            21)   servis="FTP"     ;;
            22)   servis="SSH"     ;;
            23)   servis="Telnet"  ;;
            25)   servis="SMTP"    ;;
            53)   servis="DNS"     ;;
            80)   servis="HTTP"    ;;
            443)  servis="HTTPS"   ;;
            445)  servis="SMB"     ;;
            3306) servis="MySQL"   ;;
            3389) servis="RDP"     ;;
            *)    servis="Unknown" ;;
        esac
        if (echo >/dev/tcp/"$ip"/"$port") 2>/dev/null; then
            printf "%-6s %-12s %-8s\n" "$port" "$servis" "OPEN"
            (( open_count++ ))
        else
            printf "%-6s %-12s %-8s\n" "$port" "$servis" "closed"
            (( closed_count++ ))
        fi
    done
    printf "\n[+] Ochiq: %s  Yopiq: %s\n" "$open_count" "$closed_count"
}

save_report() {
    local ip="${1:-$TARGET}"
    local results_dir="results"
    local date_str
    local file_path
    if [[ -z "$ip" ]]; then
        echo "[!] Xato: Target belgilanmagan."
        return 1
    fi
    date_str=$(date +"%Y-%m-%d")
    file_path="${results_dir}/scan_${ip}_${date_str}.txt"
    mkdir -p "$results_dir"
    {
        echo "Target  : $ip"
        echo "Sana    : $(date '+%Y-%m-%d %H:%M:%S')"
    } >> "$file_path"
    echo "PING TEKSHIRUVI" >> "$file_path"
    local ping_out
    ping_out=$(ping -c 3 -W 2 "$ip" 2>/dev/null)
    if [[ $? -eq 0 ]]; then
        echo "[✓] Host TIRIK!" >> "$file_path"
        local avg
        avg=$(echo "$ping_out" | grep "rtt\|round-trip" | grep -oP '[0-9.]+/[0-9.]+' | cut -d'/' -f2)
        [[ -n "$avg" ]] && echo "[+] O'rtacha RTT: ${avg}ms" >> "$file_path"
    else
        echo "[✗] Host JAVOB BERMADI!" >> "$file_path"
    fi
    echo "PORT SKANERLASH" >> "$file_path"
    local ports=(21 22 23 25 53 80 443 445 3306 3389)
    printf "%-6s %-12s %-8s\n" "PORT" "SERVIS" "HOLAT" >> "$file_path"
    local open_c=0
    local closed_c=0
    for port in "${ports[@]}"; do
        local svc
        case $port in
            21)   svc="FTP"     ;;
            22)   svc="SSH"     ;;
            23)   svc="Telnet"  ;;
            25)   svc="SMTP"    ;;
            53)   svc="DNS"     ;;
            80)   svc="HTTP"    ;;
            443)  svc="HTTPS"   ;;
            445)  svc="SMB"     ;;
            3306) svc="MySQL"   ;;
            3389) svc="RDP"     ;;
            *)    svc="Unknown" ;;
        esac
        if (echo >/dev/tcp/"$ip"/"$port") 2>/dev/null; then
            printf "%-6s %-12s %-8s\n" "$port" "$svc" "OPEN" >> "$file_path"
            (( open_c++ ))
        else
            printf "%-6s %-12s %-8s\n" "$port" "$svc" "closed" >> "$file_path"
            (( closed_c++ ))
        fi
    done
    printf "\n[+] Ochiq: %s  Yopiq: %s\n" "$open_c" "$closed_c" >> "$file_path"
    echo "[✓] Hisobot saqlandi: $file_path"
}

if [[ -n "$1" ]]; then
    TARGET="$1"
fi

while true; do
    echo "=== PINGTOOL ==="
    if [[ -n "$TARGET" ]]; then
        echo "Target: $TARGET"
    else
        echo "Target: (belgilanmagan)"
    fi
    echo "[1] Target belgilash"
    echo "[2] Host tekshirish (ping)"
    echo "[3] Port skanerlash"
    echo "[4] Hisobotni saqlash"
    echo "[0] Chiqish"
    read -rp "Tanlang > " choice
    case $choice in
        1)
            read -rp "IP yoki domen kiriting: " TARGET
            if [[ -z "$TARGET" ]]; then
                echo "[!] Bo'sh qiymat. Target o'zgartirilmadi."
            else
                echo "[✓] Target belgilandi: $TARGET"
            fi
            ;;
        2) ping_host "$TARGET" ;;
        3) port_scan "$TARGET" ;;
        4) save_report "$TARGET" ;;
        0)
            echo "[*] PingTool yopildi."
            exit 0
            ;;
        *)
            echo "[!] Noto'g'ri tanlov. 0-4 orasida tanlang."
            ;;
    esac
done
