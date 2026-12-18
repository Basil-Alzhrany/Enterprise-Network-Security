# Enterprise Network Security
## Technical Engineering Report

## 1. Executive Summary

This project demonstrates the implementation and validation of a network security architecture in a simulated enterprise environment.

The network consists of a headquarters and two branch offices connected through OSPF routing. A Docker-based transparent Linux firewall was deployed to enforce selective traffic filtering, connection tracking, and security event logging.

The implementation was validated through connectivity tests, packet counters, security logs, and firewall restart testing.

## 2. Project Objectives

- Design a multi-site enterprise network.
- Implement dynamic routing using OSPF.
- Deploy a transparent Linux firewall.
- Enforce selective network access policies.
- Implement stateful packet inspection.
- Monitor blocked network traffic.
- Automate firewall initialization.
- Validate security policy persistence.

## 3. Laboratory Environment

| Component | Technology |
|-----------|------------|
| Virtualization | VMware |
| Operating System | Ubuntu Linux |
| Network Simulation | GNS3 |
| Routing Platform | FRRouting 10.7.1 |
| Container Platform | Docker |
| Firewall OS | Alpine Linux |
| Packet Filtering | iptables |
| Connection Tracking | Netfilter Conntrack |
| Network Bridging | Linux Bridge |
| Packet Analysis | Wireshark / tcpdump |
| End Devices | VPCS |

## 4. Network Architecture

The enterprise topology contains:

- Three routers
- Three Ethernet switches
- Six virtual workstations
- One transparent firewall
- Three independent LAN subnets
- Two point-to-point WAN links

![Network Topology](../screenshots/network-security-topology.png)

### 4.1 IP Addressing

| Network | Subnet | Gateway |
|---------|--------|---------|
| Headquarters | 192.168.10.0/24 | 192.168.10.1 |
| Branch 1 | 192.168.20.0/24 | 192.168.20.1 |
| Branch 2 | 192.168.30.0/24 | 192.168.30.1 |
| HQ-BR1 WAN | 10.0.0.0/30 | Point-to-point |
| HQ-BR2 WAN | 10.0.0.4/30 | Point-to-point |

### 4.2 Routing Design

OSPF Area 0 provides dynamic routing between the headquarters and branch offices.

LAN interfaces are configured as passive interfaces to prevent unnecessary OSPF neighbor discovery on workstation networks.

## 5. Firewall Architecture

The firewall was deployed between the headquarters router and its LAN switch.

A transparent Layer 2 bridge was selected to preserve the existing IP addressing and routing architecture.

Firewall interfaces:

- eth0: Headquarters router
- eth1: Headquarters switch
- br0: Transparent Linux bridge

Bridge configuration:

    ip link add br0 type bridge
    ip link set eth0 master br0
    ip link set eth1 master br0
    ip link set br0 up

Bridge netfilter support enables IPv4 packet filtering for traffic traversing the bridge.

## 6. Security Policy

The firewall implements four ordered forwarding rules.

### Rule 1: Established and Related Connections

Accept packets associated with established or related connections.

### Rule 2: Invalid Connections

Drop packets classified as INVALID by connection tracking.

### Rule 3: Security Logging

Log ICMP echo requests originating from Branch 1 and targeting the headquarters network.

Logging is rate-limited to reduce excessive kernel log generation.

Log prefix:

    FW-BLOCK:

### Rule 4: Selective Traffic Blocking

Drop ICMP echo requests from:

    Source:      192.168.20.0/24
    Destination: 192.168.10.0/24

The default forwarding policy remains ACCEPT.

This policy demonstrates selective filtering rather than complete network isolation.

## 7. Security Monitoring

Firewall events are recorded through Linux kernel logging.

Real-time monitoring command:

    sudo dmesg -W | grep --line-buffered "FW-BLOCK"

Recorded information includes:

- Source IP address
- Destination IP address
- Incoming interface
- Outgoing interface
- Network protocol
- ICMP packet information

Security evidence:

    logs/firewall-security.log

## 8. Automated Firewall Initialization

A startup script was developed to automate:

1. Linux bridge creation.
2. Firewall interface assignment.
3. Bridge netfilter activation.
4. Firewall rule restoration.
5. Interface activation.

The startup script and firewall rules were stored in the persistent GNS3 Docker volume.

Persistent directory:

    /gns3volumes/etc/network/

This allows firewall configuration to survive GNS3 node restarts.

## 9. Troubleshooting and Resolution

### 9.1 Bridge Packet Filtering

Problem:

The bridge netfilter configuration was initially unavailable.

Resolution:

Load the required Linux kernel module on the Ubuntu host.

    sudo modprobe br_netfilter

### 9.2 Missing Security Logs

Problem:

Firewall logging counters increased, but kernel log entries were not visible.

Resolution:

Enable logging from network namespaces on the laboratory host.

    sudo sysctl -w net.netfilter.nf_log_all_netns=1

Security events were subsequently visible in the host kernel log.

This host-wide setting is intended for the isolated laboratory environment and may require reconfiguration after a host reboot.

### 9.3 Docker Startup Failure

Problem:

The firewall container initially failed to start correctly because of startup command configuration issues.

Manual Docker startup also failed to provide the GNS3-managed network interfaces.

Resolution:

Correct the startup command and restart the firewall node through GNS3 rather than starting the container manually.

The firewall subsequently restored its bridge interfaces and security rules successfully.

## 10. Security Validation

### Test 1: Baseline Connectivity

Before filtering was enabled, Branch 1 successfully communicated with the headquarters network.

Result: PASS

### Test 2: Unauthorized ICMP Traffic

Source: 192.168.20.11

Destination: 192.168.10.11

Packets transmitted: 5

Packets received: 0

Packet loss: 100%

Result: PASS

### Test 3: Authorized ICMP Traffic

Source: 192.168.30.11

Destination: 192.168.10.11

Packets transmitted: 5

Packets received: 5

Packet loss: 0%

Average response time: 1.024 ms

Result: PASS

### Test 4: Headquarters-Initiated Connectivity

The headquarters workstation successfully initiated ICMP communication with Branch 1.

Result: PASS

### Test 5: Firewall Restart

The firewall node was stopped and restarted through GNS3.

The bridge interfaces and all four firewall rules were restored automatically.

Selective filtering remained operational after restart.

Result: PASS

### Test 6: Firewall Rule Counters

| Rule | Packets | Bytes |
|------|---------|-------|
| Established/Related ACCEPT | 5 | 420 |
| Invalid DROP | 0 | 0 |
| ICMP LOG | 5 | 420 |
| ICMP DROP | 5 | 420 |

The counters confirm that the tested traffic matched the intended rules.

The INVALID rule was installed but was not exercised during these tests.

## 11. Reproduction Requirements

Build the firewall image:

    docker build -t enterprise-firewall:1.0 .

Configure the laboratory host:

    sudo modprobe br_netfilter
    sudo sysctl -w net.netfilter.nf_log_all_netns=1

Import the GNS3 project and ensure the required FRRouting and VPCS appliances are available.

The firewall must be started through GNS3 so that its network interfaces are attached correctly.

The supplied Dockerfile uses alpine:latest. Exact dependency versions are not pinned.

## 12. Limitations

- The forwarding policy is ACCEPT by default.
- Filtering is limited to the implemented IPv4 ICMP policy.
- Invalid connection filtering has not been independently tested.
- Host kernel configuration persistence across reboot has not been validated.
- IDS and IPS capabilities are not implemented.
- Production-scale throughput has not been benchmarked.
- The exported project has not been independently tested on another host.

## 13. Future Development

- Deploy Suricata or Snort IDS.
- Implement default-deny firewall policies.
- Introduce VLAN-based security segmentation.
- Develop centralized security logging.
- Automate security policy validation.
- Build a network security monitoring dashboard.
- Integrate intrusion prevention capabilities.
- Evaluate firewall throughput and latency.

## 14. Conclusion

The project successfully demonstrates transparent firewall deployment, selective traffic filtering, connection tracking, security event logging, and automated configuration restoration within a simulated enterprise network.

The observed test results confirm that the implemented firewall policy remained operational after a GNS3 node restart.

The project provides a foundation for further development in enterprise network security, intrusion detection, security automation, and network monitoring.
