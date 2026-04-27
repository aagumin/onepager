terraform {
  required_version = ">= 1.4.4"

  required_providers {
    twc = {
      source  = "tf.timeweb.cloud/timeweb-cloud/timeweb-cloud"
      version = "= 1.6.13"
    }
  }
}

provider "twc" {}

data "twc_configurator" "this" {
  location  = var.location
  disk_type = "nvme"
}

data "twc_os" "ubuntu" {
  name    = "ubuntu"
  version = "26.04"
}

resource "twc_floating_ip" "public_ipv4" {
  availability_zone = var.availability_zone
  ptr               = var.domain_name != "" ? var.domain_name : null
  comment           = "${var.server_name} public IPv4"
}

resource "twc_ssh_key" "this" {
  name = "${var.server_name}-key"
  body = file(pathexpand(var.ssh_public_key_path))
}

resource "twc_server" "this" {
  name              = var.server_name
  hostname          = var.hostname
  os_id             = data.twc_os.ubuntu.id
  availability_zone = var.availability_zone
  floating_ip_id    = twc_floating_ip.public_ipv4.id

  ssh_keys_ids = [twc_ssh_key.this.id]
  cloud_init = templatefile("${path.module}/cloud-init.yaml.tftpl", {
    site_html_b64 = base64encode(file("${path.module}/../index.html"))
    domain_name   = var.domain_name
    certbot_email = var.certbot_email
    expected_ipv4 = twc_floating_ip.public_ipv4.ip
  })

  configuration {
    configurator_id = data.twc_configurator.this.id
    disk            = var.disk_mb
    cpu             = var.cpu
    ram             = var.ram_mb
  }
}
