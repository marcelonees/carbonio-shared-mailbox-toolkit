#!/bin/bash

# Copyright (C) 2014-2023 Barry de Graaff
# Adaptado para Carbonio por migração Zimbra->Carbonio
# 
# Bugs e feedback: https://github.com/marcelonees/carbonio-shared-mailbox-toolkit/issues
# 
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 2 of the License, or
# (at your option) any later version.
# 
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
# 
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see http://www.gnu.org/licenses/.

set -e
# set -x  # Descomente para debug

echo "Carbonio Shared Mailbox Toolkit Installer"
echo "Adaptado para Carbonio (Zextras)"

# Make sure only root can run our script
if [ "$(id -u)" != "0" ]; then
   echo "Este script deve ser executado como root" 1>&2
   exit 1
fi

# Verificar se o Carbonio está instalado
if [ ! -d "/opt/zextras" ]; then
   echo "ERRO: Diretório /opt/zextras não encontrado."
   echo "Certifique-se de que o Carbonio está instalado corretamente."
   exit 1
fi

# Verificar se o comando carbonio existe
if [ ! -f "/opt/zextras/bin/carbonio" ]; then
   echo "ERRO: Comando carbonio não encontrado em /opt/zextras/bin/"
   exit 1
fi

# Menu interativo de instalação
if [ -z "$1" ]; then
   echo "Verificando sistema de pacotes..."
   set +e
   YUM_CMD=$(which yum)
   DNF_CMD=$(which dnf)
   APT_CMD=$(which apt)
   set -e 
   
   # Instalar whiptail se necessário
   if [[ ! -z $YUM_CMD ]]; then
      yum install -y newt
   elif [[ ! -z $DNF_CMD ]]; then
      dnf install -y newt
   elif [[ ! -z $APT_CMD ]]; then
      apt-get install -y whiptail
   fi
   
   # Menu de seleção de componentes
   one=$(whiptail --title "Carbonio Shared Mailbox Toolkit Installer" \
   --checklist "Selecione os componentes para instalar.\nComandos CLI sempre são instalados." \
   15 60 4 \
   "CLI Tools" "Comandos de linha (subzim, unsubzim, etc)" on \
   "X-Authenticated-User header" "Header para identificar usuário autenticado" on \
   "Help files" "Arquivos de ajuda (se disponíveis)" off \
   --clear 3>&1 1>&2 2>&3)
   
   if [ "$?" = "1" ]; then
      echo "Instalação cancelada pelo usuário"
      exit 0
   fi   
   set -- "$one" "$2"
fi

echo "Verificando dependências (git, zip)..."
set +e
YUM_CMD=$(which yum)
DNF_CMD=$(which dnf)
APT_CMD=$(which apt)
set -e 

if [[ ! -z $YUM_CMD ]]; then
   yum install -y git zip newt
elif [[ ! -z $DNF_CMD ]]; then
   dnf install -y git zip newt
elif [[ ! -z $APT_CMD ]]; then
   apt-get install -y git zip whiptail
fi

# Criar diretório temporário
TMPFOLDER="$(mktemp -d /tmp/carbonio-shared-mailbox-toolkit.XXXXXXXX)"

echo "Baixando Carbonio Shared Mailbox Toolkit para $TMPFOLDER"
cd $TMPFOLDER

# Clonar seu repositório adaptado
if [ ! -d "carbonio-shared-mailbox-toolkit" ]; then
   git clone --depth=1 https://github.com/marcelonees/carbonio-shared-mailbox-toolkit.git
   cd carbonio-shared-mailbox-toolkit
else
   cd carbonio-shared-mailbox-toolkit
   git pull
fi

# Instalar CLI Tools (sempre instalado se selecionado ou se não houver menu)
if [[ $1 == *"CLI Tools"* ]] || [[ -z "$1" ]]; then
   echo "Instalando ferramentas CLI..."
   
   # Verificar se a pasta bin existe
   if [ -d "bin" ]; then
      # Criar diretório de scripts se não existir
      mkdir -p /usr/local/sbin
      
      # Copiar scripts e tornar executáveis
      cp -v bin/* /usr/local/sbin/ 2>/dev/null || echo "Nenhum script encontrado em bin/"
      chmod +x /usr/local/sbin/subzim 2>/dev/null || true
      chmod +x /usr/local/sbin/unsubzim 2>/dev/null || true
      chmod +x /usr/local/sbin/acctalias 2>/dev/null || true
      chmod +x /usr/local/sbin/personagen 2>/dev/null || true
      chmod +x /usr/local/sbin/removeshares 2>/dev/null || true
      chmod +x /usr/local/sbin/submachinegun 2>/dev/null || true
      
      echo "Ferramentas CLI instaladas em /usr/local/sbin/"
   else
      echo "AVISO: Pasta bin não encontrada no repositório"
   fi
fi

# Instalar X-Authenticated-User header
if [[ $1 == *"X-Authenticated-User header"* ]]; then
   echo "Habilitando cabeçalho X-Authenticated-User..."
   
   # Comandos para Carbonio (equivalentes aos do Zimbra)
   sudo -u zextras /opt/zextras/bin/carbonio prov mcf zimbraSmtpSendAddAuthenticatedUser TRUE
   sudo -u zextras /opt/zextras/bin/carbonio prov mcf zimbraMtaSmtpdSaslAuthenticatedHeader yes
   
   echo "Cabeçalho X-Authenticated-User habilitado"
fi

# Instalar arquivos de ajuda (se existirem)
if [[ $1 == *"Help files"* ]]; then
   if [ -d "help" ]; then
      echo "Instalando arquivos de ajuda..."
      mkdir -p /usr/local/share/carbonio-shared-mailbox-toolkit
      cp -rv help/* /usr/local/share/carbonio-shared-mailbox-toolkit/ 2>/dev/null || true
      echo "Arquivos de ajuda instalados em /usr/local/share/carbonio-shared-mailbox-toolkit/"
   else
      echo "AVISO: Pasta help não encontrada"
   fi
fi

echo "Flush do cache de configuração"
sudo -u zextras /opt/zextras/bin/carbonio prov fc all 2>/dev/null || true

echo "--------------------------------------------------------------------------------------------------------------"
echo "Carbonio Shared Mailbox Toolkit instalado com sucesso!"

# Instruções de reinicialização de serviços
if [[ $1 == *"X-Authenticated-User header"* ]]; then
   echo
   echo "Para ativar o cabeçalho X-Authenticated-User, reinicie os serviços MTA:"
   echo "  sudo -u zextras /opt/zextras/bin/carbonio service mta restart"
   echo "  OU"
   echo "  systemctl restart carbonio-mta"
fi

echo
echo "Comandos disponíveis:"
echo "  subzim        - Compartilhar caixa inteira"
echo "  unsubzim      - Revogar compartilhamento"
echo "  acctalias     - Listar contas"
echo "  personagen    - Gerar personas para aliases"
echo "  removeshares  - Revogar todos compartilhamentos de uma conta"
echo "  submachinegun - Forçar compartilhamento em massa"

echo
echo "Exemplo de uso:"
echo "  sudo subzim vendas@dominio.com joao@dominio.com"

# Verificar limite de sessões do Carbonio
SESSION_LIMIT=$(sudo -u zextras /opt/zextras/bin/carbonio prov gcf zimbra_session_limit_admin 2>/dev/null | awk '{print $2}' | head -1)
if [[ ! -z "$SESSION_LIMIT" ]] && [ "$SESSION_LIMIT" -lt 10 ] 2>/dev/null; then
   echo
   echo "AVISO: zimbra_session_limit_admin é: $SESSION_LIMIT"
   echo "Considere aumentá-lo para 10 para evitar problemas ao criar compartilhamentos via Web UI:"
   echo "  sudo -u zextras /opt/zextras/bin/carbonio prov mcf zimbra_session_limit_admin 10"
   echo "  sudo -u zextras /opt/zextras/bin/carbonio service mailbox restart"
fi

# Limpeza
cd /
rm -Rf $TMPFOLDER

echo
echo "Instalação concluída!"