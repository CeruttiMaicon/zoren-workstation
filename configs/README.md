# configs/

Arquivos de configuração copiados/linkados pelos módulos. Regra: um módulo
**nunca sobrescreve** um arquivo do usuário que já existe (ou faz backup antes).

| Arquivo | Usado por | Destino |
|---|---|---|
| `zshmap.yml` | `zshmap` | `~/.zshmap.yml` |
| `starship.toml` | `starship` | `~/.config/starship.toml` |
