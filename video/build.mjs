// Monta o gerador de cartão e vídeo (dist/index.html): põe o Supabase, minifica e embaralha o JS,
// do mesmo jeito que a versão publicada antes. `node build.mjs --sem-embaralhar` deixa o JS legível.
import {readFileSync,writeFileSync,mkdirSync} from 'node:fs';
import {dirname,join} from 'node:path';
import {fileURLToPath} from 'node:url';
import {minify} from 'html-minifier-terser';
import JO from 'javascript-obfuscator';
const H=dirname(fileURLToPath(import.meta.url));
const SB=JSON.parse(readFileSync(join(H,'..','supabase','config.json'),'utf8'));
let t=readFileSync(join(H,'src','template.html'),'utf8').replace('/*SB_URL*/',SB.url).replace('/*SB_KEY*/',SB.anon_key);
const raw=process.argv.includes('--sem-embaralhar');
if(!raw)t=t.replace(/<script>([\s\S]*?)<\/script>/g,(m,js)=>'<script>'+JO.obfuscate(js,{compact:true,stringArray:true,stringArrayThreshold:.75,identifierNamesGenerator:'hexadecimal',renameGlobals:false}).getObfuscatedCode().replace(/<\/script/gi,'<\\/script')+'</script>');
t=await minify(t,{collapseWhitespace:true,removeComments:true,minifyCSS:true,minifyJS:raw});
mkdirSync(join(H,'dist'),{recursive:true});writeFileSync(join(H,'dist','index.html'),t);console.log('video',t.length);
