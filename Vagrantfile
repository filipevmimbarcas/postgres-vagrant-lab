Vagrant.configure("2") do |config|
  config.vm.box = "bento/ubuntu-24.04"
  config.vm.hostname = "pg-lab"

  # Conecta a VM diretamente à rede interna (bridge) via DHCP
  config.vm.network "public_network"

  # config.vm.network "public_network", bridge: "wlp3s0"

  config.vm.provider "virtualbox" do |vb|
    vb.name = "postgres-lab"
    vb.memory = "2048"
    vb.cpus = 2
  end

  config.vm.provision "shell", path: "provision.sh"
end