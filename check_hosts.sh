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

while IFS= read -r line || [[ -n "$line" ]]; do
    clean_line="${line%%#*}"
    clean_line="$(echo "$clean_line" | xargs)"
    [[ -z "$clean_line" ]] && continue

    ip="$(echo "$clean_line" | awk '{print $1}')"
    hosts="$(echo "$clean_line" | cut -d' ' -f2-)"

    if is_valid_ipv4 "$ip"; then
        echo "[OK IP VALID] $ip -> $hosts"
    else
        echo "[EROARE IP INVALID] $ip -> $hosts"
    fi
done < /etc/hosts
