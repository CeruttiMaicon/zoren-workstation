import { defineConfig } from 'vitepress'

// Endereço onde o site e o instalador são publicados: project site do GitHub Pages
// sob o domínio do site pessoal, por isso o `base` é o nome do repositório.
const BASE = '/zoren-workstation/'
const SITE = `https://ceruttimaicon.js.org${BASE}`

export default defineConfig({
  base: BASE,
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
      { text: 'Compatibilidade', items: [{ text: 'O que foi testado', link: '/compatibilidade' }] },
      {
        text: 'Desenvolvimento',
        items: [
          { text: 'Arquitetura', link: '/dev/architecture' },
          { text: 'Criar um módulo', link: '/dev/add-module' },
          { text: 'Testes', link: '/dev/testes' },
        ],
      },
      {
        text: 'Publicação',
        items: [
          { text: 'GitHub Pages', link: '/deploy/github-pages' },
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
    footer: { message: 'Licença MIT', copyright: `Zoren Software · ${SITE.replace('https://', '').replace(/\/$/, '')}` },
    docFooter: { prev: 'Anterior', next: 'Próxima' },
    outline: { label: 'Nesta página' },
    lastUpdated: { text: 'Atualizado em' },
  },
})
