"""Sparrow atlaslarını kırpar, küçültür ve telefonların açabileceği boyuta yeniden paketler."""
import re, math, os
from xml.etree import ElementTree as ET
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
TAG = re.compile(r'(\w+)="([^"]*)"')
SRC = '/home/claude/indie/src/assets/'

def read_xml(path):
    s = open(path, 'rb').read()
    for enc in ('utf-8-sig', 'utf-16', 'latin-1'):
        try: s = s.decode(enc); break
        except Exception: pass
    out = []
    for m in re.finditer(r'<SubTexture\b([^>]*?)/?>', s, re.S):
        d = dict(TAG.findall(m.group(1)))
        f = {k: (d[k] if k in ('name', 'rotated') else float(d[k])) for k in d}
        out.append(f)
    return out

def pack(sizes, W, H, pad=2):
    """basit ufuk çizgisi (skyline) paketleyici; [(w,h)] -> [(x,y)] ya da None"""
    order = sorted(range(len(sizes)), key=lambda i: (-sizes[i][1], -sizes[i][0]))
    sky = [(0, 0, W)]; pos = [None] * len(sizes); used = 0
    for i in order:
        w, h = sizes[i][0] + pad, sizes[i][1] + pad
        best = None
        for k in range(len(sky)):
            x = sky[k][0]
            if x + w > W: break
            y = 0; rem = w; j = k
            while rem > 0:
                y = max(y, sky[j][1]); rem -= sky[j][2]; j += 1
            if y + h <= H and (best is None or (y + h, x) < best[:2]): best = (y + h, x, y, k)
        if best is None: return None
        _, x, y, k = best; pos[i] = (x, y); used = max(used, y + h)
        new = []
        for (sx, sy, sw) in sky:
            if sx + sw <= x or sx >= x + w: new.append((sx, sy, sw)); continue
            if sx < x: new.append((sx, sy, x - sx))
            if sx + sw > x + w: new.append((x + w, sy, sx + sw - x - w))
        new.append((x, y + h, w)); new.sort()
        sky = [new[0]]
        for s in new[1:]:
            if s[1] == sky[-1][1]: sky[-1] = (sky[-1][0], s[1], sky[-1][2] + s[2])
            else: sky.append(s)
    return pos, used

def premul_resize(im, size):
    if im.size == size: return im
    return im.convert('RGBa').resize(size, Image.HAMMING).convert('RGBA')

def save(im, path, limit=(3.8, 20)):
    """Resmi en uygun 256 renge indirir (k-ortalama). Gözle fark edilecek bozulma olursa tam renk bırakır."""
    import numpy as np
    from sklearn.cluster import MiniBatchKMeans
    from scipy.spatial import cKDTree
    a = np.asarray(im.convert('RGBA'), dtype=np.uint8).copy(); h, w = a.shape[:2]
    a[a[..., 3] < 3] = 0
    key = a.reshape(-1, 4).copy().view(np.uint32).ravel()
    u, inv, cnt = np.unique(key, return_inverse=True, return_counts=True)
    c = u.view(np.uint8).reshape(-1, 4).astype(np.float32); al = c[:, 3:4] / 255
    p = np.concatenate([c[:, :3] * al, c[:, 3:4]], axis=1)      # saydamlıkla çarpılmış renk uzayı
    if len(u) > 256:
        rng = np.random.default_rng(1)
        wt = np.sqrt(cnt.astype(np.float64)); n = min(len(u), 40000)
        pick = rng.choice(len(u), n, replace=False, p=wt / wt.sum()) if n < len(u) else np.arange(len(u))
        km = MiniBatchKMeans(255, batch_size=4096, n_init=1, max_iter=40, random_state=1).fit(p[pick], sample_weight=wt[pick])
        cen = np.vstack([np.zeros((1, 4), np.float32), km.cluster_centers_.astype(np.float32)])
        d, lab = cKDTree(cen).query(p, workers=-1)
        err = float((np.abs(p - cen[lab]).max(axis=1) * cnt)[c[:, 3] > 8].sum() / max(1, cnt[c[:, 3] > 8].sum()))
        e = np.abs(p - cen[lab]).max(axis=1); o = np.argsort(e); cs = np.cumsum(cnt[o] * (c[o, 3] > 8)); p99 = float(e[o][np.searchsorted(cs, cs[-1] * .99)])
        LOG.append((round(err, 2), round(p99, 1)))
        if err > limit[0] or p99 > limit[1]:
            Image.fromarray(a, 'RGBA').convert(im.mode).save(path, compress_level=9); return False
    else:
        cen = p; lab = np.arange(len(u))
    ca = np.clip(cen[:, 3], 0, 255); rgb = np.where(ca[:, None] > 0, cen[:, :3] * 255 / np.maximum(ca[:, None], 1e-3), 0)
    pal = np.clip(np.round(rgb), 0, 255).astype(np.uint8); tr = np.round(ca).astype(np.uint8)
    out = Image.fromarray(lab[inv].astype(np.uint8).reshape(h, w), 'P'); out.putpalette(pal.tobytes(), 'RGB')
    out.save(path, compress_level=9, **({} if (tr == 255).all() else dict(transparency=tr.tobytes())))
    return True
LOG = []

def atlas(src, dst, prefixes=None, budget=9.0, maxside=4096, rename=None, factor=None, always_first=True, xml=None):
    """src: assets altındaki yol (uzantısız). dst: çıktı yolu (uzantısız). Küçültme oranını döndürür.
    budget: megapiksel. rename: ad -> yeni ad (None: at)."""
    im = Image.open(SRC + src + '.png').convert('RGBA')
    fr = read_xml(xml or (SRC + src + '.xml'))
    first = fr[0]
    keep = []
    for n, f in enumerate(fr):
        if prefixes is not None and not any(f['name'].startswith(p) for p in prefixes): continue
        nn = rename(f['name']) if rename else f['name']
        if nn is None: continue
        keep.append((nn, f))
    assert keep, src
    uniq = {}; boxes = []
    for nn, f in keep:
        k = (f['x'], f['y'], f['width'], f['height'], f.get('rotated'))
        if k in uniq: continue
        assert f.get('rotated', 'false') != 'true', src
        x, y, w, h = (int(round(v)) for v in k[:4])
        c = im.crop((x, y, x + max(w, 1), y + max(h, 1)))
        bb = c.getchannel('A').point(lambda a: 255 if a > 3 else 0).getbbox() or (0, 0, 1, 1)
        # komşu pikseller taşmasın diye 1 piksel pay
        bb = (max(0, bb[0] - 1), max(0, bb[1] - 1), min(c.size[0], bb[2] + 1), min(c.size[1], bb[3] + 1))
        uniq[k] = len(boxes); boxes.append((c.crop(bb), bb))
    area = sum(b.size[0] * b.size[1] for b, _ in boxes) / 1e6
    f0 = factor or min(1.0, math.sqrt(budget / max(area, .001)))
    f0 = min(1.0, math.floor(f0 * 40) / 40) if not factor else factor
    while True:
        sizes = [(max(1, math.ceil(b.size[0] * f0)), max(1, math.ceil(b.size[1] * f0))) for b, _ in boxes]
        tot = sum((w + 2) * (h + 2) for w, h in sizes); mw = max(w for w, _ in sizes) + 2
        r = None
        for W in (256, 512, 1024, 1536, 2048, 3072, 4096):
            if W > maxside or W < mw or W * W * 1.5 < tot: continue
            r = pack(sizes, W, maxside)
            if r and r[1] <= max(W * 1.4, 300): break
            if r and W >= maxside: break
        if r is None and mw <= maxside: r = pack(sizes, maxside, maxside); W = maxside
        if r: break
        if factor: raise Exception('sığmadı ' + src)
        f0 = round(f0 - 0.025, 4)
    pos, H = r
    out = Image.new('RGBA', (W, (H + 3) // 4 * 4), (0, 0, 0, 0))
    for (b, _), s, p in zip(boxes, sizes, pos): out.paste(premul_resize(b, s), p)
    lines = ['<?xml version="1.0" encoding="utf-8"?>', '<TextureAtlas imagePath="%s.png">' % os.path.basename(dst)]
    for nn, f in keep:
        i = uniq[(f['x'], f['y'], f['width'], f['height'], f.get('rotated'))]
        (b, bb), s, p = boxes[i], sizes[i], pos[i]
        fx = f.get('frameX', 0.0) - bb[0]; fy = f.get('frameY', 0.0) - bb[1]
        fw = f.get('frameWidth', f['width']); fh = f.get('frameHeight', f['height'])
        lines.append('\t<SubTexture name="%s" x="%d" y="%d" width="%d" height="%d" frameX="%d" frameY="%d" frameWidth="%d" frameHeight="%d"/>' % (
            nn.replace('&', '&amp;'), p[0], p[1], s[0], s[1], round(fx * f0), round(fy * f0), max(1, round(fw * f0)), max(1, round(fh * f0))))
    lines.append('</TextureAtlas>')
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    q = save(out, dst + '.png'); open(dst + '.xml', 'w').write('\n'.join(lines))
    k0 = keep[0][1]
    return dict(q=q, f=f0, size=out.size, area=round(area, 1),
                first=(first.get('frameWidth', first['width']), first.get('frameHeight', first['height'])),
                new_first=(max(1, round(k0.get('frameWidth', k0['width']) * f0)), max(1, round(k0.get('frameHeight', k0['height']) * f0))))

def single(src, dst, maxside=4096, factor=None, budget=8.0):
    im = Image.open(SRC + src + '.png').convert('RGBA'); w, h = im.size
    f = factor or min(1.0, maxside / max(w, h), math.sqrt(budget * 1e6 / (w * h)))
    if f < 1: im = premul_resize(im, (round(w * f), round(h * f)))
    if im.getchannel('A').getextrema() == (255, 255): im = im.convert('RGB')
    os.makedirs(os.path.dirname(dst), exist_ok=True); q = save(im, dst + '.png')
    return dict(q=q, f=f, w=w, h=h)
