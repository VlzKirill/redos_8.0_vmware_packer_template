// vsphere settings

vsphere_server     = "vsphere.ru"
datacenter         = "Mydatacenter"
host               = "host.vsphere.ru"
cluster            = "My Cluster"
resource_pool      = "Some Pool"
datastore          = "MainStore"
network_name       = "VLAN01"
folder             = "Some Folder"

// VM template settings

vm_name            = "template-RedOS-8.0"
cpu_num            = 2
cpu_cores          = 1
ram                = 4096
video_ram          = 4096
disk_size          = 30720

// OS\ISO settings

guest_os_type      = "ubuntu64Guest"
iso_url            = "http://<url to redos image>/redos-8-20240218.1-Everything-x86_64-DVD1.iso"
iso_checksum       = "md5:49c93e5c4ec8cef4ce44386af072b1b7"
