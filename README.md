# 🚀 Documentação: Ambiente de Desenvolvimento WordPress com Docker (Hub & Spoke)

Este documento descreve a configuração e o fluxo de trabalho de um ambiente local para desenvolvimento WordPress utilizando Docker Engine nativo via WSL2 no Windows. Esta arquitetura substitui ferramentas visuais pesadas por uma infraestrutura de microsserviços ultraleve, segura e de alta performance.

---

## 🛠️ PARTE 1: CONFIGURAÇÃO INICIAL (Fazer apenas 1x)

### 1. Pré-requisitos: Instalar o WSL2 (Windows)

1. Abra o **PowerShell como Administrador**.
2. Execute o comando:
   wsl --install
3. Reinicie o computador e defina o seu usuário/senha no terminal Linux que se abrirá.
4. (Opcional) No PowerShell, garanta a versão 2:
   wsl --set-default-version 2

### 2. Instalação do Motor (Docker Engine Nativo no WSL2)

1. Abra o PowerShell e digite `wsl` para acessar o Linux.
2. Instale o Docker Engine:
   curl -fsSL https://get.docker.com -o get-docker.sh
   sudo sh get-docker.sh
3. Adicione o seu usuário ao grupo do Docker para não precisar usar o `sudo`:
   sudo usermod -aG docker $USER
   (Feche o terminal e abra novamente com `wsl` para aplicar as permissões).
4. Instale o plugin do Compose:
   sudo apt-get update && sudo apt-get install docker-compose-plugin

### 3. A Infraestrutura Base (Motor Central e Segurança)

1. Criar a Rede Global:
   docker network create rede_global_wp
2. Criar o arquivo de segurança Global:
   Dentro do diretório `docker-infra`, crie um arquivo chamado `.env` e defina a senha do banco de dados central:
   MYSQL_ROOT_PASSWORD=sua_senha_segura
3. Subir o Motor Central:
   Ainda dentro da pasta `docker-infra`, execute:
   docker compose up -d

### 4. Instalação do Portainer (Painel Visual)

Para gerenciar os contêineres sem o Docker Desktop:

1. Crie o volume de dados:
   docker volume create portainer_data
2. Inicie o Portainer:
   docker run -d -p 8000:8000 -p 9000:9000 --name=portainer --restart=always -v /var/run/docker.sock:/var/run/docker.sock -v portainer_data:/data portainer/portainer-ce:latest
3. Acesse `http://localhost:9000` no navegador, crie a sua senha de administrador e conecte ao ambiente "Local".

---

## 💻 PARTE 2: O DIA A DIA DO DESENVOLVEDOR

Siga este fluxo sempre que for iniciar o seu dia de trabalho ou pegar em um projeto novo.

### Passo 1: Ligar os Motores (Ao iniciar o PC)

Como não usamos o Docker Desktop, o motor do Docker inicia desligado para poupar RAM.

1. Abra o terminal (PowerShell -> digite `wsl`).
2. Ligue o serviço do Docker:
   sudo service docker start
   (Os contêineres com `restart: always` vão iniciar automaticamente).

### Passo 2: Criar o Ambiente do Cliente

Na raiz do diretório `sites-locais`:
Para o prefixo padrão (wp*):
./novo-site.sh nome-do-cliente
Para um prefixo customizado do banco de produção (ex: xe8s*):
./novo-site.sh nome-do-cliente xe8s\_

_(Nota: O script pedirá permissão de Administrador no Windows para injetar o domínio no arquivo hosts automaticamente. Clique em Sim)._

### Passo 3: Clonar o Código (Temas e Plugins)

Coloque a pasta `wp-content` do repositório da empresa dentro da pasta gerada:
repositorios-wp/nome-do-cliente/wp-content/

### Passo 4: Importar o Banco de Dados (Dump)

1. Acesse o Adminer: `http://localhost:8080`
2. Faça login (Usuário: root | Senha: a mesma definida no arquivo docker-infra/.env).
3. Selecione o banco de dados (ex: db_nome_do_cliente).
4. Clique em "Importar" e carregue o arquivo `.sql` de produção.

### Passo 5: Substituir as URLs (Para não redirecionar para produção)

No terminal do WSL, execute (ajustando os domínios):
docker exec wp_nome-do-cliente bash -c "curl -sO https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && php wp-cli.phar search-replace 'https://url-de-producao.com.br' 'http://nome-do-cliente.local' --skip-columns=guid --allow-root"

### Passo 6: Programar e Monitorar

- Site: `http://nome-do-cliente.local`
- Portainer (RAM, logs, reiniciar): `http://localhost:9000`

### Passo 7: Finalizar o Dia (Exportar o Banco de Dados)

Na raiz (`sites-locais`), execute o script para gerar um dump seguro e atualizado (sem expor senhas no código):
./exportar-banco.sh nome-do-cliente
