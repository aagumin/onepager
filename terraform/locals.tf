locals {
  public_ipv4 = coalesce(try(twc_floating_ip.public_ipv4.ip, null), try(twc_server.this.main_ipv4, null), "")
}
