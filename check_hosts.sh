#!/bin/bash

verifica_ip() {
    nume=$1
    ip=$2
    dns=$3

    if ! nslookup "$nume" "$dns" | grep -q "Address: $ip"; then
        echo "Bogus IP for $nume in /etc/hosts!"
    fi
}

cat /etc/hosts | while read ip nume rest; do
    if [[ "$ip" =~ ^[0-9]+\. && "$ip" != 127.* ]]; then
        verifica_ip "$nume" "$ip" "8.8.8.8"
    fi
done
