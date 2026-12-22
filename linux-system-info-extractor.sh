#!/bin/bash
# Info Extractor - Linux Fundamentals Final Project
# Student: Pierre Bryan Iradutunga, s371
# Class code: XE103
# Lecturer: [lecturer name or TrusterLabsAcademy]
# What it does: shows information about this Linux system.

# Find the name of the network card that has internet
get_interface() {
    ip route get 1.1.1.1 | awk '{for(i=1;i<=NF;i++) if($i=="dev") print $(i+1)}' | head -1
}

# Task 1.1: public IP address (the one the internet sees)
public_ip() {
    echo "Public IP: $(curl -s ifconfig.me)"
}

# Task 1.2: private IP address (inside my network)
private_ip() {
    iface=$(get_interface)
    echo "Private IP: $(ip -4 addr show "$iface" | grep inet | awk '{print $2}' | cut -d/ -f1)"
}

# Task 1.3: MAC address, with the second half masked
mac_address() {
    iface=$(get_interface)
    mac=$(ip link show "$iface" | grep link/ether | awk '{print $2}')
    echo "MAC Address: $(echo "$mac" | cut -d: -f1-3):XX:XX:XX"
}

# Task 1.4: CPU usage of the top 5 processes, in percent
top_cpu() {
    echo ""
    echo "Top 5 processes by CPU usage:"
    ps -eo pid,comm,%cpu --sort=-%cpu | grep -v -w ps | head -6
}

# Task 1.5: total and available memory
memory_stats() {
    echo ""
    echo "Memory statistics:"
    free -m | awk '/Mem:/ {print "Total memory: " $2 " MB"; print "Available memory: " $7 " MB"}'
}

# Creativity: warn the user when available memory is low
memory_warning() {
    total=$(free -m | awk '/Mem:/ {print $2}')
    avail=$(free -m | awk '/Mem:/ {print $7}')
    percent=$(( avail * 100 / total ))
    echo ""
    if [ "$percent" -lt 25 ]; then
        echo "WARNING: only ${percent}% of memory is available. The system may slow down or crash."
    else
        echo "Memory OK: ${percent}% is available."
    fi
}

# Task 1.6: active system services with their status
active_services() {
    echo ""
    echo "Active services:"
    systemctl list-units --type=service --state=running --no-pager --no-legend | awk '{print $1 "  " $3 " (" $4 ")"}'
}

# Task 1.7: the 10 largest files in /home
largest_files() {
    echo ""
    echo "10 largest files in /home:"
    find /home -type f -exec du -h {} + 2>/dev/null | sort -rh | head -10
}

# Run all the functions
public_ip
private_ip
mac_address
top_cpu
memory_stats
memory_warning
active_services
largest_files