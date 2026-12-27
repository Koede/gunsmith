# registers every function found in scripts/models/*.gd whose name is a part id
import re,json,glob,os
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ids=set()
for f in glob.glob('content/base/parts/*/*.json'):
    for r in json.load(open(f)): ids.add(r['id'])
out={}
for f in sorted(glob.glob('scripts/models/*.gd')):
    for n in re.findall(r'^static func (\w+)\(d: Draw\)',open(f).read(),re.M):
        if n in ids: out[n]=os.path.basename(f)[:-3]
        else: print('not a part id:',n,f)
s='{\n'+',\n'.join(' %s: %s'%(json.dumps(k),json.dumps(v)) for k,v in out.items())+'\n}\n'
open('content/base/data/models.json','w').write(s); print(len(out),'drawn')
