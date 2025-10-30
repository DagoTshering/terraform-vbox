Vagrant.configure("2") do |config|
  config.vm.box = "ubuntu/jammy64"
  
  %{~ for key, vm in vms ~}
  config.vm.define "${vm.hostname}" do |node|
    node.vm.hostname = "${vm.hostname}"
    node.vm.network "private_network", ip: "${vm.ip}"
    
    node.vm.provider "virtualbox" do |vb|
      vb.name = "${vm.hostname}"
      vb.memory = ${vm.memory}
      vb.cpus = ${vm.cpus}
    end
  end
  %{~ endfor ~}
end
