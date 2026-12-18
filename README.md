# Enterprise Network Security

## Project Overview

A practical enterprise network security lab designed and implemented using GNS3, Linux, Docker, and iptables.

The project simulates a corporate network connecting a headquarters and two branch offices through OSPF routing, with a transparent firewall protecting the headquarters network.

## Network Topology

![Network Security Topology](screenshots/network-security-topology.png)

## Technologies Used

- GNS3
- Ubuntu Linux
- Docker
- Alpine Linux
- FRRouting (FRR)
- OSPF
- iptables
- Linux Bridge
- Connection Tracking (Conntrack)
- VPCS

## Network Architecture

| Location | Network | Default Gateway |
|----------|---------|-----------------|
| Headquarters | 192.168.10.0/24 | 192.168.10.1 |
| Branch 1 | 192.168.20.0/24 | 192.168.20.1 |
| Branch 2 | 192.168.30.0/24 | 192.168.30.1 |

## Security Implementation

- Transparent Layer 2 firewall
- Stateful packet inspection
- Selective ICMP traffic filtering
- Invalid connection filtering
- Rate-limited security event logging
- Real-time firewall log monitoring
- Automated firewall initialization
- Persistent firewall configuration

## Security Validation

| Test | Result |
|------|--------|
| Branch 1 to HQ ICMP requests | Blocked |
| Branch 2 to HQ ICMP requests | Allowed |
| HQ to Branch 1 ICMP requests | Allowed |
| Established connection tracking | Passed |
| Firewall rule logging counter | Verified |
| Automatic rule restoration | Passed |
| Post-restart security validation | Passed |
| Invalid connection filtering | Not tested |

## Performance Results

- Blocked ICMP requests: 5/5
- Allowed ICMP requests from Branch 2: 5/5
- Average response time from Branch 2: 1.024 ms
- Logged rule matches: 5 packets
- Dropped traffic: 420 bytes

## Repository Structure

    Enterprise-Network-Security/
    ├── gns3-project/
    ├── configs/
    ├── scripts/
    ├── logs/
    ├── captures/
    ├── screenshots/
    ├── docs/
    ├── tests/
    ├── Dockerfile
    └── README.md

## Reproduction Requirements

- Linux host with Docker and GNS3
- Required FRRouting and VPCS appliances
- Linux br_netfilter kernel module
- Bridge netfilter support
- Host kernel logging configuration

The custom firewall image can be built using:

    docker build -t enterprise-firewall:1.0 .

## Project Limitations

This project is an isolated educational security lab. The current firewall policy permits traffic by default and selectively blocks ICMP echo requests from Branch 1 to HQ.

It is not intended to represent a production-ready security architecture.

## Future Improvements

- Intrusion Detection System (IDS)
- Intrusion Prevention System (IPS)
- Automated threat detection
- VLAN-based network segmentation
- Centralized security logging
- Default-deny firewall policies
- Security monitoring dashboard

## Engineering Focus

Network Engineering | Cybersecurity | Linux Administration |
Network Security | Firewall Engineering | Security Automation

## Technical Documentation

[Read the Full Technical Report](docs/Technical-Report.md)
