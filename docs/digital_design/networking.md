# Networking Datapaths

## Essentials

- **Ethernet + OSI**: frame structure: preamble/SFD → destination MAC → source MAC → ethertype/length → payload → FCS (CRC32); MAC vs PHY (PMA/PCS); 10G is the HFT floor
- **Frame delivery types**: unicast, multicast, broadcast
- **TCP vs UDP**: connection vs connectionless; seq/ack/retransmit; TCP header ≥ 20 B, UDP header 8 B; market data: [Low-Latency Trading Systems](low_latency_trading.md#market-data-ingestion)
- **Packet parsing in fabric**: examine header bytes → classify/route; do it at line rate, not in SW
- **FIX protocol**: order entry ingress/egress (application layer)

## Depth

### Line Rate vs Packet Rate

- Small back-to-back minimum-size frames are the worst case: per-packet overhead dominates

### Scheduling and Queueing

- Head-of-line blocking → traffic classes / virtual output queues (VOQs); buffering per class
- VOQ kills head-of-line blocking: one queue per output (per class) at each input, so a blocked output can't stall others

### Arbiters

- Round robin (RR) vs weighted RR (WRR) vs deficit WRR (DWRR); priority encoder vs thermometer encoder; fairness vs latency
- Priority encoder would starve the low priorities
- RR: a service cycle among the queues, one packet from each; doesn't account for packet sizes
- WRR: each queue gets $w_i$ packets per cycle → bit rate = $\frac{w_i}{\sum_j w_j}$ × link rate, if all packets are the same size
- DWRR gives weighted fairness with variable packet sizes via a per-queue deficit counter (RR can't)
    - Each visit adds the queue's quantum to its deficit
    - Send while deficit ≥ packet size, subtract on send; the leftover carries over
    - Reset the deficit to 0 when the queue empties

### Frame Processing

- Frame editor: insert / replace / remove headers at line rate
- Frame parser: examine the first bytes of each packet, select X bytes → classification
- Frame filter: drop on `err`/bad SOF-EOF, backpressure when nearly full, never emit partial frames (store-and-forward; cut-through can only abort and mark the frame bad)

### Ordering

- Packets arrive in order, work finishes out of order, must egress in arrival order (reorder buffer / sequence tags)
- Reorder buffer: tag on ingress, slot results by tag, release in order; same pattern as PCIe completions ([Buses and Host Interfaces](buses.md))
    - RAM indexed by tag, for out-of-order fill; head pointer for in-order retire; backpressure the issue side when full

### PMA and PCS

- PMA: analog serializer and deserializer
- PCS: [line coding](buses.md#key-facts), comma alignment, elastic buffer (absorbs the difference between the RX-recovered and local fabric clocks)
    - Minimize latency with a shallow or bypassed elastic buffer
    - 10G Ethernet's PCS uses 64b/66b: a 2-bit sync header (01 for data, 10 for control) + a self-synchronizing scrambler ($x^{58} + x^{39} + 1$); cost 3%

### Rate Adaptation

- NICs with slightly different clocks → variable inter-frame gap (IFG)

## Key facts

- OSI stack
    1. Physical: SERDES/PMA/PCS
    2. Data link: MAC/Ethernet
    3. Network: IP (routing)
    4. Transport: TCP/UDP
    5. Session
    6. Presentation
    7. Application: FIX
- Frame delivery types: how the destination MAC decides who receives (TCP is unicast only)
    - Unicast: one destination MAC; the switch forwards to the single learned port
        - ARP: IP → MAC per hop (router); ARP cache on the host/router side
        - The switch learns MAC → port by watching traffic, to create its MAC table / CAM
    - Multicast: group MAC; the switch floods to all ports, pruned to subscribers
        - The MAC can be derived from the group IP
        - Receivers join a group by IGMP; the switch can snoop these messages to learn and forward to subscribed ports, instead of broadcasting
    - Broadcast: `FF:FF:FF:FF:FF:FF`; every port in the L2 domain (used for ARP)
- TCP: reliable, but higher, variable latency because of retransmits
- UDP: connectionless, smaller header → low, deterministic latency, but can drop packets
    - Gap recovery for market data: [Low-Latency Trading Systems](low_latency_trading.md#market-data-ingestion)
- Cut-through: to minimize latency, parse a packet as its bytes arrive, and start forwarding ASAP
- FIX: messaging protocol for order entry/execution back to the exchange; uses TCP, ordered

## Standard questions

- Describe the Ethernet frame and the layers between the fabric and the wire
- Describe the parts of a serial transceiver
- Explain unicast, multicast, and broadcast delivery on a switched network
- Compare TCP and UDP for latency and reliability
- Turn a byte stream of commands into register or memory accesses
- Compute line rate versus packet rate for minimum-size frames
- Organize input queues to avoid head-of-line blocking
- Choose admission and drop policies for lossless and lossy traffic
- Design a round-robin arbiter
- Compare arbitration schemes (fixed priority, round robin, weighted, deficit) for fairness and starvation
- Build wide priority and round-robin selectors that meet timing
- Edit the headers of streaming packets at line rate
- Extract header fields for classification at line rate
- Drop bad frames from a stream without emitting partial frames
- Restore arrival order after out-of-order processing
- Adapt between links whose clocks differ slightly

## References

- IEEE, [*IEEE Standard for Ethernet*](https://standards.ieee.org/ieee/802.3/10422/), IEEE 802.3-2022
- J. Postel, [*User Datagram Protocol*](https://www.rfc-editor.org/info/rfc768/), RFC 768, 1980
- W. Eddy (editor), [*Transmission Control Protocol (TCP)*](https://www.rfc-editor.org/info/rfc9293/), RFC 9293, 2022
- FIX Trading Community, [*FIX Protocol*](https://fixtrading.org/standards/fix-protocol/)
- Exablaze, [*The Big MAC Mystery, Part 1: What is a MAC?*](https://www.youtube.com/watch?v=4YRsq8iM4n0), YouTube, 2018
- Andrea Bianco, *Scheduling algorithms*, lecture slides for [Computer Network Design and Control](https://www.telematica.polito.it/course/computer-network-design-and-control/), Politecnico di Torino
