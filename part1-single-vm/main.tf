terraform {
  required_version = ">= 1.0"
}

resource "null_resource" "create_vm" {
  count = length(var.vm_list)

  triggers = {
    vm_name = var.vm_list[count.index].name
  }

  provisioner "local-exec" {
    command = "${path.module}/create_vm.sh ${var.vm_list[count.index].name} ${var.vm_list[count.index].ram} ${var.vm_list[count.index].cpus} ${var.vm_list[count.index].disk_gb} ${var.vm_list[count.index].media} ${var.vm_list[count.index].hostonly}"
    interpreter = ["/bin/bash", "-c"]
  }
}
