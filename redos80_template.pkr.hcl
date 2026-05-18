source "vsphere-iso" "linux-redos80-server" {
  vcenter_server = var.vsphere_server
  username = var.vsphere_user
  password = var.vsphere_password
  insecure_connection = true

  datacenter = var.datacenter
  cluster = var.cluster
  host = var.host
  datastore = var.datastore
  folder = var.folder

  tools_upgrade_policy = true
  remove_cdrom = true
  convert_to_template = true
  guest_os_type = var.guest_os_type
  vm_version = 14
  notes = "Built by HashiCorp Packer on ${local.buildtime}."
  vm_name = var.vm_name
  firmware = "bios"

  snapshot_name = "Snapshot"
  create_snapshot = true

  CPUs = var.cpu_num
  cpu_cores = var.cpu_cores
  CPU_hot_plug = true
  RAM = var.ram
  RAM_hot_plug = true

  cdrom_type = "sata"
  disk_controller_type = ["pvscsi"]
  storage {
    disk_size = var.disk_size
    disk_controller_index = 0
    disk_thin_provisioned = true
    disk_eagerly_scrub = false
  }
  network_adapters {
    network = var.network_name
    network_card = "vmxnet3"
  }

  iso_url = var.iso_url
  iso_checksum = var.iso_checksum


  boot_wait = "5s"
  boot_command = [
    "<esc><wait>vmlinuz ",
    "net.ifnames=0 ",
    "modprobe.blacklist=evbug ",
    "vga=788 ",
    "inst.ks=http://<путь к репо>/-/raw/master/http/redos8.0.cfg ",
    "acpi=force ",
    "initrd=initrd.img",
    "<enter><wait>"
  ]

  ip_wait_timeout = "60m"
  ssh_password = var.ssh_password
  ssh_username = var.ssh_user
  ssh_port = 22
  ssh_timeout = "30m"
  ssh_handshake_attempts = "100"
  shutdown_command = "echo '${var.ssh_password}' | sudo -S systemctl poweroff"
  shutdown_timeout = "15m"
}

build {
  sources = ["source.vsphere-iso.linux-redos80-server"]
  provisioner "shell" {
    execute_command = "echo '${var.ssh_password}' | {{.Vars}} sudo -S -E bash '{{.Path}}'"
    environment_vars = [
      "BUILD_USERNAME=${var.ssh_user}",
    ]
    scripts = ["./scripts/setup_redos80.sh"]
    expect_disconnect = true
  }
 }
