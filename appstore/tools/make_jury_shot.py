#!/usr/bin/env python3
"""投票ページのスクショ素材（screenshots-raw/<言語>/jury.png）を作る。Flask と Pillow が必要。

  python3 -B appstore/tools/make_jury_shot.py <このリポジトリの絶対パス> <プロキシのリポジトリの絶対パス> <作業用ディレクトリの絶対パス> [言語 ...]
"""
import re,sys,subprocess,os,datetime as dt
from PIL import Image
root,proxy_dir,out=sys.argv[1:4]
only=sys.argv[4:]  # 言語を並べると、その言語だけ作る
os.environ.setdefault('SECRET_TOKENS','x');sys.path.insert(0,proxy_dir);os.chdir(proxy_dir)
sys.path.insert(0,'tests')
import app as P,jury
P.app.testing=True;P.jury_box=jury.Jury(jury.MemoryStore())
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
for l in ['ja','en','zh-Hans','zh-Hant','ko','es','pt-BR']:
    if only and l not in only:continue
    s=open(f'{root}/myakuari/{l}.lproj/Localizable.strings').read();g=lambda k:re.search(rf'"{k}" = "(.*?)";',s)[1].replace('\\"','"')
    P.jury_box._store.put('sample0001',{'lang':l,'case':g('sample_case'),'defense':g('sample_jd'),'prosecution':g('sample_jp'),'score':62,'yes':5,'maybe':2,'no':1,'expires_at':dt.datetime.now(dt.timezone.utc)+dt.timedelta(days=1)})
    c=P.app.test_client();c.set_cookie('voted','maybe',path='/j/sample0001');r=c.get('/j/sample0001');assert r.status_code==200,r.status
    h=r.get_data(as_text=True).replace('</style>','html{zoom:3}body{padding-top:44px}</style>',1)
    f=f'{out}/{l}-jury.html';open(f,'w').write(h);o=f'{out}/{l}-jury0.png'
    if os.path.exists(o):os.remove(o)
    # Chrome は画像を書き出した後に異常終了することがあるので、終了コードではなく画像で確かめる
    subprocess.run([C,'--headless=new','--hide-scrollbars','--force-device-scale-factor=1','--window-size=1320,2868',f'--screenshot={o}','file://'+f],stderr=subprocess.DEVNULL)
    im=Image.open(o).convert('RGB');assert im.size==(1320,2868),im.size;bar=Image.open(f'{root}/appstore/screenshots-raw/{l}/cases.png').convert('RGB').crop((0,0,1320,170));im.paste(bar,(0,0));im.save(f'{root}/appstore/screenshots-raw/{l}/jury.png')
