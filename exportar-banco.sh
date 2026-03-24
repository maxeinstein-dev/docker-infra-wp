#!/bin/bash

# 0. Segurança: Carrega a senha do banco central
if [ -f "docker-infra/.env" ]; then
  source docker-infra/.env
else
  echo "Erro: Arquivo de segurança docker-infra/.env não encontrado."
  exit 1
fi

if [ -z "$1" ]; then
  echo "Erro: Informe o nome do projeto para exportar o banco."
  exit 1
fi

PROJETO=$1
BANCO="db_${PROJETO//-/_}"
DATA=$(date +%Y%m%d_%H%M)
ARQUIVO_DUMP="repositorios-wp/$PROJETO/dump_${PROJETO}_${DATA}.sql"

echo "Gerando o dump do banco de dados '$BANCO'..."

docker exec mysql_servidor_unico mysqldump -uroot -p"${MYSQL_ROOT_PASSWORD}" "$BANCO" > "$ARQUIVO_DUMP"

if [ $? -eq 0 ]; then
  echo "✅ Sucesso! O banco de dados foi exportado em: $ARQUIVO_DUMP"
else
  echo "❌ Erro ao exportar o banco de dados."
  rm -f "$ARQUIVO_DUMP"
fi