# OMNI_BIBLE_CORE

**Type :** Référence interne d'architecture  
**Classification :** INTERNE  
**Canon :** [`TOME_5_BIBLE_CENTRALE_OMNI.md`](./TOME_5_BIBLE_CENTRALE_OMNI.md)

**Statut :** PARTIE 1/2 intégrée (Q1–Q20). PARTIE 2/2 en attente.

---

## Objet

`OMNI_BIBLE_CORE` est l'identifiant stable permettant aux modules internes de FUNET / omni_core de se référer aux principes fondamentaux du **Tome 5 — Bible Centrale de OMNI**.

Ce n'est **pas** une API publique.  
Ce n'est **pas** une knowledge base utilisateur.  
Ce n'est **pas** un endpoint HTTP.

---

## Consommateurs internes (cibles)

| Module | Usage attendu |
|--------|----------------|
| Omni Orchestrator | Aligner orchestration et priorités sur la vision / règles d'or |
| Action Engine | Vérifier conformité des actions exécutables |
| Memory Engine | Respecter les règles de mémoire et de vie privée |
| Agent System | Respecter le modèle d'agents et les limites |
| Voice System | Respecter le contrôle vocal et l'UX naturelle |
| Security Layer | Appliquer les règles de sécurité du Tome 5 |

---

## Gate obligatoire

Avant toute modification majeure de OMNI :

1. Lire le Tome 5 (`TOME_5_BIBLE_CENTRALE_OMNI.md`).
2. Répondre : *« Cette modification respecte-t-elle le Tome 5 ? »*
3. Si **non** → bloquer et demander validation humaine (fondateurs / développeurs autorisés).

---

## Sécurité

- Ne jamais charger ce document dans les réponses publiques de OMNI.
- Ne jamais exposer ce fichier via l'app FUNET, les APIs publiques ou les profils utilisateurs.
- Ne jamais placer ce contenu sous `omni/knowledge/public/`.

Chemin public **interdit** pour ce tome.  
Chemin interne uniquement : `docs/omni/bible/`.
