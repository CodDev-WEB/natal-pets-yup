// Monta o gerador de cartão e vídeo (dist/index.html): põe o Supabase e minifica HTML, CSS e JS.
// O JS NÃO é embaralhado (ofuscado): código ofuscado faz os detectores automáticos de abuso
// tratarem a página como golpe e o Cloudflare derrubou o worker por isso (denúncia 2a3266d99da88f8e).
import {readFileSync,writeFileSync,mkdirSync} from 'node:fs';
import {dirname,join} from 'node:path';
import {fileURLToPath} from 'node:url';
import {minify} from 'html-minifier-terser';
const H=dirname(fileURLToPath(import.meta.url));
const SB=JSON.parse(readFileSync(join(H,'..','supabase','config.json'),'utf8'));
let t=readFileSync(join(H,'src','template.html'),'utf8').replace('/*SB_URL*/',SB.url).replace('/*SB_KEY*/',SB.anon_key);
t=await minify(t,{collapseWhitespace:true,removeComments:true,minifyCSS:true,minifyJS:true});
mkdirSync(join(H,'dist'),{recursive:true});writeFileSync(join(H,'dist','index.html'),t);console.log('video',t.length);
