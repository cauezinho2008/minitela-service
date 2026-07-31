# minitela-service

Configura um serviço systemd para executar o [open-minitela-R15M](https://github.com/rpelicia/open-minitela-R15M) automaticamente no **login** e ao **acordar da suspensão** em notebooks Positivo R15M/C15M.

## Instalação

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USER/minitela-service/main/install.sh | bash
```

> Substitua `YOUR_USER` pelo seu nome de usuário do GitHub após criar o fork.

### O que o script faz

1. Instala `python3-serial` (se necessário)
2. Baixa o `minitela.py` do repositório upstream para `~/.local/bin/`
3. Cria regra **udev** (`/etc/udev/rules.d/99-minitela.rules`) para acesso ao dispositivo sem `sudo`
4. Cria e ativa **serviço de login**: roda o script ao entrar na sessão gráfica
5. Cria e ativa **serviço de resume**: roda o script após suspender/hibernar

## Uso manual

```bash
# Desliga a mini tela
minitela.py 0

# Brilho máximo com texto personalizado
minitela.py 100 "Hello world"

# Brilho mínimo com monitoramento contínuo da bateria
nohup bash -c 'while true; do minitela.py 1; sleep 5; done' > /dev/null 2>&1 &
```

## Verificar status dos serviços

```bash
# Login
systemctl --user status minitela.service

# Resume
sudo systemctl status minitela-resume.service
```

## Desinstalar

```bash
sudo systemctl disable --now minitela-resume.service
sudo rm /etc/systemd/system/minitela-resume.service
systemctl --user disable --now minitela.service
rm ~/.config/systemd/user/minitela.service
sudo rm /etc/udev/rules.d/99-minitela.rules
sudo udevadm control --reload-rules
rm ~/.local/bin/minitela.py
```

## Licença

MIT
