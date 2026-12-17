// Cloudflare Worker — faz `curl -fsSL https://get.zorensoftware.com | bash` funcionar.
//   • curl/wget pedindo "/"  → recebe o install.sh (direto do GitHub, branch main)
//   • qualquer outra coisa   → passa para a origem (GitHub Pages) sem alteração
// (Não buscamos o script no *.github.io: com domínio customizado ele redireciona de volta
//  para este Worker e daria loop.)
const SCRIPT_URL = 'https://raw.githubusercontent.com/CeruttiMaicon/zoren-workstation/main/install.sh'

export default {
  async fetch(request) {
    const url = new URL(request.url)
    const ua = (request.headers.get('user-agent') || '').toLowerCase()
    const isCli = ua.startsWith('curl/') || ua.startsWith('wget/')

    if (isCli && url.pathname === '/') {
      const upstream = await fetch(SCRIPT_URL, { cf: { cacheTtl: 300 } })
      return new Response(upstream.body, {
        status: upstream.status,
        headers: { 'content-type': 'text/x-shellscript; charset=utf-8', 'cache-control': 'public, max-age=300' },
      })
    }
    return fetch(request)
  },
}
