# Used to define local variables for Proxmox configuration and authentication, sourced from an encrypted secrets file using the sops provider.
locals {
  # Proxmox Configuration
  proxmox_url          = data.sops_file.my_secrets.data["PROXMOX_URL"]
  proxmox_token_id     = sensitive(data.sops_file.my_secrets.data["PROXMOX_TOKEN_ID"])
  proxmox_token_secret = sensitive(data.sops_file.my_secrets.data["PROXMOX_TOKEN_SECRET"])
  proxmox_node         = data.sops_file.my_secrets.data["PROXMOX_NODE"]
  vm_template          = data.sops_file.my_secrets.data["VM_TEMPLATE"]
  vm_id                = tonumber(data.sops_file.my_secrets.data["VM_ID"])

  # VM Auth
  ci_user     = data.sops_file.my_secrets.data["PROXMOX_CI_USER"]
  ci_password = sensitive(data.sops_file.my_secrets.data["PROXMOX_CI_PASSWORD"])
  ssh_key     = data.sops_file.my_secrets.data["PUBLIC_SSH_KEY"]

  # Network / K3s Config
  k3s_bridge          = data.sops_file.my_secrets.data["K3S_BRIDGE"]
  k3s_vlan_tag        = tonumber(data.sops_file.my_secrets.data["K3S_VLAN_TAG"])
  k3s_subnet_prefix   = data.sops_file.my_secrets.data["K3S_SUBNET_PREFIX"]
  k3s_cidr_mask       = data.sops_file.my_secrets.data["K3S_CIDR_MASK"]
  k3s_gateway         = data.sops_file.my_secrets.data["K3S_GATEWAY"]
  k3s_dns             = data.sops_file.my_secrets.data["K3S_DNS"]
  k3s_master_start_ip = tonumber(data.sops_file.my_secrets.data["K3S_MASTER_START_IP"])
  k3s_worker_start_ip = tonumber(data.sops_file.my_secrets.data["K3S_WORKER_START_IP"])
}
