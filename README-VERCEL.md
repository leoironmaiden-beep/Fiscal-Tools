# Fiscal Tocmix — pacote pronto para Vercel

Este ZIP foi reorganizado para que a raiz do projeto tenha os arquivos esperados pelo Vercel.

Ao enviar para o GitHub, **não envie este ZIP fechado**. Extraia o arquivo e envie o conteúdo da pasta extraída.

A raiz do repositório deve conter diretamente:

- `package.json`
- `next.config.ts`
- `src/app/`
- `src/components/`
- `public/`
- `prisma/`

No Vercel:

- Framework Preset: **Next.js**
- Root Directory: deixe **vazio** se estes arquivos estiverem na raiz do repositório.
- Build Command: `npm run build`
- Install Command: `npm install`

Observação: o script de build foi ajustado para `next build`, que é o padrão esperado pelo Vercel.
