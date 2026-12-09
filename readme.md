# PostgreSQL Lab com Vagrant

Ambiente local automatizado para provisionamento de um servidor **PostgreSQL 17** em máquina virtual **Ubuntu 24.04** utilizando **Vagrant** e **VirtualBox**, configurado em modo bridge (`public_network`) para receber um endereço IP diretamente da rede interna (LAN).

## Estrutura do Projeto

```text
.
├── Vagrantfile     # Definição da VM, recursos e interface de rede bridge
├── provision.sh    # Script de instalação e configuração do PostgreSQL
├── .gitignore      # Arquivos locais ignorados pelo Git
└── README.md       # Documentação de uso
```

## Pré-requisitos

Certifique-se de ter instalados na máquina host:

* [Vagrant](https://developer.hashicorp.com/vagrant/downloads)
* [VirtualBox](https://www.virtualbox.org/)
* Cliente `psql` (opcional, para testar a conexão a partir do host)

## Configuração Antes de Executar

Antes de subir a VM, edite o arquivo `provision.sh` e ajuste as variáveis conforme a sua rede e preferência:

```bash
PG_VERSION="17"
DB_NAME="app_dev"
DB_USER="app_user"
DB_PASS="DevPass#2026"
SUBNET_CIDR="192.168.1.0/24" # Ajuste para a sub-rede da sua LAN (ex.: 192.168.0.0/24)
```

> **Nota de segurança:** Altere `DB_PASS` antes de utilizar em ambientes compartilhados e evite expor credenciais reais em repositórios públicos.

## Como Executar

1. **Clone o repositório e acesse a pasta do projeto:**

   ```bash
   git clone git@github.com:SEU_USUARIO/postgres-vagrant-lab.git
   cd postgres-vagrant-lab
   ```

2. **Suba e provisione a máquina virtual:**

   ```bash
   vagrant up
   ```

   *Na primeira execução, o Vagrant poderá solicitar que você selecione qual placa de rede do host será utilizada para a bridge.*

3. **Descubra o IP atribuído à VM na sua rede interna:**

   ```bash
   vagrant ssh -c "ip -4 -br addr show"
   ```

   Anote o endereço IPv4 na faixa da sua rede local (ex.: `192.168.1.x`).

4. **Conecte-se ao PostgreSQL:**

   A partir da sua máquina host (ou de qualquer dispositivo autorizado na mesma sub-rede):

   ```bash
   PGPASSWORD="DevPass#2026" psql -h <IP_DA_VM> -p 5432 -U app_user -d app_dev
   ```

## Comandos Úteis

| Comando | Descrição |
| :--- | :--- |
| `vagrant up` | Cria, inicia e executa o provisionamento da VM |
| `vagrant provision` | Reexecuta o `provision.sh` sem reiniciar a VM |
| `vagrant reload` | Reinicia a VM e reaplica alterações do `Vagrantfile` |
| `vagrant ssh` | Acessa o terminal da VM via SSH |
| `vagrant halt` | Desliga a VM preservando os dados em disco |
| `vagrant destroy -f` | Remove completamente a VM e seus dados |