# Carbonio Shared Mailbox Toolkit

Adaptação do Zimbra Shared Mailbox Toolkit para o Carbonio (Zextras).

## Sobre

Este toolkit permite criar e gerenciar caixas postais compartilhadas no Carbonio, 
compartilhando caixas de departamentos/equipes com usuários individuais.

**Versão original**: [Zimbra-Community/shared-mailbox-toolkit](https://github.com/Zimbra-Community/shared-mailbox-toolkit)

**Adaptado para**: Carbonio (Zextras)

## Diferenças do Zimbra para o Carbonio

| Item | Zimbra | Carbonio |
|------|--------|----------|
| Usuário do sistema | `su - zimbra` | `sudo -u zextras` |
| Comando principal | `zmprov` / `zmmailbox` | `/opt/zextras/bin/carbonio prov/mailbox` |
| Caminho base | `/opt/zimbra/` | `/opt/zextras/` |

## Comandos Disponíveis

- `subzim` - Compartilhar uma caixa inteira com outro usuário
- `unsubzim` - Revogar compartilhamento de caixa inteira
- `acctalias` - Listar todas as contas
- `personagen` - Gerar personas para aliases
- `removeshares` - Revogar todos os compartilhamentos de uma conta
- `submachinegun` - Forçar compartilhamento em massa de subpastas

## Instalação

```bash
# Clone o repositório
git clone https://github.com/marcelonees/carbonio-shared-mailbox-toolkit.git
cd carbonio-shared-mailbox-toolkit

# Copiar scripts para o PATH do sistema
sudo cp bin/* /usr/local/sbin/
sudo chmod 755 /usr/local/sbin/subzim
sudo chmod 755 /usr/local/sbin/unsubzim
sudo chmod 755 /usr/local/sbin/acctalias
sudo chmod 755 /usr/local/sbin/personagen
sudo chmod 755 /usr/local/sbin/removeshares
sudo chmod 755 /usr/local/sbin/submachinegun