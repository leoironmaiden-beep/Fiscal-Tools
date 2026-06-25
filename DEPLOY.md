# 🚀 Guia de Deploy Externo — Fiscal Tocmix

Este guia mostra **4 formas** de hospedar o Fiscal Tocmix em um servidor externo, da mais fácil para a mais avançada.

## Sumário

| Plataforma | Dificuldade | Custo | SSL | Tempo |
|---|---|---|---|---|
| [1. Vercel](#1-vercel--recomendado) | ⭐ Fácil | Grátis | ✅ Auto | 5 min |
| [2. Railway](#2-railway) | ⭐ Fácil | $5/mês | ✅ Auto | 5 min |
| [3. VPS com Docker](#3-vps-com-docker--recomendado-para-produção) | ⭐⭐ Médio | $5-10/mês | Manual | 15 min |
| [4. VPS com Node direto](#4-vps-com-node-direto) | ⭐⭐⭐ Avançado | $5-10/mês | Manual | 20 min |

---

## Pré-requisitos (comum a todas)

1. **Suba o código para o GitHub** (ou GitLab):
   ```bash
   cd /home/z/my-project
   git init
   git add .
   git commit -m "Fiscal Tocmix - produção"
   git remote add origin https://github.com/SEU-USUARIO/fiscal-tocmix.git
   git push -u origin main
   ```

2. **Arquivos já incluídos no projeto:**
   - ✅ `Dockerfile` — build multi-stage pronto
   - ✅ `docker-compose.yml` — orquestração para VPS
   - ✅ `.env.example` — template de variáveis
   - ✅ `.dockerignore` — otimização do build
   - ✅ `next.config.ts` com `output: "standalone"`

---

## 1. Vercel (⭐ RECOMENDADO)

A Vercel é a criadora do Next.js — deploy mais simples e otimizado.

### Passo a passo:

1. **Acesse** https://vercel.com e faça login com GitHub
2. **New Project** → Importe o repositório `fiscal-tocmix`
3. **Configure o projeto:**
   - Framework Preset: **Next.js** (auto-detectado)
   - Build Command: `npx prisma generate && next build`
   - Output Directory: `.next` (auto)
   - Install Command: `npm install`
4. **Environment Variables** (clique em "Add"):
   - `DATABASE_URL` = `file:/tmp/custom.db` *(Vercel é serverless, SQLite não persiste — veja nota abaixo)*
5. **Deploy** → clique em "Deploy"
6. Aguarde 2-3 min → URL: `https://fiscal-tocmix-xxx.vercel.app`

### ⚠️ Limitação da Vercel (SQLite não persiste)

A Vercel é serverless (cada request roda em uma função efêmera). **SQLite em arquivo não persiste** entre requests. Para produção na Vercel, você precisa migrar para um DB externo:

**Opção A — Postgres gratuito (Neon):**
1. Crie conta em https://neon.tech (grátis, 10GB)
2. Crie um projeto → copie a connection string
3. Troque no `prisma/schema.prisma`:
   ```prisma
   datasource db {
     provider = "postgresql"  // era "sqlite"
     url      = env("DATABASE_URL")
   }
   ```
4. Na Vercel, set `DATABASE_URL` = `postgresql://...` do Neon
5. Rode `npx prisma db push` localmente para criar as tabelas
6. Faça redeploy

**Opção B — Use Railway (abaixo) que tem Postgres embutido e é mais simples.**

---

## 2. Railway

O Railway é como a Vercel mas roda um container persistente (não serverless), então **SQLite funciona normalmente**.

### Passo a passo:

1. **Acesse** https://railway.app e faça login com GitHub
2. **New Project** → **Deploy from GitHub repo** → selecione `fiscal-tocmix`
3. Railway detecta o `Dockerfile` automaticamente
4. **Settings → Variables:**
   - `DATABASE_URL` = `file:/app/db/custom.db`
   - (opcional) `CNPJA_API_KEY` = sua chave
5. **Settings → Networking:**
   - Generate Domain → `https://fiscal-tocmix-production.up.railway.app`
6. **Deploy** → clique em "Deploy"
7. Aguarde 3-5 min (build + push da imagem)

**Custo:** $5 de crédito grátis no primeiro mês, depois ~$5/mês para uso pequeno.

---

## 3. VPS com Docker (⭐ RECOMENDADO PARA PRODUÇÃO)

Para qualquer VPS (DigitalOcean, Hetzner, Linode, Contabo, AWS EC2, etc).

### Passo a passo:

1. **Alugue um VPS** (recomendações):
   - Hetzner Cloud: €4/mês (CX11, 2GB RAM) — https://hetzner.cloud
   - DigitalOcean Droplet: $6/mês (1GB RAM) — https://digitalocean.com
   - Contabo VPS: €4/mês (8GB RAM) — https://contabo.com

2. **Configure o VPS** (SSH como root):
   ```bash
   ssh root@SEU-VPS-IP

   # Instala Docker
   curl -fsSL https://get.docker.com | sh
   systemctl enable --now docker

   # Instala git
   apt update && apt install -y git

   # Clona o projeto
   cd /opt
   git clone https://github.com/SEU-USUARIO/fiscal-tocmix.git
   cd fiscal-tocmix

   # Copia .env
   cp .env.example .env
   nano .env  # ajuste se necessário

   # Build e start
   docker compose up -d --build

   # Verifica
   docker compose ps
   docker compose logs -f
   ```

3. **Acesse:** `http://SEU-VPS-IP:3000`

4. **SSL/HTTPS com domínio próprio (opcional):**
   ```bash
   # Instala Caddy (proxy reverso com SSL automático)
   apt install -y caddy

   # Edita /etc/caddy/Caddyfile
   cat > /etc/caddy/Caddyfile << 'EOF'
   seu-dominio.com {
     reverse_proxy localhost:3000
   }
   EOF

   systemctl restart caddy
   ```

   Aponte seu domínio (DNS A record) para o IP do VPS. SSL é gerado automaticamente via Let's Encrypt.

5. **Comandos úteis:**
   ```bash
   docker compose logs -f        # ver logs
   docker compose restart        # reiniciar
   docker compose pull && docker compose up -d  # atualizar após git pull
   docker compose down            # parar
   ```

---

## 4. VPS com Node direto

Se não quiser usar Docker, pode rodar Node direto no VPS.

### Passo a passo:

1. **No VPS:**
   ```bash
   ssh root@SEU-VPS-IP

   # Instala Node 22
   curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
   apt install -y nodejs git nginx

   # Cria usuário não-root
   adduser --disabled-password --gecos "" fiscal
   usermod -aG sudo fiscal

   # Clona como fiscal
   su - fiscal
   cd /home/fiscal
   git clone https://github.com/SEU-USUARIO/fiscal-tocmix.git
   cd fiscal-tocmix

   # Instala e builda
   npm ci
   npx prisma generate
   npx prisma db push
   npm run build
   cp -r .next/static .next/standalone/.next/
   cp -r public .next/standalone/

   # Testa
   NODE_ENV=production node .next/standalone/server.js
   # Ctrl+C para parar
   ```

2. **PM2 para manter rodando (como serviço):**
   ```bash
   exit  # volta para root
   npm install -g pm2

   su - fiscal
   cd /home/fiscal/fiscal-tocmix
   pm2 start "node .next/standalone/server.js" --name fiscal-tocmix
   pm2 save
   pm2 startup  # segue as instruções exibidas
   ```

3. **Nginx como proxy reverso:**
   ```bash
   cat > /etc/nginx/sites-available/fiscal-tocmix << 'EOF'
   server {
       listen 80;
       server_name seu-dominio.com;  # ou IP

       location / {
           proxy_pass http://localhost:3000;
           proxy_http_version 1.1;
           proxy_set_header Upgrade $http_upgrade;
           proxy_set_header Connection 'upgrade';
           proxy_set_header Host $host;
           proxy_set_header X-Real-IP $remote_addr;
           proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
           proxy_set_header X-Forwarded-Proto $scheme;
           proxy_cache_bypass $http_upgrade;
       }
   }
   EOF

   ln -s /etc/nginx/sites-available/fiscal-tocmix /etc/nginx/sites-enabled/
   nginx -t && systemctl restart nginx
   ```

4. **SSL com Certbot:**
   ```bash
   apt install -y certbot python3-certbot-nginx
   certbot --nginx -d seu-dominio.com
   ```

---

## 📊 Comparação Final

| Critério | Vercel | Railway | VPS Docker | VPS Node |
|---|---|---|---|---|
| Setup time | 5 min | 5 min | 15 min | 20 min |
| SQLite persiste | ❌ | ✅ | ✅ | ✅ |
| Custom domain | ✅ Grátis | ✅ Grátis | Manual | Manual |
| SSL automático | ✅ | ✅ | Com Caddy | Com Certbot |
| Controle total | ❌ | ❌ | ✅ | ✅ |
| Custo real | $0 (pequeno) | $5/mês | €4-6/mês | €4-6/mês |
| Escala | ✅ Auto | Manual | Manual | Manual |
| Logs/monitoring | ✅ Dashboard | ✅ Dashboard | `docker logs` | `pm2 logs` |

---

## ✅ Recomendação

- **Para teste rápido e gratuito:** Vercel (mas SQLite não persiste)
- **Para produção simples sem dor de cabeça:** Railway ($5/mês, SQLite funciona)
- **Para produção com controle total:** VPS Hetzner + Docker (€4/mês, 2GB RAM)

## 🔍 Health Checks (já implementados)

Após o deploy, valide com:
```bash
curl https://SEU-DOMINIO/api/health/live   # → 200 {"status":"alive"}
curl https://SEU-DOMINIO/api/health/ready  # → 200 {"status":"ready","db":true}
curl https://SEU-DOMINIO/api/health        # → 200 {"status":"healthy",...}
```

## 🆘 Troubleshooting

**Build falha no deploy externo:**
- Verifique se `next.config.ts` tem `output: "standalone"` ✅ (já tem)
- Verifique se `prisma generate` roda antes do `next build` ✅ (Dockerfile faz isso)

**Erro "Cannot find module @prisma/client":**
- Rode `npx prisma generate` antes do build
- No Docker, isso já está no stage 1

**DB não cria tabelas:**
- Rode `npx prisma db push` após o primeiro deploy
- No Docker, o volume persiste; em serverless (Vercel), precisa migrar para Postgres

**Porta já em uso:**
- Docker: mude no `docker-compose.yml` (`ports: - "80:3000"`)
- Node direto: `PORT=80 node server.js` (precisa de sudo/root)

---

## 📞 Suporte

Todos os arquivos de deploy estão prontos no projeto:
- `Dockerfile` — build multi-stage
- `docker-compose.yml` — orquestração
- `.env.example` — variáveis
- `.dockerignore` — otimização
- `next.config.ts` — `output: "standalone"` já configurado

Basta escolher uma plataforma e seguir os passos. **Railway é o mais fácil para começar** (funciona em 5 min, SQLite persiste, SSL automático).
