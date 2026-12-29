#!/usr/bin/env python3
"""Gera ui/battle_screen/efeitos/golpes_visuais.json (frente BATALHA-UI, 08/nov/2026).

Cada golpe de data/pokemon/golpes.json recebe uma família visual pelo nome
(listas FAMILIAS_POR_GOLPE). Quem não está em nenhuma lista cai na família do
par (tipo, categoria) em PADRAO_POR_TIPO — e o resultado sai explícito no JSON
(golpe -> família), que é o que o jogo lê. Rodar de novo quando golpes.json
ganhar golpes:  python3 ui/battle_screen/efeitos/gerar_golpes_visuais.py  (em game/)
"""

import json
import os

AQUI = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(AQUI, "..", "..", ".."))

# corpo: movimento do atacante (procedural, por cima da animação do modelo)
# anim: animação do modelo (CorpoPokemon: ataque_fisico -> "physical", ataque_especial -> "special")
# efeito: forma do efeito até o alvo; forma: peça usada; impacto/reacao: no alvo
# duracao_s: tempo total; impacto_em: fração da duração em que o golpe acerta
# som: timbre sintetizado (Sintetizador) tocado no impacto
FAMILIAS = {
    "chamas_em_jato": {
        "descricao": "Chamas saem da boca em jato até o alvo; impacto de fogo.",
        "corpo": "sopro", "anim": "ataque_especial", "efeito": "jato", "origem": "boca",
        "forma": "chama", "impacto": "fogo", "reacao": "tremer", "duracao_s": 1.3,
        "impacto_em": 0.55, "som": "chiado",
    },
    "brasas": {
        "descricao": "Brasinhas lançadas em arco que estouram no alvo.",
        "corpo": "lancar", "anim": "ataque_especial", "efeito": "projetil", "origem": "boca",
        "forma": "chama", "quantidade": 3, "impacto": "fogo", "reacao": "tremer",
        "duracao_s": 1.0, "impacto_em": 0.6, "som": "estalo",
    },
    "explosao_de_fogo": {
        "descricao": "Bola de fogo grande que explode em labaredas no alvo.",
        "corpo": "lancar", "anim": "ataque_especial", "efeito": "projetil", "origem": "boca",
        "forma": "esfera_grande", "quantidade": 1, "impacto": "explosao", "reacao": "recuo",
        "duracao_s": 1.4, "impacto_em": 0.6, "som": "estrondo",
    },
    "corpo_em_chamas": {
        "descricao": "O corpo se cobre de energia do tipo e avança contra o alvo.",
        "corpo": "investida", "anim": "ataque_fisico", "efeito": "aura_rastro", "origem": "corpo",
        "forma": "chama", "impacto": "explosao", "reacao": "recuo", "duracao_s": 1.1,
        "impacto_em": 0.45, "som": "pancada",
    },
    "soco_elemental": {
        "descricao": "Soco rápido com o punho brilhando na cor do tipo.",
        "corpo": "soco", "anim": "ataque_fisico", "efeito": "contato", "origem": "frente",
        "forma": "faisca", "impacto": "estrela", "reacao": "recuo", "duracao_s": 0.9,
        "impacto_em": 0.45, "som": "pancada",
    },
    "presas": {
        "descricao": "Avança e morde; presas se fecham no alvo.",
        "corpo": "mordida", "anim": "ataque_fisico", "efeito": "presas", "origem": "frente",
        "forma": "presa", "impacto": "estrela", "reacao": "tremer", "duracao_s": 0.9,
        "impacto_em": 0.5, "som": "estalo",
    },
    "projetil_de_agua": {
        "descricao": "Esguicho/bolhas de água que viajam até o alvo e espirram.",
        "corpo": "sopro", "anim": "ataque_especial", "efeito": "projetil", "origem": "boca",
        "forma": "gota", "quantidade": 5, "impacto": "respingo", "reacao": "tremer",
        "duracao_s": 1.1, "impacto_em": 0.6, "som": "bolha",
    },
    "jato_de_agua": {
        "descricao": "Jato forte e contínuo de água saindo da boca.",
        "corpo": "sopro", "anim": "ataque_especial", "efeito": "jato", "origem": "boca",
        "forma": "gota", "impacto": "respingo", "reacao": "recuo", "duracao_s": 1.3,
        "impacto_em": 0.55, "som": "chiado",
    },
    "onda_gigante": {
        "descricao": "Uma parede de onda varre o campo e cobre o alvo.",
        "corpo": "abrir", "anim": "ataque_especial", "efeito": "parede", "origem": "chao",
        "forma": "gota", "impacto": "respingo", "reacao": "recuo", "duracao_s": 1.5,
        "impacto_em": 0.65, "som": "chiado",
    },
    "raio_eletrico": {
        "descricao": "Raio em zigue-zague do atacante até o alvo; faíscas.",
        "corpo": "lancar", "anim": "ataque_especial", "efeito": "relampago", "origem": "corpo",
        "forma": "faisca", "impacto": "faiscas", "reacao": "tremer", "duracao_s": 1.0,
        "impacto_em": 0.45, "som": "zap",
    },
    "trovao_do_ceu": {
        "descricao": "Raio cai do céu sobre o alvo.",
        "corpo": "abrir", "anim": "ataque_especial", "efeito": "relampago_do_ceu",
        "origem": "ceu", "forma": "faisca", "impacto": "faiscas", "reacao": "tremer",
        "duracao_s": 1.2, "impacto_em": 0.55, "som": "estrondo",
    },
    "raio_de_energia": {
        "descricao": "Feixe contínuo de energia na cor do tipo, da boca ao alvo.",
        "corpo": "lancar", "anim": "ataque_especial", "efeito": "raio", "origem": "boca",
        "forma": "feixe", "impacto": "explosao", "reacao": "recuo", "duracao_s": 1.3,
        "impacto_em": 0.5, "som": "zumbido",
    },
    "esfera_de_energia": {
        "descricao": "Esfera de energia carregada na frente do corpo e lançada.",
        "corpo": "lancar", "anim": "ataque_especial", "efeito": "esfera", "origem": "frente",
        "forma": "esfera_grande", "quantidade": 1, "impacto": "explosao", "reacao": "recuo",
        "duracao_s": 1.3, "impacto_em": 0.65, "som": "zumbido",
    },
    "onda_psiquica": {
        "descricao": "Anéis de energia mental pulsam da cabeça até o alvo, que flutua e treme.",
        "corpo": "concentrar", "anim": "ataque_especial", "efeito": "onda", "origem": "cabeca",
        "forma": "anel", "impacto": "pulso", "reacao": "flutuar", "duracao_s": 1.3,
        "impacto_em": 0.6, "som": "zumbido",
    },
    "onda_sonora": {
        "descricao": "Ondas de som em anéis saem da boca; o alvo vibra.",
        "corpo": "canto", "anim": "ataque_especial", "efeito": "onda", "origem": "boca",
        "forma": "anel", "impacto": "pulso", "reacao": "tremer", "duracao_s": 1.1,
        "impacto_em": 0.55, "som": "grito",
    },
    "vento_cortante": {
        "descricao": "Lâminas/rajadas de vento em espiral cruzam o campo.",
        "corpo": "abrir", "anim": "ataque_especial", "efeito": "redemoinho", "origem": "frente",
        "forma": "lamina", "quantidade": 4, "impacto": "corte", "reacao": "recuo",
        "duracao_s": 1.1, "impacto_em": 0.6, "som": "vento",
    },
    "folhas_cortantes": {
        "descricao": "Folhas/pétalas giratórias lançadas contra o alvo.",
        "corpo": "lancar", "anim": "ataque_especial", "efeito": "projetil", "origem": "frente",
        "forma": "folha", "quantidade": 6, "impacto": "corte", "reacao": "tremer",
        "duracao_s": 1.1, "impacto_em": 0.6, "som": "vento",
    },
    "po_esporos": {
        "descricao": "Nuvem de pó/esporos sacudida do corpo flutua até o alvo.",
        "corpo": "sacudir", "anim": "ataque_especial", "efeito": "nuvem", "origem": "corpo",
        "forma": "po", "impacto": "nuvem", "reacao": "cambalear", "duracao_s": 1.4,
        "impacto_em": 0.7, "som": "sopro",
    },
    "drenagem": {
        "descricao": "Golpe que acerta e puxa bolinhas de energia do alvo de volta ao atacante.",
        "corpo": "concentrar", "anim": "ataque_especial", "efeito": "drenar", "origem": "alvo",
        "forma": "esfera", "impacto": "pulso", "reacao": "tremer", "duracao_s": 1.4,
        "impacto_em": 0.3, "som": "bolha",
    },
    "chuva_de_pedras": {
        "descricao": "Pedras caem do alto sobre o alvo.",
        "corpo": "abrir", "anim": "ataque_fisico", "efeito": "do_ceu", "origem": "ceu",
        "forma": "pedra", "quantidade": 5, "impacto": "poeira", "reacao": "tremer",
        "duracao_s": 1.3, "impacto_em": 0.6, "som": "pancada",
    },
    "arremesso_de_pedra": {
        "descricao": "Arremessa uma pedra/rocha em arco contra o alvo.",
        "corpo": "lancar", "anim": "ataque_fisico", "efeito": "projetil_arco", "origem": "frente",
        "forma": "pedra", "quantidade": 1, "impacto": "poeira", "reacao": "recuo",
        "duracao_s": 1.1, "impacto_em": 0.65, "som": "pancada",
    },
    "tremor_de_terra": {
        "descricao": "Pisa forte; ondas no chão chegam ao alvo e o campo treme.",
        "corpo": "pisotear", "anim": "ataque_fisico", "efeito": "tremor", "origem": "chao",
        "forma": "pedra", "impacto": "poeira", "reacao": "salto", "duracao_s": 1.4,
        "impacto_em": 0.55, "som": "estrondo",
    },
    "lama_e_areia": {
        "descricao": "Bolotas de lama/areia atiradas no alvo.",
        "corpo": "lancar", "anim": "ataque_especial", "efeito": "projetil", "origem": "frente",
        "forma": "po", "quantidade": 4, "impacto": "poeira", "reacao": "cambalear",
        "duracao_s": 1.0, "impacto_em": 0.6, "som": "sopro",
    },
    "cristais_de_gelo": {
        "descricao": "Estacas de gelo afiadas voam até o alvo e se quebram.",
        "corpo": "lancar", "anim": "ataque_especial", "efeito": "projetil", "origem": "frente",
        "forma": "cristal", "quantidade": 3, "impacto": "cristais", "reacao": "tremer",
        "duracao_s": 1.0, "impacto_em": 0.6, "som": "estalo",
    },
    "nevasca": {
        "descricao": "Vento gelado com flocos atravessa o campo e congela o alvo.",
        "corpo": "sopro", "anim": "ataque_especial", "efeito": "jato", "origem": "boca",
        "forma": "cristal", "impacto": "cristais", "reacao": "tremer", "duracao_s": 1.4,
        "impacto_em": 0.6, "som": "vento",
    },
    "investida": {
        "descricao": "Corre e se joga com o corpo inteiro contra o alvo, que recua.",
        "corpo": "investida", "anim": "ataque_fisico", "efeito": "contato", "origem": "corpo",
        "forma": "faisca", "impacto": "estrela", "reacao": "recuo", "duracao_s": 0.9,
        "impacto_em": 0.45, "som": "pancada",
    },
    "cabecada": {
        "descricao": "Abaixa a cabeça, avança e bate de cabeça; colisão e o alvo recua.",
        "corpo": "cabecada", "anim": "ataque_fisico", "efeito": "contato", "origem": "cabeca",
        "forma": "faisca", "impacto": "estrela", "reacao": "recuo", "duracao_s": 1.0,
        "impacto_em": 0.5, "som": "pancada",
    },
    "golpe_de_cauda": {
        "descricao": "Gira o corpo e acerta com a cauda.",
        "corpo": "giro_cauda", "anim": "ataque_fisico", "efeito": "contato", "origem": "cauda",
        "forma": "faisca", "impacto": "estrela", "reacao": "recuo", "duracao_s": 1.0,
        "impacto_em": 0.55, "som": "pancada",
    },
    "cauda_metalica": {
        "descricao": "A cauda ganha brilho metálico, o corpo gira e a cauda acerta com impacto de metal.",
        "corpo": "giro_cauda", "anim": "ataque_fisico", "efeito": "aura_rastro", "origem": "cauda",
        "forma": "faisca", "brilho": "metal", "impacto": "metal", "reacao": "recuo",
        "duracao_s": 1.15, "impacto_em": 0.6, "som": "metal",
    },
    "garras": {
        "descricao": "Salta à frente e risca o alvo com garras/lâminas (marcas de corte).",
        "corpo": "garra", "anim": "ataque_fisico", "efeito": "corte", "origem": "frente",
        "forma": "lamina", "impacto": "corte", "reacao": "tremer", "duracao_s": 0.9,
        "impacto_em": 0.5, "som": "corte",
    },
    "socos": {
        "descricao": "Socos rápidos à frente.",
        "corpo": "soco", "anim": "ataque_fisico", "efeito": "contato", "origem": "frente",
        "forma": "faisca", "impacto": "estrela", "reacao": "recuo", "duracao_s": 0.9,
        "impacto_em": 0.45, "som": "pancada",
    },
    "chutes": {
        "descricao": "Pulo com chute giratório no alvo.",
        "corpo": "chute", "anim": "ataque_fisico", "efeito": "contato", "origem": "frente",
        "forma": "faisca", "impacto": "estrela", "reacao": "recuo", "duracao_s": 1.0,
        "impacto_em": 0.5, "som": "pancada",
    },
    "ataque_aereo": {
        "descricao": "Sobe no ar e mergulha bicando/batendo as asas no alvo.",
        "corpo": "voo", "anim": "ataque_fisico", "efeito": "aura_rastro", "origem": "corpo",
        "forma": "pena", "impacto": "estrela", "reacao": "recuo", "duracao_s": 1.2,
        "impacto_em": 0.6, "som": "vento",
    },
    "ferrao_chifre": {
        "descricao": "Estocada com chifre/ferrão; agulhas voam quando o golpe é múltiplo.",
        "corpo": "investida", "anim": "ataque_fisico", "efeito": "projetil", "origem": "frente",
        "forma": "agulha", "quantidade": 3, "impacto": "estrela", "reacao": "tremer",
        "duracao_s": 1.0, "impacto_em": 0.55, "som": "estalo",
    },
    "chicote_e_amarra": {
        "descricao": "Vinhas/cordas se esticam, chicoteiam ou enrolam o alvo.",
        "corpo": "lancar", "anim": "ataque_fisico", "efeito": "chicote", "origem": "frente",
        "forma": "vinha", "impacto": "corte", "reacao": "tremer", "duracao_s": 1.1,
        "impacto_em": 0.55, "som": "corte",
    },
    "giro_rolante": {
        "descricao": "Gira como pião/bola e rola até o alvo.",
        "corpo": "giro", "anim": "ataque_fisico", "efeito": "aura_rastro", "origem": "corpo",
        "forma": "faisca", "impacto": "estrela", "reacao": "recuo", "duracao_s": 1.1,
        "impacto_em": 0.5, "som": "pancada",
    },
    "salto_esmagador": {
        "descricao": "Pula alto e cai em cima do alvo com o peso todo (martelo/esmagar).",
        "corpo": "salto", "anim": "ataque_fisico", "efeito": "contato", "origem": "corpo",
        "forma": "pedra", "impacto": "poeira", "reacao": "achatar", "duracao_s": 1.2,
        "impacto_em": 0.6, "som": "estrondo",
    },
    "arremesso_de_luta": {
        "descricao": "Agarra, gira e arremessa o alvo no chão.",
        "corpo": "agarrar", "anim": "ataque_fisico", "efeito": "contato", "origem": "frente",
        "forma": "faisca", "impacto": "poeira", "reacao": "arremessado", "duracao_s": 1.3,
        "impacto_em": 0.6, "som": "estrondo",
    },
    "sombra_fantasma": {
        "descricao": "Sombra escura sobe do chão sob o alvo e o envolve.",
        "corpo": "sumir", "anim": "ataque_especial", "efeito": "sombra", "origem": "alvo",
        "forma": "esfera", "impacto": "pulso", "reacao": "tremer", "duracao_s": 1.3,
        "impacto_em": 0.6, "som": "zumbido",
    },
    "lodo_toxico": {
        "descricao": "Bolhas de lodo venenoso arremessadas em arco que espirram no alvo.",
        "corpo": "lancar", "anim": "ataque_especial", "efeito": "projetil_arco", "origem": "boca",
        "forma": "gota", "quantidade": 3, "impacto": "respingo", "reacao": "cambalear",
        "duracao_s": 1.2, "impacto_em": 0.65, "som": "bolha",
    },
    "brilho_de_fada": {
        "descricao": "Brilhos e estrelinhas cintilantes envolvem o alvo.",
        "corpo": "canto", "anim": "ataque_especial", "efeito": "brilhos", "origem": "alvo",
        "forma": "estrela", "impacto": "pulso", "reacao": "tremer", "duracao_s": 1.2,
        "impacto_em": 0.6, "som": "sino",
    },
    "meteoros": {
        "descricao": "Meteoros de energia caem do céu sobre o alvo.",
        "corpo": "abrir", "anim": "ataque_especial", "efeito": "do_ceu", "origem": "ceu",
        "forma": "esfera_grande", "quantidade": 3, "impacto": "explosao", "reacao": "recuo",
        "duracao_s": 1.5, "impacto_em": 0.65, "som": "estrondo",
    },
    "sopro_em_jato": {
        "descricao": "Sopro/hálito colorido sai da boca em jato até o alvo.",
        "corpo": "sopro", "anim": "ataque_especial", "efeito": "jato", "origem": "boca",
        "forma": "esfera", "impacto": "pulso", "reacao": "tremer", "duracao_s": 1.2,
        "impacto_em": 0.55, "som": "sopro",
    },
    "explosao": {
        "descricao": "O próprio corpo brilha e explode, atingindo o alvo.",
        "corpo": "inflar", "anim": "ataque_especial", "efeito": "explosao_propria",
        "origem": "corpo", "forma": "esfera_grande", "impacto": "explosao", "reacao": "recuo",
        "duracao_s": 1.4, "impacto_em": 0.6, "som": "estrondo",
    },
    "ossos": {
        "descricao": "Osso/bastão girando arremessado como bumerangue.",
        "corpo": "lancar", "anim": "ataque_fisico", "efeito": "bumerangue", "origem": "frente",
        "forma": "osso", "quantidade": 1, "impacto": "estrela", "reacao": "recuo",
        "duracao_s": 1.3, "impacto_em": 0.45, "som": "pancada",
    },
    "rajada_de_golpes": {
        "descricao": "Avança e acerta uma sequência de golpes rápidos.",
        "corpo": "rajada", "anim": "ataque_fisico", "efeito": "contato_multiplo", "origem": "frente",
        "forma": "faisca", "impacto": "estrela", "reacao": "tremer", "duracao_s": 1.2,
        "impacto_em": 0.45, "som": "pancada",
    },
    "ataque_sombrio": {
        "descricao": "Some num vulto escuro e golpeia o alvo de surpresa.",
        "corpo": "vulto", "anim": "ataque_fisico", "efeito": "contato", "origem": "frente",
        "forma": "esfera", "impacto": "corte", "reacao": "tremer", "duracao_s": 1.0,
        "impacto_em": 0.55, "som": "corte",
    },
    # --- status ---
    "aumento_de_poder": {
        "descricao": "Aura sobe em volta do corpo, que se estufa (aumento de atributos).",
        "corpo": "concentrar", "anim": "ataque_especial", "efeito": "aura", "origem": "proprio",
        "forma": "faisca", "impacto": "", "reacao": "", "duracao_s": 1.1, "impacto_em": 0.6,
        "som": "sobe",
    },
    "protecao": {
        "descricao": "Barreira/escudo brilhante aparece em volta do corpo.",
        "corpo": "concentrar", "anim": "ataque_especial", "efeito": "barreira", "origem": "proprio",
        "forma": "esfera", "impacto": "", "reacao": "", "duracao_s": 1.1, "impacto_em": 0.5,
        "som": "sino",
    },
    "cura": {
        "descricao": "Luzes verdes sobem em volta do corpo (recupera vida).",
        "corpo": "concentrar", "anim": "ataque_especial", "efeito": "cura", "origem": "proprio",
        "forma": "estrela", "impacto": "", "reacao": "", "duracao_s": 1.2, "impacto_em": 0.6,
        "som": "sino",
    },
    "intimidar": {
        "descricao": "Encara/rosna; anéis curtos chegam ao alvo, que se encolhe.",
        "corpo": "rugido", "anim": "ataque_especial", "efeito": "onda", "origem": "boca",
        "forma": "anel", "impacto": "", "reacao": "encolher", "duracao_s": 1.0,
        "impacto_em": 0.6, "som": "grito",
    },
    "hipnose_confusao": {
        "descricao": "Espirais/corações/notas flutuam até o alvo, que cambaleia.",
        "corpo": "canto", "anim": "ataque_especial", "efeito": "nuvem", "origem": "cabeca",
        "forma": "estrela", "impacto": "", "reacao": "cambalear", "duracao_s": 1.3,
        "impacto_em": 0.7, "som": "sino",
    },
    "clima_e_campo": {
        "descricao": "Muda o clima/terreno: partículas caem por todo o campo.",
        "corpo": "abrir", "anim": "ataque_especial", "efeito": "clima", "origem": "ceu",
        "forma": "po", "impacto": "", "reacao": "", "duracao_s": 1.4, "impacto_em": 0.6,
        "som": "vento",
    },
    "armadilha": {
        "descricao": "Espalha espinhos/teias/pedras no chão do lado do alvo.",
        "corpo": "lancar", "anim": "ataque_especial", "efeito": "projetil_arco", "origem": "frente",
        "forma": "agulha", "quantidade": 4, "impacto": "", "reacao": "", "duracao_s": 1.1,
        "impacto_em": 0.7, "som": "estalo",
    },
    "truque_e_troca": {
        "descricao": "Clarão mágico pisca entre os dois (troca, cópia, truque).",
        "corpo": "concentrar", "anim": "ataque_especial", "efeito": "clarao", "origem": "proprio",
        "forma": "estrela", "impacto": "pulso", "reacao": "", "duracao_s": 1.0,
        "impacto_em": 0.5, "som": "sino",
    },
    "luta_struggle": {
        "descricao": "Sem PP: se debate e se joga contra o alvo.",
        "corpo": "investida", "anim": "ataque_fisico", "efeito": "contato", "origem": "corpo",
        "forma": "faisca", "impacto": "estrela", "reacao": "tremer", "duracao_s": 0.9,
        "impacto_em": 0.45, "som": "pancada",
    },
}

L = str.split
FAMILIAS_POR_GOLPE = {
    "chamas_em_jato": L("flamethrower fire_spin inferno incinerate heat_wave torch_song burning_jealousy blast_burn fiery_wrath magma_storm"),
    "brasas": L("ember flame_burst mystical_fire fiery_dance searing_shot will_o_wisp burn_up fire_pledge"),
    "explosao_de_fogo": L("fire_blast overheat eruption lava_plume blue_flare fusion_flare armor_cannon pyro_ball mind_blown shell_trap"),
    "corpo_em_chamas": L("waterfall liquidation double_shock zing_zap sunsteel_strike flame_charge flame_wheel flare_blitz v_create sacred_fire heat_crash raging_fury temper_flare volt_tackle wild_charge spark bolt_strike fusion_bolt supercell_slam aqua_jet wave_crash dragon_rush head_charge glaive_rush electro_drift aura_wheel collision_course dragon_ascent wildbolt_storm"),
    "soco_elemental": L("fire_punch ice_punch thunder_punch drain_punch shadow_punch plasma_fists jet_punch meteor_mash bullet_punch rage_fist"),
    "presas": L("fire_fang ice_fang thunder_fang poison_fang psychic_fangs bite crunch hyper_fang super_fang jaw_lock fishious_rend bug_bite leech_life bolt_beak"),
    "projetil_de_agua": L("water_gun bubble bubble_beam water_pulse octazooka brine snipe_shot water_shuriken chilling_water sparkling_aria water_pledge"),
    "jato_de_agua": L("hydro_pump hydro_cannon scald steam_eruption hydro_steam water_spout"),
    "onda_gigante": L("surf muddy_water origin_pulse whirlpool thousand_waves sandsear_storm springtide_storm"),
    "raio_eletrico": L("thunderbolt thunder_shock discharge shock_wave charge_beam electroweb parabolic_charge volt_switch overdrive electro_shot thunder_cage nuzzle"),
    "trovao_do_ceu": L("thunder zap_cannon rising_voltage thunderclap bleakwind_storm"),
    "raio_de_energia": L("hyper_beam solar_beam ice_beam aurora_beam flash_cannon psybeam signal_beam steel_beam prismatic_laser photon_geyser moongeist_beam eternabeam dynamax_cannon meteor_beam charge_beam fickle_beam core_enforcer light_of_ruin fleur_cannon tachyon_cutter twin_beam luster_purge oblivion_wing aeroblast chloroblast solar_blade judgment tri_attack techno_blast tera_blast freezing_glare"),
    "esfera_de_energia": L("shadow_ball energy_ball aura_sphere focus_blast electro_ball moonblast mist_ball sludge_bomb weather_ball seed_bomb dark_pulse dragon_pulse power_gem pollen_puff mud_bomb ice_ball egg_bomb magnet_bomb doom_desire stored_power hidden_power syrup_bomb apple_acid terrain_pulse"),
    "onda_psiquica": L("psychic confusion extrasensory psyshock psystrike psywave expanding_force future_sight hyperspace_hole mystical_power psychic_noise eerie_spell psycho_boost lumina_crash synchronoise esper_wing kinesis telekinesis heal_pulse mirror_coat"),
    "onda_sonora": L("hyper_voice bug_buzz boomburst snarl disarming_voice echoed_voice round uproar relic_song chatter clanging_scales sparkling_aria alluring_voice overdrive snore metal_sound screech noble_roar perish_song"),
    "vento_cortante": L("gust air_slash air_cutter twister hurricane razor_wind silver_wind fairy_wind icy_wind leaf_tornado aeroblast whirlwind tailwind defog ominous_wind bleakwind_storm"),
    "folhas_cortantes": L("razor_leaf magical_leaf leaf_storm petal_dance leafage petal_blizzard bullet_seed seed_flare grass_pledge flower_trick"),
    "po_esporos": L("sleep_powder spore stun_spore poison_powder cotton_spore rage_powder powder magic_powder sweet_scent poison_gas smokescreen sand_attack spicy_extract"),
    "drenagem": L("absorb mega_drain giga_drain leech_seed horn_leech draining_kiss dream_eater strength_sap bitter_blade matcha_gotcha pain_split"),
    "chuva_de_pedras": L("rock_slide stone_edge rock_tomb diamond_storm avalanche icicle_crash precipice_blades thousand_arrows salt_cure ceaseless_edge stone_axe"),
    "arremesso_de_pedra": L("rock_throw rock_blast rock_wrecker smack_down ancient_power accelerock mighty_cleave seed_bomb grav_apple"),
    "tremor_de_terra": L("dig earthquake magnitude bulldoze fissure stomping_tantrum earth_power high_horsepower lands_wrath stomp headlong_rush"),
    "lama_e_areia": L("mud_slap mud_shot sand_tomb scorching_sands sandstorm mud_sport"),
    "cristais_de_gelo": L("ice_shard icicle_spear freeze_dry frost_breath glacial_lance ice_burn freeze_shock mountain_gale triple_axel"),
    "nevasca": L("blizzard powder_snow sheer_cold glaciate haze mist"),
    "investida": L("tackle take_down double_edge body_slam giga_impact quick_attack extreme_speed rage thrash outrage last_resort facade return frustration retaliate endeavor reversal flail revenge charge raging_bull false_swipe hold_back covet feint bide chip_away rock_climb take_heart steamroller lunge pounce first_impression collision_course"),
    "cabecada": L("headbutt zen_headbutt iron_head head_smash skull_bash psyshield_bash heart_stamp"),
    "golpe_de_cauda": L("tail_slap dragon_tail aqua_tail poison_tail tail_whip slam skitter_smack"),
    "cauda_metalica": L("iron_tail steel_wing smart_strike"),
    "garras": L("secret_sword scratch slash fury_swipes metal_claw dragon_claw shadow_claw night_slash x_scissor cross_poison crush_claw leaf_blade psycho_cut cut aerial_ace sacred_sword dire_claw aqua_cutter razor_shell fury_cutter false_surrender kowtow_cleave psyblade breaking_swipe dual_chop guillotine spirit_shackle shadow_sneak night_daze"),
    "socos": L("pound mega_punch comet_punch mach_punch dynamic_punch focus_punch sky_uppercut hammer_arm brick_break karate_chop power_up_punch cross_chop force_palm arm_thrust wake_up_slap double_slap dizzy_punch sucker_punch knock_off assurance payback throat_chop wicked_blow surging_strikes upper_hand fake_out smelling_salts"),
    "chutes": L("double_kick mega_kick low_kick high_jump_kick jump_kick blaze_kick rolling_kick triple_kick axe_kick trop_kick thunderous_kick low_sweep aqua_step"),
    "ataque_aereo": L("peck drill_peck wing_attack brave_bird fly sky_attack acrobatics bounce dual_wingbeat pluck beak_blast sky_drop dive phantom_force shadow_force"),
    "ferrao_chifre": L("poison_sting horn_attack fury_attack megahorn pin_missile twineedle poison_jab horn_drill drill_run needle_arm fell_stinger spike_cannon barb_barrage branch_poke dragon_darts attack_order triple_arrows scale_shot icicle_spear population_bomb"),
    "chicote_e_amarra": L("frenzy_plant vine_whip power_whip wrap bind constrict fire_lash snap_trap infestation clamp string_shot spider_web silk_trap octolock jungle_healing grass_knot trailblaze ivy_cudgel drum_beating"),
    "giro_rolante": L("rapid_spin gyro_ball ice_spinner rollout spin_out mortal_spin steel_roller grassy_glide flip_turn u_turn defense_curl"),
    "salto_esmagador": L("wood_hammer crabhammer dragon_hammer ice_hammer gigaton_hammer heavy_slam body_press hard_press double_iron_bash meteor_assault high_horsepower bounce strength crush_grip order_up anchor_shot"),
    "arremesso_de_luta": L("seismic_toss circle_throw vital_throw storm_throw submission sky_drop counter close_combat superpower darkest_lariat brutal_swing rock_smash"),
    "sombra_fantasma": L("night_shade lick astonish hex curse spite shadow_bone poltergeist infernal_parade astral_barrage bitter_malice last_respects spectral_thief nightmare destiny_bond grudge trick_or_treat confuse_ray"),
    "lodo_toxico": L("sludge sludge_wave acid acid_spray gunk_shot clear_smog smog belch venoshock malignant_chain shell_side_arm toxic toxic_spikes toxic_thread venom_drench corrosive_gas gastro_acid acid_armor tar_shot"),
    "brilho_de_fada": L("dazzling_gleam play_rough spirit_break draining_kiss misty_explosion natures_madness strange_steam charm sweet_kiss baby_doll_eyes moonlight decorate floral_healing aromatic_mist flash"),
    "meteoros": L("draco_meteor spacial_rend roar_of_time tera_starstorm make_it_rain revelation_dance swift dragon_energy ruination blood_moon"),
    "sopro_em_jato": L("dragon_breath dragon_rage frost_breath clear_smog sonic_boom spit_up wring_out water_sport"),
    "explosao": L("explosion self_destruct misty_explosion final_gambit memento healing_wish lunar_dance"),
    "ossos": L("bone_club bonemerang bone_rush shadow_bone fling pay_day present"),
    "rajada_de_golpes": L("arm_thrust double_hit beat_up multi_attack fury_attack triple_dive dual_wingbeat triple_kick hyper_drill natural_gift secret_power trump_card barrage power_trip punishment lash_out comeuppance metal_burst feint_attack pursuit thief jaw_lock gear_grind"),
    "ataque_sombrio": L("feint_attack sucker_punch shadow_sneak night_slash foul_play hyperspace_fury pursuit thief spectral_thief"),
    "aumento_de_poder": L("swords_dance bulk_up dragon_dance nasty_plot calm_mind growth work_up howl hone_claws belly_drum shell_smash quiver_dance coil shift_gear agility rock_polish autotomize focus_energy meditate sharpen amnesia cosmic_power iron_defense harden withdraw acid_armor cotton_guard defend_order tail_glow charge geomancy victory_dance no_retreat clangorous_soul dragon_cheer gear_up magnetic_flux stockpile stuff_cheeks fillet_away tidy_up power_trick double_team minimize laser_focus coaching take_heart acupressure growth psych_up lucky_chant"),
    "protecao": L("protect detect reflect light_screen barrier kings_shield spiky_shield baneful_bunker obstruct silk_trap burning_bulwark mat_block quick_guard wide_guard crafty_shield aurora_veil safeguard substitute shed_tail endure magic_coat flower_shield shelter mist"),
    "cura": L("recover roost synthesis rest wish moonlight morning_sun soft_boiled milk_drink slack_off heal_order shore_up life_dew aqua_ring ingrain aromatherapy heal_bell refresh purify floral_healing jungle_healing lunar_blessing revival_blessing swallow teatime"),
    "intimidar": L("growl leer scary_face tail_whip roar fake_tears noble_roar glare mean_look block taunt torment embargo quash disable encore fake_out feather_dance tickle captivate confide eerie_impulse tearful_look parting_shot chilly_reception play_nice"),
    "hipnose_confusao": L("hypnosis sing supersonic confuse_ray yawn lovely_kiss sweet_kiss attract swagger flatter teeter_dance grass_whistle dark_void worry_seed thunder_wave heal_block imprison nightmare"),
    "clima_e_campo": L("sunny_day rain_dance sandstorm hail snowscape electric_terrain grassy_terrain misty_terrain psychic_terrain trick_room gravity magic_room wonder_room ion_deluge haze fairy_lock court_change"),
    "armadilha": L("spikes toxic_spikes stealth_rock sticky_web spider_web rototiller"),
    "truque_e_troca": L("baton_pass teleport transform trick switcheroo metronome mimic sketch copycat me_first mirror_move assist sleep_talk role_play skill_swap entrainment simple_beam soak conversion conversion_2 camouflage reflect_type power_split guard_split guard_swap heart_swap power_swap speed_swap ally_switch topsy_turvy bestow recycle instruct after_you follow_me helping_hand spotlight hold_hands celebrate happy_hour splash snatch magnet_rise electrify lock_on mind_reader foresight odor_sleuth miracle_eye psycho_shift nature_power doodle power_shift magic_powder forests_curse trick_or_treat"),
}

# Família do par (tipo, categoria) para quem não está nas listas (fica explícito no JSON).
PADRAO_FISICO = {
    "fire": "corpo_em_chamas", "water": "corpo_em_chamas", "electric": "corpo_em_chamas",
    "grass": "chicote_e_amarra", "ice": "cristais_de_gelo", "fighting": "socos",
    "poison": "ferrao_chifre", "ground": "tremor_de_terra", "flying": "ataque_aereo",
    "psychic": "cabecada", "bug": "ferrao_chifre", "rock": "arremesso_de_pedra",
    "ghost": "ataque_sombrio", "dragon": "garras", "dark": "ataque_sombrio",
    "steel": "salto_esmagador", "fairy": "brilho_de_fada", "normal": "investida",
}
PADRAO_ESPECIAL = {
    "fire": "chamas_em_jato", "water": "projetil_de_agua", "electric": "raio_eletrico",
    "grass": "folhas_cortantes", "ice": "raio_de_energia", "fighting": "esfera_de_energia",
    "poison": "lodo_toxico", "ground": "lama_e_areia", "flying": "vento_cortante",
    "psychic": "onda_psiquica", "bug": "onda_sonora", "rock": "arremesso_de_pedra",
    "ghost": "sombra_fantasma", "dragon": "sopro_em_jato", "dark": "esfera_de_energia",
    "steel": "raio_de_energia", "fairy": "brilho_de_fada", "normal": "raio_de_energia",
}
PADRAO_STATUS = {"psychic": "truque_e_troca", "normal": "truque_e_troca"}

# Exemplos obrigatórios do dono: não podem ser sobrescritos por outra lista.
FIXOS = {"flamethrower": "chamas_em_jato", "headbutt": "cabecada", "iron_tail": "cauda_metalica"}


def main() -> None:
    golpes = json.load(open(os.path.join(GAME, "data/pokemon/golpes.json"), encoding="utf-8"))
    for familia in FAMILIAS_POR_GOLPE:
        assert familia in FAMILIAS, familia
    por_nome = {}
    for familia, lista in FAMILIAS_POR_GOLPE.items():
        for golpe_id in lista:
            por_nome.setdefault(golpe_id, familia)  # a 1ª lista em que aparece vence
    por_nome.update(FIXOS)
    mapa = {}
    de_padrao = []
    for golpe_id, g in sorted(golpes.items()):
        familia = por_nome.get(golpe_id)
        if familia is None:
            de_padrao.append(golpe_id)
            if g["categoria"] == "fisico":
                familia = PADRAO_FISICO[g["tipo"]]
            elif g["categoria"] == "especial":
                familia = PADRAO_ESPECIAL[g["tipo"]]
            else:
                familia = PADRAO_STATUS.get(g["tipo"], "aumento_de_poder")
        mapa[golpe_id] = familia
    mapa["struggle"] = "luta_struggle"  # BattleService.GOLPE_LUTA (sem PP)
    saida = {
        "versao": 1,
        "nota": "Gerado por gerar_golpes_visuais.py a partir de data/pokemon/golpes.json; "
        "cor = cor do tipo do golpe (TabelaTipos.cor). Ver docs/qa/consolidacao/BATALHA-UI.md.",
        "familias": FAMILIAS,
        "golpes": mapa,
    }
    with open(os.path.join(AQUI, "golpes_visuais.json"), "w", encoding="utf-8") as f:
        json.dump(saida, f, ensure_ascii=False, indent=1, sort_keys=False)
        f.write("\n")
    usadas = sorted(set(mapa.values()))
    print(f"{len(mapa)} golpes, {len(usadas)} famílias usadas de {len(FAMILIAS)}; "
          f"{len(de_padrao)} pelo padrão (tipo, categoria)")
    sem_uso = sorted(set(FAMILIAS) - set(usadas))
    if sem_uso:
        print("famílias sem golpe:", sem_uso)
    desconhecidos = sorted(set(por_nome) - set(golpes) - {"struggle"})
    if desconhecidos:
        print("nomes nas listas que não existem em golpes.json:", desconhecidos)
    print("pelo padrão:", " ".join(de_padrao))


if __name__ == "__main__":
    main()
