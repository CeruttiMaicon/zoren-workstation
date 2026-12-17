import { defineConfig } from 'vitepress'

// Domínio onde o site/instalador é publicado. Trocar aqui, em docs/public/CNAME
// e em deploy/cloudflare-worker.js (veja docs/deploy/domain.md).
const SITE = 'https://get.zorensoftware.com'

// DOCS_BASE: use '/zoren-workstation/' enquanto o site estiver no endereço do GitHub Pages
// (sem domínio próprio). Com get.zorensoftware.com apontando para o Pages, deixe vazio ('/').
export default defineConfig({
  base: process.env.DOCS_BASE || '/',
  lang: 'pt-BR',
  title: 'Zoren Workstation',
  description: 'Provisione sua workstation Linux com um comando: perfis, módulos, dry-run e logs.',
  cleanUrls: true,
  lastUpdated: true,
  head: [['meta', { name: 'theme-color', content: '#3b82f6' }]],

  themeConfig: {
    nav: [
      { text: 'Guia', link: '/guide/getting-started' },
      { text: 'Módulos', link: '/modules/' },
      { text: 'Desenvolvimento', link: '/dev/architecture' },
      { text: 'Publicação', link: '/deploy/github-pages' },
    ],
    sidebar: [
      {
        text: 'Guia',
        items: [
          { text: 'Começando', link: '/guide/getting-started' },
          { text: 'Perfis', link: '/guide/profiles' },
          { text: 'Dry-run', link: '/guide/dry-run' },
          { text: 'Linha de comando', link: '/guide/cli' },
          { text: 'Solução de problemas', link: '/guide/troubleshooting' },
        ],
      },
      { text: 'Catálogo de módulos', items: [{ text: 'Todos os módulos', link: '/modules/' }] },
      {
        text: 'Desenvolvimento',
        items: [
          { text: 'Arquitetura', link: '/dev/architecture' },
          { text: 'Criar um módulo', link: '/dev/add-module' },
        ],
      },
      {
        text: 'Publicação',
        items: [
          { text: 'GitHub Pages', link: '/deploy/github-pages' },
          { text: 'Domínio e curl', link: '/deploy/domain' },
        ],
      },
      { text: 'Roadmap', link: '/roadmap' },
    ],
    socialLinks: [{ icon: 'github', link: 'https://github.com/CeruttiMaicon/zoren-workstation' }],
    search: { provider: 'local' },
    editLink: {
      pattern: 'https://github.com/CeruttiMaicon/zoren-workstation/edit/main/docs/:path',
      text: 'Editar esta página',
    },
    footer: { message: 'Licença MIT', copyright: `Zoren Software · ${SITE.replace('https://', '')}` },
    docFooter: { prev: 'Anterior', next: 'Próxima' },
    outline: { label: 'Nesta página' },
    lastUpdated: { text: 'Atualizado em' },
  },
})
