output "created_vms" {
  value = [for v in var.vm_list : v.name]
}

