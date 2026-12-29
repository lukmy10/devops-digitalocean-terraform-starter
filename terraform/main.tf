terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
}

variable "digitalocean_token" {}
variable "region"             {}
variable "size"               {}
variable "image"              {}
variable "public_key"         {}

provider "digitalocean" {
  token = var.digitalocean_token
}

resource "digitalocean_vpc" "vpc" {
  name     = "vpc-test"
  region   = var.region
  ip_range = "10.0.0.0/16"
}

resource "digitalocean_ssh_key" "ssh_key" {
  name       = "ssh-test"
  public_key = file(pathexpand(var.public_key))
}

resource "digitalocean_droplet" "vm" {
  name     = "vm-test"
  region   = var.region
  size     = var.size
  image    = var.image
  vpc_uuid = digitalocean_vpc.vpc.id
  ssh_keys = [digitalocean_ssh_key.ssh_key.id]
}

resource "digitalocean_firewall" "fw" {
  name        = "fw-test"
  droplet_ids = [digitalocean_droplet.vm.id]

  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "udp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "icmp"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}

output "ssh" {
  description = "SSH connection command for the provisioned Droplet"
  value       = "ssh root@${digitalocean_droplet.vm.ipv4_address}"
}
