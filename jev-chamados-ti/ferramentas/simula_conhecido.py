#!/usr/bin/env python3
"""Refaz, em Python, a checagem "texto conhecido" do 01_lookup.mnd sobre as decisoes da avaliacao,
para escolher o limite de cobertura (70% no tutorial) que serve aos chamados do colegio.

Uso: simula_conhecido.py decisions.tsv sentencepiece.bpe.model
Recursos do texto: pares (peca, proxima) em 2048 baldes e pecas isoladas em outros 2048, como no .mnd.
A memoria aprende na ordem das decisoes (coluna recorded:ROTULO).
"""
import sys
from collections import defaultdict

import numpy as np
import sentencepiece as spm

dec = [l.rstrip('\n').split('\t') for l in open(sys.argv[1], encoding='utf-8') if l.strip()]
sp = spm.SentencePieceProcessor(model_file=sys.argv[2])


def ids(texto):
    # ids do Hugging Face (fairseq): <s>=0, </s>=2, pecas com deslocamento 1; ate 64 ids
    return ([0] + [i + 1 for i in sp.encode(texto)] + [2])[:64]


def recursos(texto):
    t = ids(texto)
    b = np.zeros(4096)
    for a, c in zip(t, t[1:] + [0]):
        b[(a * 4099 + c) % 2048] += 1
    for a in t:
        b[(a * 4099) % 2048 + 2048] += 1
    return b


counts = defaultdict(lambda: np.zeros(4096))
limites = [70, 75, 80, 85, 90, 95]
passadas = ['cold'] * 108 + ['warm'] * 108 + ['variants'] * 36 + ['unseen'] * 36
conhecidos = {p: {L: 0 for L in limites} for p in set(passadas)}
coberturas = defaultdict(list)
for k, linha in enumerate(dec[:288]):
    texto = linha[-1]
    rec = next((c.split(':', 1)[1] for c in linha if c.startswith('recorded:')), None)
    b = recursos(texto)
    q = b.sum()
    cov = sorted(((b * (counts[r] > 0)).sum() for r in counts), reverse=True) + [0, 0]
    best, second = cov[0], cov[1]
    p = passadas[k]
    coberturas[p].append(best / q)
    for L in limites:
        if best * 100 >= L * q and (best - second) * 10 >= 2 * q and q >= 3:
            conhecidos[p][L] += 1
    if rec and rec not in ('None', ''):
        counts[rec] += b

print('chamados tratados como conhecidos, por limite de cobertura')
print('passada    ' + ''.join(f'{L:>6}%' for L in limites))
for p in ['cold', 'warm', 'variants', 'unseen']:
    print(f'{p:<10} ' + ''.join(f'{conhecidos[p][L]:>7}' for L in limites))
for p in ['cold', 'variants']:
    c = np.array(coberturas[p])
    print(p, 'cobertura: min %.2f  mediana %.2f  max %.2f' % (c.min(), np.median(c), c.max()))
