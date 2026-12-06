data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  az = data.aws_availability_zones.available.names[0]
}

# -----------------------------------------------------------------------------
# VPCs + public subnets (cost-safe: no NAT Gateway)
# -----------------------------------------------------------------------------
resource "aws_vpc" "spokes" {
  for_each = var.vpcs

  cidr_block           = each.value.cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.name_prefix}-${each.key}" }
}

resource "aws_internet_gateway" "igw" {
  for_each = var.vpcs
  vpc_id   = aws_vpc.spokes[each.key].id
  tags     = { Name = "${var.name_prefix}-${each.key}-igw" }
}

resource "aws_subnet" "public" {
  for_each = var.vpcs

  vpc_id                  = aws_vpc.spokes[each.key].id
  cidr_block              = cidrsubnet(each.value.cidr, 8, 1) # x.x.1.0/24
  availability_zone       = local.az
  map_public_ip_on_launch = true

  tags = { Name = "${var.name_prefix}-${each.key}-public" }
}

resource "aws_route_table" "public" {
  for_each = var.vpcs
  vpc_id   = aws_vpc.spokes[each.key].id
  tags     = { Name = "${var.name_prefix}-${each.key}-public-rt" }
}

resource "aws_route" "default_internet" {
  for_each = var.vpcs

  route_table_id         = aws_route_table.public[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw[each.key].id
}

resource "aws_route_table_association" "public" {
  for_each = var.vpcs

  subnet_id      = aws_subnet.public[each.key].id
  route_table_id = aws_route_table.public[each.key].id
}

# -----------------------------------------------------------------------------
# Transit Gateway + segmented route tables
# -----------------------------------------------------------------------------
resource "aws_ec2_transit_gateway" "this" {
  description                     = "${var.name_prefix} study TGW"
  amazon_side_asn                 = 64512
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  dns_support                     = "enable"
  vpn_ecmp_support                = "enable"

  tags = { Name = "${var.name_prefix}-tgw" }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "spokes" {
  for_each = var.vpcs

  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = aws_vpc.spokes[each.key].id
  subnet_ids         = [aws_subnet.public[each.key].id]

  dns_support                                     = "enable"
  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false

  tags = { Name = "${var.name_prefix}-tgw-attach-${each.key}" }
}

# Prod + Shared can talk; NonProd + Shared can talk; Prod ↮ NonProd
resource "aws_ec2_transit_gateway_route_table" "prod_shared" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  tags               = { Name = "${var.name_prefix}-tgw-rt-prod-shared" }
}

resource "aws_ec2_transit_gateway_route_table" "nonprod_shared" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  tags               = { Name = "${var.name_prefix}-tgw-rt-nonprod-shared" }
}

resource "aws_ec2_transit_gateway_route_table_association" "prod" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.spokes["prod"].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.prod_shared.id
}

resource "aws_ec2_transit_gateway_route_table_association" "shared_prod_rt" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.spokes["shared"].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.prod_shared.id
}

resource "aws_ec2_transit_gateway_route_table_association" "nonprod" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.spokes["nonprod"].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.nonprod_shared.id
}

# Shared is associated to prod_shared RT above. For nonprod reachability to shared,
# add static routes in nonprod RT toward shared attachment, and in prod RT toward nonprod? NO —
# We want shared reachable from nonprod. Shared attachment can only associate to ONE RT.
# Pattern: associate shared to a dedicated RT, OR use propagations carefully.
# Lab approach: propagate shared into both RTs; associate shared with prod_shared;
# add static route in nonprod_shared RT to shared VPC via shared attachment.

resource "aws_ec2_transit_gateway_route_table_propagation" "prod_to_prod_rt" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.spokes["prod"].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.prod_shared.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "shared_to_prod_rt" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.spokes["shared"].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.prod_shared.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "nonprod_to_nonprod_rt" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.spokes["nonprod"].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.nonprod_shared.id
}

# Shared → NonProd path: static routes because Shared attachment is associated to prod RT only
resource "aws_ec2_transit_gateway_route" "nonprod_to_shared" {
  destination_cidr_block         = var.vpcs["shared"].cidr
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.spokes["shared"].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.nonprod_shared.id
}

resource "aws_ec2_transit_gateway_route" "shared_side_to_nonprod" {
  # Return path: from shared (assoc to prod RT) toward nonprod
  destination_cidr_block         = var.vpcs["nonprod"].cidr
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.spokes["nonprod"].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.prod_shared.id
}

# VPC route tables: send other VPC CIDRs to TGW
resource "aws_route" "to_tgw" {
  for_each = {
    for pair in setproduct(keys(var.vpcs), keys(var.vpcs)) :
    "${pair[0]}-to-${pair[1]}" => {
      from = pair[0]
      to   = pair[1]
    }
    if pair[0] != pair[1]
  }

  route_table_id         = aws_route_table.public[each.value.from].id
  destination_cidr_block = var.vpcs[each.value.to].cidr
  transit_gateway_id     = aws_ec2_transit_gateway.this.id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.spokes]
}
