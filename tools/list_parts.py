import json,glob,sys
sh=json.load(open('content/base/data/shared_models.json'))
try: md=json.load(open('content/base/data/models.json'))
except: md={}
sel=sys.argv[1:]
for f in sorted(glob.glob('content/base/parts/*/*.json')):
    if not any(s in f for s in sel): continue
    print('##',f[19:])
    for r in json.load(open(f)):
        k='D' if 'asset' in r else ('S' if r['id'] in sh else ('M' if r['id'] in md else ' '))
        ft=r.get('fits',{})
        a=r.get('ammo',{})
        mods=[m for m in r.get('modifiers',[]) if m['stat']=='magazine_size']
        print(k,r['id'],'|',r['name'],'|',r.get('desc'),'|',r.get('special'),'|',ft.get('type'),ft.get('standard'),'+'.join(ft.get('also_fits',[])),'|',
          ' '.join(t for t in r['tags'] if not t.startswith('mode')),'|',' '.join(o['id']+('#%d'%o['capacity'] if o.get('capacity',1)>1 else '')+('*' if o['rule']=='required' else '')+':'+o['standard'] for o in r.get('offers',[])),'|',a.get('length_mm',''),a.get('bore',''),a.get('accepts',''),a.get('accepts_families',''),mods and mods[0]['value'] or '')
