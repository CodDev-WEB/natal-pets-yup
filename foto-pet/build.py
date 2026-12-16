# Monta a página do cliente (dist/index.html) com fontes, logo e o Supabase embutidos.
import base64,json,os
H=os.path.dirname(os.path.abspath(__file__));A4=os.path.join(H,'..','a4')
SB=json.load(open(os.path.join(H,'..','supabase','config.json')))
fc=open(os.path.join(A4,'fonts','embed.css')).read()
logo='data:image/png;base64,'+base64.b64encode(open(os.path.join(A4,'assets','logo.png'),'rb').read()).decode()
t=open(os.path.join(H,'src','cliente.html')).read()
t=t.replace('/*FONTS*/',fc).replace('/*LOGO*/',logo).replace('/*SB_URL*/',SB['url']).replace('/*SB_KEY*/',SB['anon_key'])
os.makedirs(os.path.join(H,'dist'),exist_ok=True);open(os.path.join(H,'dist','index.html'),'w').write(t);print('foto-pet',len(t))
