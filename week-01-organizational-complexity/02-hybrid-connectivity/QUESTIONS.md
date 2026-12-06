# Lab 02 — Self-check

1. Application in VPC must call `api.internal.corp` hosted on-prem. Which components?

2. Direct Connect is provisioned in one Region. How do you connect many VPCs in many Regions cost-effectively?

3. Difference between Gateway VPC endpoint and Interface VPC endpoint?

4. When would you choose AWS Client VPN vs Site-to-Site VPN?

<details>
<summary>Answers</summary>

1. Route 53 Resolver **outbound** endpoint + forwarding rule for `internal.corp` to on-prem DNS IPs; network path via VPN/DX/TGW.  
2. **DX Gateway** associated with Transit Gateway (or virtual private gateways); DX Gateway is global construct.  
3. Gateway: S3/DynamoDB, route-table based, free. Interface: ENI + private IP, many services, hourly + data.  
4. Client VPN = remote users. Site-to-Site = network-to-network (office/DC).
</details>
