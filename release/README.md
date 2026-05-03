# Flussonic 24.03 — One-Command Installer (Ubuntu 22.04 / 24.04)

Installer automatizado para Flussonic Media Server 24.03 com licença embutida.

## Instalação (1 comando)

Em uma instalação limpa de Ubuntu 22.04 ou 24.04, execute como root:

```bash
curl -fsSL https://raw.githubusercontent.com/<USER>/<REPO>/main/install.sh | sudo bash
```

Substitua `<USER>/<REPO>` pelo seu usuário/repositório no GitHub.

O script faz tudo sozinho:

1. Atualiza o `apt` e instala dependências (`curl`, `wget`, `unzip`, `ca-certificates`).
2. Baixa todos os pacotes `.deb` a partir do **GitHub Release** `v24.03` deste repositório.
3. Instala os pacotes na ordem correta (Erlang primeiro) e resolve dependências com `apt-get install -f`.
4. Copia o `flussonic.conf` para `/etc/flussonic/`.
5. Acrescenta o redirecionamento de licença em `/etc/hosts` (idempotente — não duplica se já existir).
6. Reinicia o serviço `flussonic`.
7. Imprime URL, usuário e senha de acesso.

## Acesso após a instalação

| Campo    | Valor                  |
|----------|------------------------|
| URL      | `http://<IP>:80`       |
| Usuário  | `admin`                |
| Senha    | `admin123`             |

## Estrutura do repositório

```
.
├── install.sh          # Instalador 1-comando (lê do GitHub Release)
├── flussonic.conf      # Configuração mínima padrão
├── README.md           # Este arquivo
└── upload-release.sh   # Helper para publicar os .deb no Release v24.03
```

> Os pacotes `.deb` (~166 MB no total) **não ficam no repositório Git** — eles são publicados como assets em um GitHub Release, evitando o limite de 100 MB por arquivo do Git e mantendo o `clone` rápido.

## Como publicar (uma vez, pelo mantenedor)

Pré-requisitos: [`gh` CLI](https://cli.github.com/) autenticado (`gh auth login`).

```bash
# 1) Crie e suba o repositório vazio (público)
gh repo create <USER>/<REPO> --public --source=. --push

# 2) Edite REPO_OWNER/REPO_NAME no install.sh ou
#    exporte FLUSSONIC_RELEASE_URL no momento de rodar.

# 3) Publique os .deb como assets do release v24.03
./upload-release.sh /caminho/para/pasta/com/os/debs
```

## Variáveis de ambiente (avançado)

Você pode sobrescrever as origens de download sem editar o script:

```bash
FLUSSONIC_RELEASE_URL="https://github.com/<USER>/<REPO>/releases/download/v24.03" \
FLUSSONIC_RAW_URL="https://raw.githubusercontent.com/<USER>/<REPO>/main" \
sudo -E bash install.sh
```

## Licença

```
l4|AbOFvyPq7piW0ub_MfFUL2|r6BzpmVPpjgKpn9IunpFp6lLbCZOp3
```

## Aviso

Este projeto é fornecido para fins **educacionais**. O uso comercial do Flussonic exige licença oficial — consulte https://flussonic.com/.
