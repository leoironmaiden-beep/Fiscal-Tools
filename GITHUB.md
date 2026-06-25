# 📤 Como Subir o Código para o GitHub

Guia passo a passo — do zero ao repositório público/privado.

---

## Passo 1 — Criar conta no GitHub (se ainda não tem)

1. Acesse https://github.com/signup
2. Preencha: username, email, senha
3. Verifique o email (clique no link que o GitHub envia)
4. Pronto! Você está logado

---

## Passo 2 — Criar um repositório no GitHub

1. Acesse https://github.com/new
2. Preencha:
   - **Repository name:** `fiscal-tocmix` (ou o nome que quiser)
   - **Description:** `Sistema de Análise Fiscal - NF-e, DANFE, CNPJ`
   - **Visibility:** ✅ **Private** (recomendado — só você vê) ou Public
   - **NÃO marque** "Add a README file" (o projeto já tem arquivos)
   - **NÃO marque** "Add .gitignore" (já existe no projeto)
3. Clique em **"Create repository"**
4. O GitHub vai mostrar uma página com comandos — **você só precisa da URL**, que será algo como:
   ```
   https://github.com/SEU-USUARIO/fiscal-tocmix.git
   ```
   Copie essa URL.

---

## Passo 3 — Configurar seu nome e email no Git

No terminal do sandbox (ou no seu computador, se clonou localmente), rode:

```bash
cd /home/z/my-project

# Substitua pelo SEU nome e SEU email do GitHub
git config user.name "Seu Nome"
git config user.email "seu-email@gmail.com"
```

**Importante:** use o mesmo email que cadastrou no GitHub, senão seus commits não aparecem no seu perfil.

---

## Passo 4 — Adicionar o remote e fazer o primeiro push

Ainda no terminal, rode (substitua `SEU-USUARIO`):

```bash
cd /home/z/my-project

# Adiciona o repositório remoto (substitua SEU-USUARIO pelo seu username do GitHub)
git remote add origin https://github.com/SEU-USUARIO/fiscal-tocmix.git

# Adiciona todos os arquivos novos/modificados
git add .

# Cria um commit com mensagem
git commit -m "Fiscal Tocmix - produção: build standalone, Docker, health checks, error boundaries"

# Sobe para o GitHub (branch main)
git push -u origin main
```

---

## Passo 5 — Autenticação (o GitHub vai pedir senha/token)

Quando você rodar `git push`, o GitHub vai pedir suas credenciais. **O GitHub NÃO aceita mais senha** — você precisa de um **Personal Access Token (PAT)**:

### Como criar o Token:

1. No GitHub, clique no seu avatar (canto superior direito) → **Settings**
2. No menu lateral esquerdo, role até o final → **Developer settings**
3. **Personal access tokens** → **Tokens (classic)** → **Generate new token (classic)**
4. Preencha:
   - **Note:** `Fiscal Tocmix deploy` (qualquer descrição)
   - **Expiration:** 90 days (ou o que preferir)
   - **Scopes:** marque ✅ `repo` (controle total de repositórios privados)
5. Clique em **"Generate token"** no final da página
6. **COPIE O TOKEN AGORA** (formato: `ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx`) — você não vai conseguir ver de novo!

### Usar o token no push:

Quando o terminal pedir:
- **Username:** seu username do GitHub
- **Password:** cole o token (não sua senha!)

---

## Passo 6 (Alternativa) — Autenticação via SSH (mais prático)

Se não quer digitar token toda vez, configure SSH:

```bash
# Gera uma chave SSH (substitua pelo seu email)
ssh-keygen -t ed25519 -C "seu-email@gmail.com"
# Pressione Enter em todas as perguntas (deixa vazio a passphrase)

# Mostra a chave pública
cat ~/.ssh/id_ed25519.pub
```

**Copie a saída** (começa com `ssh-ed25519 AAAA...`).

No GitHub:
1. Avatar → **Settings** → **SSH and GPG keys** → **New SSH key**
2. **Title:** `Meu computador`
3. **Key type:** Authentication Key
4. **Key:** cole a chave pública
5. **Add SSH key**

Mude o remote para SSH:
```bash
git remote set-url origin git@github.com:SEU-USUARIO/fiscal-tocmix.git
git push -u origin main
```

Agora não precisa mais de token/senha — push direto.

---

## Passo 7 — Verificar se subiu

1. Acesse `https://github.com/SEU-USUARIO/fiscal-tocmix`
2. Você deve ver todos os arquivos: `src/`, `Dockerfile`, `docker-compose.yml`, `DEPLOY.md`, `package.json`, etc.
3. O README (se criar um) aparece na página inicial do repo

---

## 📋 Resumo dos Comandos (copy-paste)

```bash
# 1. Configure seu nome/email
cd /home/z/my-project
git config user.name "SEU NOME"
git config user.email "seu-email@gmail.com"

# 2. Adicione o remote (substitua SEU-USUARIO)
git remote add origin https://github.com/SEU-USUARIO/fiscal-tocmix.git

# 3. Commit e push
git add .
git commit -m "Fiscal Tocmix - produção"
git push -u origin main
```

---

## 🔄 Atualizações Futuras

Sempre que quiser subir novas alterações:

```bash
cd /home/z/my-project
git add .
git commit -m "descrição do que mudou"
git push
```

---

## 🆘 Troubleshooting

**Erro: "fatal: remote origin already exists"**
```bash
git remote remove origin
git remote add origin https://github.com/SEU-USUARIO/fiscal-tocmix.git
```

**Erro: "Permission denied (publickey)"**
- Você está usando SSH mas a chave não está configurada. Use HTTPS ou configure SSH (Passo 6).

**Erro: "Updates were rejected because the remote contains work..."**
```bash
git pull origin main --allow-unrelated-histories
git push -u origin main
```

**Erro: "Authentication failed"**
- Você está usando senha em vez de token. Gere um PAT (Passo 5).

**Quero mudar de HTTPS para SSH:**
```bash
git remote set-url origin git@github.com:SEU-USUARIO/fiscal-tocmix.git
```

**Quero mudar de SSH para HTTPS:**
```bash
git remote set-url origin https://github.com/SEU-USUARIO/fiscal-tocmix.git
```

**Ver qual remote está configurado:**
```bash
git remote -v
```

---

## ✅ Pronto para Deploy

Depois que o código estiver no GitHub, siga o **`DEPLOY.md`** para hospedar em:
- Railway (mais fácil)
- VPS com Docker (recomendado produção)
- Vercel
- VPS com Node direto

Basta importar o repositório na plataforma escolhida.
