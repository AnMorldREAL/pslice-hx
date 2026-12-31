#!/bin/bash
# Kaynak kodu ve kütüphaneleri hazırlar. Kullanım: kaynak.sh  (çalışma klasöründe "funkin" oluşturur)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
if [ ! -f funkin/project.hxp ]; then
  mkdir -p funkin; cd funkin; git init -q; git remote add origin https://github.com/FunkinCrew/Funkin.git
  git fetch -q --depth 1 origin $FUNKIN; git checkout -q -f FETCH_HEAD
  git submodule update --init --depth 1 assets || git submodule update --init assets
  git submodule update --init --depth 1 art || echo "art alınamadı"
  cd ..
fi
cd funkin
git config --global url."https://github.com/".insteadOf git@github.com:
haxelib --never --global git haxelib https://github.com/FunkinCrew/haxelib.git funkin-patches --skip-dependencies
haxelib --never --global git hmm https://github.com/FunkinCrew/hmm funkin-patches
[ -d .haxelib/lime ] || haxelib --never newrepo
haxelib --global run hmm install -q || true
python3 - <<'P'
import json,os,subprocess
for d in json.load(open('hmm.json'))['dependencies']:
    n=d['name']; f='.haxelib/'+n.replace('.',',').lower(); g='.haxelib/'+n.replace('.',',')
    ok=any(os.path.exists(x+'/.current') for x in (f,g)) and (d['type']!='git' or any(os.path.isdir(x+'/git') and len(os.listdir(x+'/git'))>1 for x in (f,g)))
    if ok: continue
    print('EKSIK',n,flush=True)
    if d['type']=='git': c=['haxelib','--never','git',n,d['url'],d.get('ref') or 'master','--skip-dependencies']+([d['dir']] if d.get('dir') else [])
    else: c=['haxelib','--never','install',n]+([d['version']] if d.get('version') else [])+['--skip-dependencies']
    print(subprocess.run(c,stdin=subprocess.DEVNULL).returncode,flush=True)
P
haxelib --global fixrepo || true
(cd $(haxelib libpath hxcpp)/tools/hxcpp && haxe compile.hxml) 2>&1 | tail -3
(cd $(haxelib libpath hxcpp)/tools/run && haxe compile.hxml) 2>&1 | tail -3 || true
# "art" yoksa kendi basit simgemiz
mkdir -p art/icons/android
for b in 16 32 64; do [ -f art/icons/icon$b.png ] || convert -size ${b}x$b xc:'#2B4C7E' PNG32:art/icons/icon$b.png; done
[ -f art/icons/iconOG.png ] || cp art/icons/icon64.png art/icons/iconOG.png
[ -f art/readme.txt ] || echo "editor" > art/readme.txt
ls art/icons/android
python3 "$HERE/yamala.py" .
