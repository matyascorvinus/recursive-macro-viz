# Map docling <!-- page N --> markers (1450, renumbered) to real PDF pages (1477).
import re, json, pypdfium2 as pdfium
PDF='/home/dominus/Macroeconomy/research_docs/Macroeconomic/Recursive_Macroeconomic_Theory_Ljungqvist_Sargent_2018.pdf'
MD='Recursive_Macroeconomic_Theory_Ljungqvist_Sargent_2018.md'
doc=pdfium.PdfDocument(PDF)
norm=lambda s: re.findall(r'[a-z]{4,}', s.lower())
pdfw=[]
for i in range(len(doc)):
    pdfw.append(norm(doc[i].get_textpage().get_text_range()))
pdfsets=[set(zip(w,w[1:],w[2:])) for w in pdfw]
mdpages={};cur=None
for ln in open(MD):
    m=re.match(r'<!-- page (\d+) -->',ln)
    if m: cur=int(m.group(1)); mdpages[cur]=[]; continue
    if cur: mdpages[cur].append(ln)
mapping={};off=0;weak=[]
for k in sorted(mdpages):
    w=norm(''.join(mdpages[k])); sh=set(zip(w,w[1:],w[2:]))
    if len(sh)<5: mapping[k]=k+off; weak.append(k); continue
    best=max(range(max(0,k-1+off-3),min(len(doc),k-1+off+12)), key=lambda j: len(sh & pdfsets[j]))
    score=len(sh & pdfsets[best])/len(sh)
    if score<0.2: weak.append(k); mapping[k]=k+off; continue
    off=best+1-k; mapping[k]=best+1
json.dump(mapping,open('equations/tools/pagemap.json','w'))
print('weak',len(weak),weak[:20])
for k in (1,500,867,1009,1200,1450): print(k,'->',mapping[k])
