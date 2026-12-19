# Architecture — Secure Baseline VPC

Baseline in `eu-north-1`. The network lives in `modules/network`; the root `main.tf` calls the `network`, `storage` and `iam` modules and exposes their outputs. The diagram shows the network module's resources.

```mermaid
flowchart TB
    Internet((Internet))

    subgraph VPC["VPC secure-baseline-vpc · 10.0.0.0/16"]
        direction TB
        IGW["Internet Gateway<br/>secure-baseline-igw"]
        RTpub["Public route table<br/>secure-baseline-public-rt<br/>0.0.0.0/0 → IGW · 10.0.0.0/16 → local"]
        RTmain["Main route table (implicit)<br/>10.0.0.0/16 → local only"]
        SG["Security group secure-baseline-sg<br/>inbound: none<br/>outbound: TCP 443 → 0.0.0.0/0"]

        subgraph AZA["Availability Zone eu-north-1a"]
            direction TB
            PubA["Public subnet<br/>secure-baseline-public-a<br/>10.0.1.0/24"]
            PrivA["Private subnet<br/>secure-baseline-private-a<br/>10.0.11.0/24"]
        end

        subgraph AZB["Availability Zone eu-north-1b"]
            direction TB
            PubB["Public subnet<br/>secure-baseline-public-b<br/>10.0.2.0/24"]
            PrivB["Private subnet<br/>secure-baseline-private-b<br/>10.0.12.0/24"]
        end
    end

    Internet -- "0.0.0.0/0" --> IGW
    RTpub -- "0.0.0.0/0 route" --> IGW
    RTpub -. "associated" .-> PubA
    RTpub -. "associated" .-> PubB
    RTmain -. "implicit" .-> PrivA
    RTmain -. "implicit" .-> PrivB
```

## Address plan

| Subnet | CIDR | Zone | Route table | Public IP on launch |
| :--- | :--- | :--- | :--- | :--- |
| `secure-baseline-public-a` | `10.0.1.0/24` | `eu-north-1a` | `secure-baseline-public-rt` | yes |
| `secure-baseline-public-b` | `10.0.2.0/24` | `eu-north-1b` | `secure-baseline-public-rt` | yes |
| `secure-baseline-private-a` | `10.0.11.0/24` | `eu-north-1a` | main route table | no |
| `secure-baseline-private-b` | `10.0.12.0/24` | `eu-north-1b` | main route table | no |

The subnet names use the zone index (`names[0]` = `eu-north-1a`, `names[1]` = `eu-north-1b`), not a counter. The letter `a` or `b` marks the zone: a public subnet and a private subnet with the same letter are in the same zone.

## Notes

- **No NAT gateway:** private subnets have no outbound internet route. This keeps the lab at zero cost.
- **Security group:** `secure-baseline-sg` has no inbound rules and one outbound rule (TCP 443 to `0.0.0.0/0`). No resource uses it yet; it becomes the baseline for EC2 and other workloads later.
- **Cost:** VPC, subnets, internet gateway, route tables and security groups are free. Run `terraform destroy` after each lab.
