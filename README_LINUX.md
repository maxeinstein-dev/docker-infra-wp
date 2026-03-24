# 🐧 Documentação: Ambiente WordPress Docker para Linux Nativo

Este documento descreve a configuração de um ambiente de desenvolvimento WordPress de alta performance rodando diretamente em distribuições Linux (Ubuntu, Debian, Mint, etc.).

---

## 🛠️ PARTE 1: CONFIGURAÇÃO INICIAL (Fazer apenas 1x)

### 1. Instalação do Docker Engine

1. Atualize os pacotes e instale o motor oficial:
   curl -fsSL https://get.docker.com -o get-docker.sh
   sudo sh get-docker.sh

2. Permita rodar Docker sem sudo (Segurança e Praticidade):
   sudo usermod -aG docker $USER
   (Reinicie a sua sessão/logoff para aplicar).

3. Instale o Docker Compose Plugin:
   sudo apt-get update && sudo apt-get install docker-compose-plugin

### 2. A Infraestrutura Base (Motor Central)

1. Criar a Rede Global:
   docker network create rede_global_wp

2. Configurar Segurança Global:
   Dentro do diretório `docker-infra`, crie o arquivo `.env`:
   MYSQL_ROOT_PASSWORD=sua_senha_segura

3. Subir o Motor Central:
   cd docker-infra
   docker compose up -d

### 3. Instalação do Portainer (Gestão Visual)

1. Criar volume e rodar o contêiner:
   docker volume create portainer_data
   docker run -d -p 9000:9000 --name=portainer --restart=always -v /var/run/docker.sock:/var/run/docker.sock -v portainer_data:/data portainer/portainer-ce:latest

---

## 💻 PARTE 2: O DIA A DIA NO LINUX

### Passo 1: Ligar o Docker (Se não estiver no boot)

    sudo systemctl start docker

### Passo 2: O Script de Automação (Versão Linux)

No Linux, o seu script `novo-site.sh` usa este comando automaticamente para o arquivo hosts:
echo "127.0.0.1 $DOMINIO" | sudo tee -a /etc/hosts

Para criar um novo site:
./novo-site.sh nome-do-cliente [prefixo_customizado]

### Passo 3: Clonar e Importar

1. Coloque o `wp-content` em: `repositorios-wp/nome-do-cliente/wp-content/`
2. Importe o SQL via Adminer: `http://localhost:8080` (Senha definida no .env global).

### Passo 4: WP-CLI Search-Replace

Corrija as URLs de produção para local:
docker exec wp_nome-do-cliente bash -c "curl -sO https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && php wp-cli.phar search-replace 'https://site-producao.com.br' 'http://nome-do-cliente.local' --skip-columns=guid --allow-root"

### Passo 5: Exportação e Backup

Ao final do trabalho, gere o dump de segurança:
./exportar-banco.sh nome-do-cliente
