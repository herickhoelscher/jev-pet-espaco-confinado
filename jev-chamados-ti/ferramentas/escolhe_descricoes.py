#!/usr/bin/env python3
"""Escolhe as descricoes das categorias pelo acerto do XLM-R, a partir dos vetores medidos no PC.

Uso: escolhe_descricoes.py PASTA_VETORES
A pasta tem textos.tsv (fonte, rotulo, texto), textos_u.csv, candidatas.tsv (rotulo, descricao)
e candidatas_u.csv, gerados pelo JEV_VETORES.bat. A regra e a do 02_xlm_classify.mnd: a categoria
do chamado e a da descricao de maior cosseno. A selecao usa so os 108 chamados de treino (messages);
variants e unseen ficam de fora para medir.
"""
import sys
import numpy as np

pasta = sys.argv[1]
textos = [l.rstrip('\n').split('\t') for l in open(f'{pasta}/textos.tsv', encoding='utf-8') if l.strip()]
cands = [l.rstrip('\n').split('\t') for l in open(f'{pasta}/candidatas.tsv', encoding='utf-8') if l.strip()]
T = np.loadtxt(f'{pasta}/textos_u.csv', delimiter=',', ndmin=2)
C = np.loadtxt(f'{pasta}/candidatas_u.csv', delimiter=',', ndmin=2)
assert len(T) == len(textos) and len(C) == len(cands), (len(T), len(textos), len(C), len(cands))
T /= np.linalg.norm(T, axis=1, keepdims=True)
C /= np.linalg.norm(C, axis=1, keepdims=True)
S = T @ C.T                                    # cossenos [textos, candidatas]
rot = sorted({c[0] for c in cands})
crot = np.array([rot.index(c[0]) for c in cands])
verdade = np.array([rot.index(t[1]) for t in textos])
fonte = np.array([t[0] for t in textos])


def prever(sel):
    sel = np.array(sorted(sel))
    return crot[sel][np.argmax(S[:, sel], axis=1)]


def acerto(sel, f):
    m = fonte == f
    return (prever(sel)[m] == verdade[m]).mean()


def relatorio(nome, sel):
    print(f'{nome:<28} treino {acerto(sel, "messages"):6.1%}  variantes {acerto(sel, "variants"):6.1%}  '
          f'ineditos {acerto(sel, "unseen"):6.1%}  ({len(sel)} descricoes)')


atuais = [i for i in range(len(cands)) if i in np.nonzero(crot == crot[i])[0][:3]]   # as de labels.tsv
relatorio('as 3 primeiras de cada', atuais)
relatorio('todas as candidatas', list(range(len(cands))))

# selecao gulosa: comeca com a melhor de cada categoria e acrescenta a que mais ajuda no treino
treino = fonte == 'messages'
sel = []
for r in range(len(rot)):
    idx = np.nonzero(crot == r)[0]
    sel.append(int(max(idx, key=lambda i: S[treino & (verdade == r), i].mean())))
while True:
    base = acerto(sel, 'messages')
    melhor, ganho = None, 0
    for i in range(len(cands)):
        if i in sel or (crot[sel] == crot[i]).sum() >= 6:
            continue
        g = acerto(sel + [i], 'messages') - base
        if g > ganho + 1e-9:
            melhor, ganho = i, g
    if melhor is None:
        break
    sel.append(melhor)
relatorio('selecao gulosa', sel)
print()
for r in rot:
    print(r)
    for i in sel:
        if rot[crot[i]] == r:
            print('  ', cands[i][1])

# matriz de confusao nos ineditos
m = fonte == 'unseen'
p = prever(sel)
print('\nconfusao nos ineditos (linha = verdade, coluna = resposta):', rot)
for a in range(len(rot)):
    print(f'{rot[a]:<10}', [int(((verdade == a) & (p == b) & m).sum()) for b in range(len(rot))])
