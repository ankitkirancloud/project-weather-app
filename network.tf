#############PROD RG ###########

resource "azurerm_resource_group" "prodRG" {
  name     = "RG-${var.env}"
  location = var.location
}



##########VNET##############

resource "azurerm_virtual_network" "network" {
  name                = "vn-${var.env}"
  resource_group_name = azurerm_resource_group.prodRG.name
  location            = var.location
  address_space       = ["10.0.0.0/21"]
}

resource "azurerm_subnet" "snet-prod" {
  name                 = "vm-subnet"
  resource_group_name  = azurerm_resource_group.prodRG.name
  virtual_network_name = azurerm_virtual_network.network.name
  address_prefixes     = ["10.0.1.0/24"]
}




resource "azurerm_public_ip" "lb_ip" {

  name                = "pub-ip-${var.env}-lb"
  resource_group_name = azurerm_resource_group.prodRG.name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"

}
resource "azurerm_public_ip" "vm_ip" {
  count               = 2
  name                = "vm-ip-${count.index}"
  resource_group_name = azurerm_resource_group.prodRG.name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"

}


resource "azurerm_network_security_group" "asg" {
  name                = "vm-asg"
  location            = var.location
  resource_group_name = azurerm_resource_group.prodRG.name

  security_rule {
    name                       = "nsg-vm-22"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "https"
    priority                   = 101
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"

  }

}
