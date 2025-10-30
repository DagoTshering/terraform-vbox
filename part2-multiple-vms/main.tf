terraform {
  required_version = ">= 1.0"
}

variable "vms" {
  description = "VM configurations"
  type = map(object({
    hostname = string
    ip       = string
    memory   = number
    cpus     = number
  }))
  default = {
    "vm1" = {
      hostname = "4IT-1"
      ip       = "192.168.56.10"
      memory   = 2048
      cpus     = 2
    }
    "vm2" = {
      hostname = "4IT-2"
      ip       = "192.168.56.11"
      memory   = 2048
      cpus     = 2
    }
  }
}

# Create Vagrantfile from template
resource "local_file" "vagrantfile" {
  filename = "${path.module}/Vagrantfile"
  content  = templatefile("${path.module}/Vagrantfile.tpl", {
    vms = var.vms
  })
}

# Provision VMs using Vagrant
resource "null_resource" "provision_vms" {
  depends_on = [local_file.vagrantfile]

  provisioner "local-exec" {
    command = "vagrant up"
  }

  triggers = {
    vagrantfile_hash = local_file.vagrantfile.content
  }
}

# Get VM status
data "external" "vm_status" {
  depends_on = [null_resource.provision_vms]
  
  program = ["bash", "-c", "vagrant status --machine-readable | grep 'state,' | jq -Rs 'split(\"\\n\") | map(select(length > 0) | split(\",\") | {(.[1]): .[3]}) | add'"]
}

output "vm_details" {
  value = {
    for key, vm in var.vms : key => {
      name     = vm.hostname
      ip       = vm.ip
      memory   = vm.memory
      cpus     = vm.cpus
    }
  }
  description = "Details of all provisioned VMs"
}

output "vagrant_command" {
  value = "Use 'vagrant ssh ${join("' or 'vagrant ssh ", [for k, v in var.vms : v.hostname])}' to connect"
}
