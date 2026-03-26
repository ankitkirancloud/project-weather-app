resource "azurerm_linux_virtual_machine" "vm_web" {
  name                = "vm-web${count.index}"
  location            = var.location
  size                = "Standard_D2s_v3"
  resource_group_name = azurerm_resource_group.prodRG.name
  admin_username      = "inglorious"
  count               = 2



  admin_ssh_key {
    username   = "inglorious"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  network_interface_ids = [azurerm_network_interface.nic[count.index].id]

  source_image_reference {
    publisher = "Canonical"
    sku       = "22_04-lts-gen2"
    version   = "latest"
    offer     = "0001-com-ubuntu-server-jammy"


  }

}

resource "azurerm_network_interface" "nic" {
  name                = "nic-web${count.index}"
  location            = var.location
  resource_group_name = azurerm_resource_group.prodRG.name
  count               = 2

  ip_configuration {
    name                          = "nic-web-ip-conf${count.index}"
    subnet_id                     = azurerm_subnet.snet-prod.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_ip[count.index].id
  }



}

resource "azurerm_network_interface_security_group_association" "nic_association" {
  count                     = 2
  network_interface_id      = azurerm_network_interface.nic[count.index].id
  network_security_group_id = azurerm_network_security_group.asg.id
}


######LOAD BALANCER ##############


resource "azurerm_lb" "lb-prod" {
  name                = "vm-lb-${var.env}"
  location            = var.location
  resource_group_name = azurerm_resource_group.prodRG.name

  frontend_ip_configuration {
    name                 = "PublicIPAddress"
    public_ip_address_id = azurerm_public_ip.lb_ip.id
  }
}

resource "azurerm_lb_backend_address_pool" "backen_pool" {
  loadbalancer_id = azurerm_lb.lb-prod.id
  name            = "BackEndAddressPool"
}

resource "azurerm_network_interface_backend_address_pool_association" "back-association" {
  count                   = 2
  network_interface_id    = azurerm_network_interface.nic[count.index].id
  ip_configuration_name   = "nic-web-ip-conf${count.index}"
  backend_address_pool_id = azurerm_lb_backend_address_pool.backen_pool.id
}

resource "azurerm_lb_probe" "health-probe" {
  loadbalancer_id = azurerm_lb.lb-prod.id
  name            = "ssh-running-probe"
  port            = 80
  protocol        = "Http"
  request_path    = "/"
}

resource "azurerm_lb_rule" "http_rule" {
  loadbalancer_id                = azurerm_lb.lb-prod.id
  name                           = "LBRule"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "PublicIPAddress"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.backen_pool.id]
  probe_id                       = azurerm_lb_probe.health-probe.id
}
