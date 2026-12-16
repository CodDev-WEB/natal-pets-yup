# Natal Pets Yup

Dois sites estáticos no Cloudflare Workers e um banco no Supabase.

| Pasta | Worker | O que é |
|---|---|---|
| `foto-pet/` | `foto-pet` | Página do cliente: pop-up com o nome do tutor, até 4 fotos, nome do pet em cada uma. |
| `a4/` | `imprimir` | Ferramenta das bolas de Natal (12 discos de 6,3 cm por A4, frente e verso). O passo "Fotos dos clientes" puxa as fotos enviadas e preenche as bolas. |
| `supabase/` | | `schema.sql` (tabela `fotos`, bucket `fotos-pets`, funções da equipe) e `config.json` (URL e chave pública). |

## Montar e publicar

```bash
pip install pillow
python3 a4/build.py         # gera a4/dist/index.html
python3 foto-pet/build.py   # gera foto-pet/dist/index.html
(cd a4 && npx wrangler deploy)
(cd foto-pet && npx wrangler deploy)
```

## Segurança

- O cliente só consegue **enviar**: não lê a tabela nem lista o bucket.
- As fotos ficam num bucket público, com nome aleatório (uuid), para a ferramenta do A4 baixar.
- Ver e marcar fotos exige a chave da equipe, guardada em `privado.config` no banco (não está neste repositório).
