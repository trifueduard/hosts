#!/usr/bin/env bash

is_valid_ipv4() {
    local ip="$1"
    local IFS='.'
    read -r -a octets <<< "$ip"

    [[ "${#octets[@]}" -eq 4 ]] || return 1

    for octet in "${octets[@]}"; do
        [[ "$octet" =~ ^[0-9]+$ ]] || return 1
        [[ "$octet" -ge 0 && "$octet" -le 255 ]] || return 1
    done

    return 0
}

verify_host_ip_dns() {
    local hostname="$1"
    local ip="$2"
    local dns_server="$3"

    if ! is_valid_ipv4 "$ip"; then
        echo "[INVALID IP] $hostname ($ip) via DNS $dns_server"
        return 1
    fi

    local resolved_ips
    resolved_ips="$(dig +short @"$dns_server" "$hostname" A)"

    if echo "$resolved_ips" | grep -Fxq "$ip"; then
        echo "[OK] $hostname -> $ip confirmat de DNS $dns_server"
        return 0
    else
        echo "[NECONCORDANTA] $hostname -> $ip NU corespunde cu DNS $dns_server (rezolvat: ${resolved_ips:-nimic})"
        return 1
    fi
}

DNS_SERVER="${1:-8.8.8.8}"

while IFS= read -r line || [[ -n "$line" ]]; do
    clean_line="${line%%#*}"
    clean_line="$(echo "$clean_line" | xargs)"
    [[ -z "$clean_line" ]] && continue

    ip="$(echo "$clean_line" | awk '{print $1}')"
    hostname="$(echo "$clean_line" | awk '{print $2}')"
    [[ -z "$hostname" ]] && continue

    verify_host_ip_dns "$hostname" "$ip" "$DNS_SERVER"
done < /etc/hosts
