output "firewall_private_ip" {
  description = "Private IP of the Azure Firewall, the next hop of the spoke 0.0.0.0/0 route."
  value       = module.forced_tunneling.firewall_private_ip
}

output "firewall_public_ip" {
  description = "Public egress IP of the Azure Firewall."
  value       = module.forced_tunneling.firewall_public_ip
}

output "route_table_id" {
  description = "ID of the forced-tunneling route table bound to the spoke subnets."
  value       = module.forced_tunneling.route_table_id
}
