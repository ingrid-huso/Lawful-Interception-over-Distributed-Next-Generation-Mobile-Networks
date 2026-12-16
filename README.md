# Lawful Interception over Distributed Next-Generation Mobile Networks

This repository will contain the official source code and configuration files for the paper: "Lawful Interception over Distributed Next-Generation Mobile Networks: From Architecture Design to Hands-On Validation", submitted to IEEE Transactions on Network and Service Management (TNSM).

## Code Availability Notice

The source code will be made fully and publicly available here upon the official publication of the article.

## Overview

**Authors:** Ingrid Huso, Anna Vittoria Damato, Giuseppe Piro, Gennaro Boggia

The testbed combines a containerized 5G Standalone core (Open5GS), a RAN emulated with UERANSIM (or a real gNB with OpenAirInterface and a USRP), and an OpenLI-based Lawful Interception chain (provisioner, collector, mediator, LEA agency). Two interception use cases are covered: **file transfer** and **VoIP calls** (via Asterisk), both carried over encrypted channels with a key escrow mechanism that lets the authorized agency decrypt the intercepted content.

## Repository structure

Each `execution_*` folder is a self-contained deployment of one of the scenarios evaluated in the paper.

| Folder | Scenario |
|---|---|
| `execution_core/` | LI functions attached to the centralized 5G core |
| `execution_edge/` | Distributed LI: the OpenLI collector runs at the edge, on a dedicated network shared with the gNB |
| `execution_slices/` | Multi-slice deployment with two SMF/UPF pairs |
| `execution_custom_core_usrp/` | Over-the-air setup: OAI gNB on a USRP X410 (band n78, 273 PRB) with COTS modems mapped into the UE containers |

Every scenario folder has the same layout:

```
execution_<scenario>/
├── open5gs/                # 5G core + RAN
│   ├── amf/ smf/ upf/ ...  # One folder per network function
│   ├── ausf/               # AUSF with key escrow (KGC) extension
│   ├── tka/                # Trusted key authority used for key escrow
│   ├── asterisk/           # SIP server for VoIP tests
│   ├── ueransim/           # UE/gNB images, VoIP (pjsip) and netcat scripts
│   ├── docker-compose.yaml # Core network
│   ├── nr-gnb.yaml         # gNB(s)
│   ├── nr-ue.yaml          # UE(s)
│   └── .env                # IP plan, PLMN, subscriber credentials
├── openli-training-lab/    # OpenLI provisioner, collector, mediator, agency
│   ├── *-config.yaml       # OpenLI component configuration
│   ├── gtp_dec.py          # GTP-U decapsulation at the collector
│   └── setup.sh
└── script/                 # Orchestration and measurement scripts
    ├── Files/  VoIP/       # Per-use-case interception, send/receive, decipher
    ├── start_all.sh        # Deploy the whole testbed
    ├── execution_files.sh  # Automated file-interception run
    ├── execution_voip.sh   # Automated VoIP-interception run
    └── pcap2csv.sh, extract_csv.sh  # Post-processing of captures
```

`execution_custom_core_usrp/` also includes `iperf3/` with the throughput measurements and the OAI gNB configuration (`gnb.sa.band78.fr1.273PRB.usrpx410.conf`).

## Requirements

- Linux host (tested on Ubuntu) with Docker Engine and Docker Compose v2
- `sudo` privileges (the scripts manage containers, routes and network namespaces)
- `gnome-terminal` and `dbus-x11` for the automated runs, which open one terminal per stage
- For `execution_custom_core_usrp/` only: a USRP X410, UHD drivers and two 5G modems exposed on the host as `wwan0`/`wwan1`

## Quick start

1. Pick a scenario and move into its `script/` folder:
   ```bash
   cd execution_core/script
   ```
2. Build the images (first run only):
   ```bash
   ./build.sh
   ```
3. Deploy the 5G core, RAN, OpenLI chain and key escrow components:
   ```bash
   ./start_all.sh
   ```
   This brings up the containers, configures OpenLI (`configure_openli.sh`) and copies the VoIP, key escrow and decapsulation scripts into the containers.
4. Run an interception experiment, either step by step (option `1` = VoIP, `2` = Files):
   ```bash
   ./intercept_all.sh   # start LI and key negotiation
   ./IRI_all.sh         # collect IRI records
   ./receive_all.sh     # start the receiving UE
   ./send_all.sh        # start the sending UE
   ./decipher_all.sh    # decrypt the intercepted content at the LEA
   ```
   or automatically:
   ```bash
   ./execution_files.sh   # file transfer
   ./execution_voip.sh    # VoIP call
   ```
5. Stop or tear down the testbed:
   ```bash
   ./stop.sh   # stop containers
   ./down.sh   # remove containers and networks
   ```

To measure the baseline without interception, use `start_all_noLI.sh` and the `*_noLI.sh` scripts available in the `edge` and `slices` scenarios.

## Network configuration

The IP plan is defined in `open5gs/.env`. Default values:

| Network | Subnet |
|---|---|
| 5G core / RAN | `172.22.0.0/24` |
| OpenLI internal (provisioner, collector, mediator) | `172.19.0.0/24` |
| Mediator ↔ LEA agency | `172.20.0.0/24` |
| Edge LI network (`execution_edge` only) | `172.23.0.0/24` |
| UE pool, APN `ims` | `10.45.0.0/24` |
| UE pool, APN `internet` | `10.46.0.0/24` |

PLMN is `901/70`. The subscriber credentials in `.env` are test values for the lab environment only.

## Acknowledgements

- [Open5GS](https://open5gs.org/)
- [UERANSIM](https://github.com/aligungr/UERANSIM)
- [OpenAirInterface](https://openairinterface.org/)
- [OpenLI](https://openli.nz/) and the [OpenLI Training Lab](https://github.com/wanduow/openli-training-lab)
- [Asterisk](https://www.asterisk.org/)

## Citation

If you use this testbed, please cite:

```bibtex
@article{huso2026lawful,
  title   = {Lawful Interception over Distributed Next-Generation Mobile Networks: From Architecture Design to Hands-On Validation},
  author  = {Damato, Anna Vittoria and Huso, Ingrid and Piro, Giuseppe and Boggia, Gennaro},
  journal = {IEEE Transactions on Network and Service Management},
  note    = {Under review},
  year    = {2026}
}
```
