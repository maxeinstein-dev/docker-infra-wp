#!/bin/bash

# Garante que o script rode a partir da pasta raiz (sites-locais)
cd "$(dirname "$0")"

# 1. Segurança: Carrega a senha do banco central
if [ -f "docker-infra/.env" ]; then
  source docker-infra/.env
else
  echo "Erro: Arquivo de segurança docker-infra/.env não encontrado."
  exit 1
fi

# 2. Validação de parâmetros
if [ -z "$1" ]; then
  echo "Erro: Informe o nome do projeto."
  echo "Uso: ./novo-site.sh nome-do-cliente [prefixo_tabelas_]"
  exit 1
fi

PROJETO=$1
PREFIXO=${2:-wp_} 
DOMINIO="${PROJETO}.local"
BANCO="db_${PROJETO//-/_}"

echo "Preparando o ambiente para: $PROJETO..."

# 3. Cria a estrutura do cliente
mkdir -p "repositorios-wp/$PROJETO/wp-content"
cd "repositorios-wp/$PROJETO"

cat <<EOF > .env
NOME_PROJETO=$PROJETO
MEU_DOMINIO=$DOMINIO
NOME_DO_BANCO=$BANCO
PREFIXO_TABELAS=$PREFIXO
SENHA_BANCO=${MYSQL_ROOT_PASSWORD}
EOF

cat <<'EOF' > docker-compose.yml
networks:
  rede_global_wp:
    external: true

services:
  wordpress:
    image: wordpress:latest
    container_name: wp_${NOME_PROJETO}
    environment:
      VIRTUAL_HOST: ${MEU_DOMINIO}
      WORDPRESS_DB_HOST: mysql_servidor_unico:3306
      WORDPRESS_DB_USER: root
      WORDPRESS_DB_PASSWORD: ${SENHA_BANCO}
      WORDPRESS_DB_NAME: ${NOME_DO_BANCO}
      WORDPRESS_TABLE_PREFIX: ${PREFIXO_TABELAS}
    volumes:
      - ./wp-content:/var/www/html/wp-content
    networks:
      - rede_global_wp
    restart: always
EOF

# Volta para a raiz para os próximos comandos globais
cd ../../

# 4. Cria o banco de dados
echo "Criando banco de dados $BANCO no servidor central..."
docker exec mysql_servidor_unico mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" -e "CREATE DATABASE IF NOT EXISTS \`${BANCO}\`;"

# 5. Inicia o contêiner
echo "Iniciando o contêiner do projeto $PROJETO..."
cd "repositorios-wp/$PROJETO"
docker compose up -d
cd ../../

# 6. Injeção Inteligente no arquivo hosts (Cross-Platform)
echo "Configurando o domínio local ($DOMINIO)..."
if grep -qEi "Microsoft|WSL" /proc/version &> /dev/null; then
    echo "Ambiente detectado: Windows (WSL)."
    echo "(O Windows vai exibir uma janela pedindo permissão de Administrador. Clique em Sim!)"
    powershell.exe -Command "Start-Process cmd -Verb RunAs -ArgumentList '/c echo 127.0.0.1 $DOMINIO >> C:\Windows\System32\drivers\etc\hosts'"
else
    echo "Ambiente detectado: Linux Nativo."
    echo "Pode ser solicitada a sua senha (sudo) para atualizar o arquivo /etc/hosts:"
    echo "127.0.0.1 $DOMINIO" | sudo tee -a /etc/hosts > /dev/null
fi

echo "------------------------------------------------"
echo "✅ Sucesso! O site $PROJETO está rodando."
echo "🌐 URL: http://$DOMINIO"
echo "🗄️ Banco: $BANCO"
echo "🔑 Prefixo: $PREFIXO"
echo "------------------------------------------------"