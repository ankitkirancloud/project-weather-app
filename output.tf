output "lb_ip" {
  value = azurerm_public_ip.lb_ip.ip_address

}

output "vm_ip" {
  value = azurerm_public_ip.vm_ip[0].ip_address

}

output "vm_ip1" {
  value = azurerm_public_ip.vm_ip[1].ip_address

}

