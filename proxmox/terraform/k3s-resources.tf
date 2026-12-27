resource "proxmox_vm_qemu" "k3s_master" {
  count       = 1
  name        = format("k3s-master-%02d", count.index + 1)
  description = "Ubuntu Server 26.04.1 LTS - Master #${count.index + 1}"
  agent       = 1
  target_node = local.proxmox_node
  vmid        = local.vm_id + count.index
  tags        = "terraform,k3s,master,test"

  clone      = local.vm_template
  full_clone = true

  start_at_node_boot = true
  scsihw             = "virtio-scsi-single"
  boot               = "order=scsi0;net0"

  cpu {
    cores   = 4
    type    = "host"
    sockets = 1
  }
  memory = 4096

  network {
    id     = 0
    bridge = local.k3s_bridge
    model  = "virtio"
    tag    = local.k3s_vlan_tag
  }

  disks {
    ide {
      ide0 {
        cloudinit {
          storage = "local-lvm"
        }
      }
    }
    scsi {
      scsi0 {
        disk {
          storage = "local-lvm"
          size    = "32G"
        }
      }
    }
  }

  ipconfig0  = format("ip=%s.%d/%s,gw=%s", local.k3s_subnet_prefix, local.k3s_master_start_ip + count.index, local.k3s_cidr_mask, local.k3s_gateway)
  nameserver = local.k3s_dns
  ciuser     = local.ci_user
  cipassword = local.ci_password
  sshkeys    = local.ssh_key
}

resource "proxmox_vm_qemu" "k3s_worker" {
  count       = 2
  name        = format("k3s-worker-%02d", count.index + 1)
  description = "Ubuntu Server 26.04 LTS - Worker #${count.index + 1}"
  agent       = 1
  target_node = local.proxmox_node
  vmid        = local.vm_id + 3 + count.index # this is to avoid VMID conflict with masters
  tags        = "terraform,k3s,worker,test"

  # This line ensures the order: masters first, then workers
  depends_on = [proxmox_vm_qemu.k3s_master]

  clone      = local.vm_template
  full_clone = true

  start_at_node_boot = true
  scsihw             = "virtio-scsi-single"
  boot               = "order=scsi0;net0"

  cpu {
    cores   = 4
    type    = "host"
    sockets = 1
  }
  memory = 4096

  network {
    id     = 0
    bridge = local.k3s_bridge
    model  = "virtio"
    tag    = local.k3s_vlan_tag
  }

  disks {
    ide {
      ide0 {
        cloudinit {
          storage = "local-lvm"
        }
      }
    }
    scsi {
      scsi0 {
        disk {
          storage = "local-lvm"
          size    = "32G"
        }
      }
      scsi1 {
        disk {
          storage = "local-lvm"
          size    = "100G"
        }
      }
    }
  }

  ipconfig0  = format("ip=%s.%d/%s,gw=%s", local.k3s_subnet_prefix, local.k3s_worker_start_ip + count.index, local.k3s_cidr_mask, local.k3s_gateway)
  nameserver = local.k3s_dns
  ciuser     = local.ci_user
  cipassword = local.ci_password
  sshkeys    = local.ssh_key
}
