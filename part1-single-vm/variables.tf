variable "vm_list" {
  type = list(object({
    name      = string
    ram       = number
    cpus      = number
    disk_gb   = number
    media     = string
    hostonly  = string
  }))
  default = [
    {
      name     = "terraform-ubuntu"
      ram      = 2048
      cpus     = 2
      disk_gb  = 20
      media    = "/home/dago-cring/Documents/ubuntu-24.04.2-live-server-amd64.iso" # change this
      hostonly = "vboxnet0"  # change if your host-only name differs
    }
  ]
}

