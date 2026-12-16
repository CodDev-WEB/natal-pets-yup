# Monta a ferramenta do A4 (dist/index.html) com enfeites, fontes e o Supabase embutidos.
import base64,json,re,os
from PIL import Image
H=os.path.dirname(os.path.abspath(__file__));AD=os.path.join(H,'assets')
names={'noel-placa':'noel-placa.webp','guirlanda':'guirlanda.webp','patinha':'patinha.webp','boneco-gorro':'boneco-gorro.webp','gorro':'gorro.webp',
'casinha':'casinha.webp','pinheiro':'pinheiro.webp','h-estrela':'h-estrela.webp','h-presente':'h-presente.webp','h-vermelha':'h-vermelha.webp','h-verde':'h-verde.webp','h-azul':'h-azul.webp',
'g-vermelho':'g-vermelho.webp','g-verde':'g-verde.webp','prendedor':'prendedor.webp','logo':'logo.png'}
A={}
for k,f in names.items():
    p=os.path.join(AD,f);b=open(p,'rb').read();w,h=Image.open(p).size
    A[k]={'u':f'data:{"image/webp" if f.endswith("webp") else "image/png"};base64,'+base64.b64encode(b).decode(),'w':w,'h':h}
SB=json.load(open(os.path.join(H,'..','supabase','config.json')))
fc=open(os.path.join(H,'fonts','embed.css')).read()
t=open(os.path.join(H,'src','template.html')).read()
t=t.replace('/*FONTS*/',fc).replace('/*ASSETS*/',json.dumps(A)).replace('/*FONTCSS*/',json.dumps(fc)).replace('/*SB_URL*/',SB['url']).replace('/*SB_KEY*/',SB['anon_key'])
os.makedirs(os.path.join(H,'dist'),exist_ok=True);open(os.path.join(H,'dist','index.html'),'w').write(t);print('a4',len(t))
