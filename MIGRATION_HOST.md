# Migração do Fiscal Tocmix para um host

Este projeto está preparado para rodar em produção com **Docker + SQLite persistente**. É o caminho mais simples para VPS, Railway ou qualquer host que aceite containers.

## O que foi ajustado para produção

- `package.json` e `package-lock.json` foram sincronizados para permitir instalação reproduzível.
- `@types/jspdf` foi removido porque `jspdf` já inclui tipos próprios.
- `jspdf-autotable` foi mantido como dependência real e incluído no lockfile.
- `npm start` agora usa `node`, não `bun`, para funcionar em VPS comum.
- `next.config.ts` não ignora mais erros TypeScript no build.
- `Dockerfile` agora usa `npm ci` estrito e inclui Prisma no runtime.
- `docker-entrypoint.sh` executa `prisma db push --skip-generate` antes de subir a aplicação, criando/atualizando o SQLite persistente no volume.
- `docker-compose.yml` usa `.env`, volume nomeado e healthcheck em `/api/health/ready`.
- Foram adicionados scripts em `ops/` para deploy, backup e restore do SQLite.

---

## Opção recomendada: VPS com Docker

### 1. Preparar o servidor

Use Ubuntu 22.04/24.04 em um VPS com pelo menos 1 GB de RAM, idealmente 2 GB.

```bash
ssh root@IP_DO_SERVIDOR
apt update && apt upgrade -y
curl -fsSL https://get.docker.com | sh
systemctl enable --now docker
apt install -y git
```

### 2. Enviar o projeto ao GitHub

Na sua máquina local:

```bash
git init
git add .
git commit -m "Preparar Fiscal Tocmix para produção"
git branch -M main
git remote add origin https://github.com/SEU_USUARIO/fiscal-tocmix.git
git push -u origin main
```

### 3. Clonar e configurar no VPS

```bash
cd /opt
git clone https://github.com/SEU_USUARIO/fiscal-tocmix.git
cd fiscal-tocmix
cp .env.example .env
nano .env
```

Configuração mínima do `.env`:

```env
DATABASE_URL="file:/app/db/custom.db"
PORT=3000
```

Opcional, quando houver chave da CNPJA:

```env
CNPJA_API_KEY="sua-chave"
```

### 4. Subir a aplicação

```bash
docker compose up -d --build
docker compose ps
docker compose logs -f --tail=100 fiscal-tocmix
```

A aplicação ficará disponível em:

```text
http://IP_DO_SERVIDOR:3000
```

### 5. Configurar domínio com HTTPS

Aponte o DNS do domínio para o IP do VPS:

```text
A  app.seudominio.com  IP_DO_SERVIDOR
```

Instale o Caddy:

```bash
apt install -y caddy
```

Crie o arquivo:

```bash
cat > /etc/caddy/Caddyfile <<'CADDY'
app.seudominio.com {
  encode gzip zstd
  reverse_proxy 127.0.0.1:3000
}
CADDY

systemctl reload caddy
```

Acesse:

```text
https://app.seudominio.com
```

---

## Rotina de atualização

No VPS:

```bash
cd /opt/fiscal-tocmix
./ops/deploy-vps.sh
```

Ou manualmente:

```bash
git pull --ff-only
docker compose up -d --build
docker compose logs -f --tail=100 fiscal-tocmix
```

---

## Backup do banco SQLite

```bash
cd /opt/fiscal-tocmix
./ops/backup-sqlite.sh
```

O backup será salvo em `./backups/custom-YYYYmmdd-HHMMSS.db`.

## Restore do banco SQLite

```bash
cd /opt/fiscal-tocmix
./ops/restore-sqlite.sh ./backups/custom-YYYYmmdd-HHMMSS.db
```

---

## Railway

Railway também funciona bem porque roda container persistente.

1. Suba o repositório para GitHub.
2. No Railway, crie projeto a partir do repositório.
3. Configure as variáveis:

```env
DATABASE_URL=file:/app/db/custom.db
PORT=3000
```

4. Gere um domínio em **Settings → Networking**.

Observação: confirme se o plano/serviço mantém volume persistente para SQLite. Sem persistência, prefira Postgres externo.

---

## Vercel

Vercel é boa para Next.js, mas **não é recomendada com SQLite em arquivo**, porque o filesystem é efêmero em funções serverless.

Para usar Vercel, migre o Prisma para Postgres:

```prisma
datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}
```

Depois use Neon, Supabase ou Railway Postgres e rode:

```bash
npx prisma db push
```

Para este projeto, VPS Docker é a rota mais segura e simples.

---

## Checklist pós-deploy

```bash
curl -i http://127.0.0.1:3000/api/health/live
curl -i http://127.0.0.1:3000/api/health/ready
curl -i http://127.0.0.1:3000/api/health
```

No navegador, valide:

- Dashboard abre sem tela branca.
- Consulta CNPJ funciona.
- Analisador XML carrega.
- Relatórios renderizam.
- Calculadora abre.
- Configurações salvam no navegador.

