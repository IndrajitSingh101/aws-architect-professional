# Lab 01 — Self-check questions

Answer before looking at hints.

1. A company has 40 VPCs that must talk to each other and to on-premises via DX. Peering mesh was proposed. What do you recommend instead, and why?

2. Prod and Dev must both reach a Shared Services VPC (Active Directory), but Prod must never reach Dev. How do you design TGW routing?

3. When is VPC Peering still the better choice over TGW?

4. An ISV wants to expose a private API to customer VPCs without connecting networks. Which service?

5. Why can overlapping CIDRs break both peering and TGW designs? What AWS service helps manage IP space at scale?

<details>
<summary>Hints / answers</summary>

1. **Transit Gateway** (or Cloud WAN for global). Peering isn’t transitive and mesh doesn’t scale; TGW centralizes routing and DX/VPN attachments.  
2. Two TGW route tables: Prod RT associates Prod + Shared; NonProd RT associates NonProd + Shared. Do **not** propagate Prod into NonProd RT (and vice versa).  
3. Simple 2-VPC connectivity, lowest cost, same/cross-account, no transitive need.  
4. **AWS PrivateLink** (interface endpoints / endpoint services).  
5. Routes can’t distinguish destinations. **Amazon VPC IPAM** for org-wide allocation.
</details>
