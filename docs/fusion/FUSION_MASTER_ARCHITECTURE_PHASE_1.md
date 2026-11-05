# Fusion — Architecture Maître (Phase 1/10)

**Statut :** Analyse & architecture — pas d’implémentation produit.  
**Date :** 2026-09-29  
**Canon lié :** ST-005 (Tome 8), `lib/omni/agents/fusion/README.md`, règle `funet-omni-core-boundary.mdc`  
**Périmètre :** préparer les phases 2–10 sans reconstruire Fusion ni mélanger FUNET / OMNI CORE.

---

## 1. Principes absolus

| Projet | Rôle |
|--------|------|
| **FUNET** | Expérience Fusion : UI, UX, navigation, widgets, états visuels, intégration Home/Flow/Chat/Moi |
| **OMNI CORE** (Python) + **couche OMNI dans FUNET** (`lib/omni/`) | Intelligence : intention, raisonnement, agents, mémoire, orchestration, automatisation |

- Ne jamais traiter les deux repos comme un seul projet.
- Ne pas déplacer l’UX dans omni-core.
- Ne pas recréer un cerveau Fusion dans les widgets Flutter.
- Ne pas dupliquer `FusionEngine` / Memory / Orchestrator / Action Engine.
- Ne pas confondre `omni-core/app/context_fusion_engine` (fusion cognitive de contextes) avec le produit Fusion FUNET.

---

## 2. Architecture FUNET (existant → rôle Fusion)

### Surfaces UI actuelles

| Élément | Chemin | Rôle |
|---------|--------|------|
| Onglet Fusion | `features/root` index 4 → `FusionPage` | Hub |
| Setup | `fusion_setup_page.dart` | Création / préflight (mock) |
| Call | `fusion_call_page.dart` | Salle d’appel (mock média) |
| Summary | `fusion_summary_page.dart` | Fin de session |
| Layout grille | `core/call/funet_call_layout.dart` | Disposition participants |
| Settings | `core/settings/data/fusion_settings_data.dart` | Préférences affichées |
| Vision flags | `core/vision/funet_fusion_vision.dart` | Capacités futures (désactivées) |
| Entrées | Chat (appel 1:1), Home rail, Composer, Invitations | Accès Fusion |

### Ce que FUNET restera responsable (phases 2–10)

Créer / rejoindre / salle / Stage / Breakout / chat Fusion / activités / tableau / documents / Watch Together / paramètres / affichage des résultats OMNI — **uniquement en UI**, branchée sur des contrats.

### Ce qui n’existe pas encore (domaine)

Pas de `FusionSession` domaine partagé, pas de WebRTC, pas de salles/stage persistés — l’état vit dans les widgets + flags `ContextEngine`.

**Décision Phase 1 :** ne pas créer immédiatement de nouveaux modèles. Les phases suivantes pourront extraire un domaine minimal **dans FUNET** (`features/fusion/domain/`) aligné sur `FusionEventInfo` / `FusionParticipant` déjà présents côté agent — sans dupliquer dans Python.

---

## 3. Architecture OMNI (existant → rôle Fusion)

### A. Dans FUNET — intelligence Fusion déjà en place (ST-005)

| Module | Chemin | Rôle |
|--------|--------|------|
| `FusionEngine` | `lib/omni/agents/fusion/fusion_engine.dart` | Intent Fusion + coordination |
| `EventManager` | `event_manager.dart` | Phases événement |
| `ParticipantManager` | `participant_manager.dart` | Présence + permissions |
| `FusionAnalyzer` | `fusion_analyzer.dart` | Résumé post-session |
| `FusionFunetBridge` | (noop par défaut) | Contrat UI : setup / call / summary |
| `AgentOrchestrator` | `lib/omni/agents/orchestrator/` | Route domaine Fusion |
| `OmniActionEngine` | `OPEN_FUSION` | Navigation onglet |
| `ContextEngine` (Dart) | flags `fusionCallActive`, participants | Contexte situationnel voix |
| `MemoryManager` | mémoire globale + permissions | Mémoire consentie |
| `IntelligenceLayer` / Unified Intelligence | point d’entrée dialogue | Pas de second cerveau |

### B. Dans OMNI CORE (Python) — services HTTP utiles, pas un second cerveau Fusion

Réutilisables plus tard comme **persistance / présence / planification** derrière HTTP :

- `PresenceEngine`, `ContactEngine`, `RelationshipEngine`
- `SchedulerEngine`, `NotificationEngine`
- `MemoryEngine`, `ContextEngine` (Python — distinct du ContextEngine Dart)
- `ConversationIntelligenceEngine`, `ConversationManagerEngine`
- `WorkflowEngine` / `AutonomousActionEngine` (métadonnées + `approval_required`)
- STT/TTS agents (shells CRUD — brancher un vrai moteur dans une mission dédiée)

**Non réutilisable comme runtime Fusion :** CRUD « orchestrators » AGI, `conferences` (CV), `context_fusion_engine` (homonyme trompeur).

**Écart client :** `OmniApiClient` attend `/omni/command` et `/omni/assistant` — absents côté Python. Phase ultérieure : les ajouter **ou** conserver le chemin Dart local. Ne pas inventer un troisième chemin.

---

## 4. Frontière FUNET ↔ OMNI

```text
Utilisateur
    ↓
FUNET UI (FusionPage / Setup / Call / Summary / futurs modules)
    ↓
Fusion Interaction Layer (état UI local, gestes, navigation)
    ↓
CONTRAT
  • FusionFunetBridge          (OMNI → ouvrir surfaces FUNET)
  • ContextEngine (Dart)       (FUNET → contexte session pour OMNI)
  • Action Engine OPEN_FUSION  (OMNI → onglet)
  • AgentRequest / AgentResult (Orchestrator → FusionEngine)
  • HTTP omni-core (optionnel) présence / schedule / mémoire
    ↓
OMNI (lib/omni + éventuellement omni-core)
  Intent → Context → Planner / Agents → Action (HITL si sensible)
    ↓
FUNET UI mise à jour (via bridge / setState / navigation)
```

**Règles :**

- OMNI ne manipule jamais les widgets Flutter directement.
- FUNET n’implémente pas le raisonnement Fusion (reste dans `FusionEngine` + couches core).
- HITL (Tome 7) pour actions sensibles (mute forcé, enregistrement, partage large, etc.).

---

## 5. Modèle conceptuel de session (cible, non implémenté ici)

```text
FusionSession (concept)
├── identity
├── participants
├── permissions
├── rooms / stage          ← phases ultérieures
├── media
├── conversation
├── activities
├── collaboration
├── context                ← ContextEngine + extras
├── automation             ← workflows / Action Engine
├── memory                 ← MemoryManager (consentement)
└── recap                  ← FusionAnalyzer (+ UI Summary)
```

Aligner progressivement sur `FusionEventInfo` / `FusionParticipant` existants.  
Ne pas créer de mémoire parallèle dans `features/fusion/`.

---

## 6. Contrats d’intégration (catalogue conceptuel)

Réutiliser d’abord ; n’ajouter une API que si absente.

| Intention | Existant | Phase |
|-----------|----------|-------|
| Ouvrir onglet Fusion | `OPEN_FUSION` / `goFusion` | déjà |
| Ouvrir setup / call / summary | `FusionFunetBridge` (implémenter le live bridge) | 2+ |
| Créer / résumer / lister participants | `FusionEngine` intents | déjà (heuristique) |
| Contexte appel actif | `ContextEngine` fusion flags | déjà |
| invite / mute / stage / rooms / watch / translate / tasks | **à définir** sur Action Engine + FusionEngine — **ne pas** créer 15 APIs d’un coup | 3–10 |
| Persistance invitations / schedule | Messaging invitations + Scheduler HTTP | 4+ |

---

## 7. Agents futurs (carte anti-doublon)

| Agent envisagé | Statut | Équivalent / décision |
|----------------|--------|------------------------|
| Fusion Orchestrator | **Existe** (rôle) | `FusionEngine` + `AgentOrchestrator` — ne pas créer un second |
| Fusion Intent | **Existe** | `FusionEngine.resolveIntent` |
| Fusion Context | **Équivalent** | `ContextEngine` (Dart) + extras session |
| Call Agent | **À créer plus tard** (ou étendre EventManager) | Pas de WebRTC agent dans Python |
| Media Agent | **À créer plus tard** | UI FUNET + éventuel service média ; pas de doublon ACS hors ST-009 |
| Participant Agent | **Existe** (rôle) | `ParticipantManager` |
| Stage Agent | **À créer plus tard** | Aucun équivalent |
| Room Agent | **À créer plus tard** | Aucun équivalent |
| Activity Agent | **À créer plus tard** | Aucun équivalent |
| Collaboration Agent | **Préparé (ST-008)** | Ne pas inventer hors mission ; Planning + Fusion |
| Translation Agent | **Préparé (ST-009)** | Mission dédiée ; pas de double stack Azure |
| Memory Agent | **Équivalent** | `MemoryManager` / MemoryEngine Python |
| Summary Agent | **Existe** (rôle) | `FusionAnalyzer` + UI Summary |
| Automation Agent | **Équivalent partiel** | Action Engine + Workflow/AutonomousAction (HITL) |
| Safety / Permission | **Équivalent partiel** | Trust / ParticipantManager / HITL ; ST-012 préparé |

---

## 8. Automatisation (branchement prévu)

Demandes naturelles (« Crée une Fusion avec Neville », « Résume cette Fusion », …) :

1. Entrée dialogue → `OmniUnifiedIntelligence` / `IntelligenceLayer` (pas un chatbot Fusion séparé).
2. Domaine Fusion → `AgentOrchestrator` → `FusionEngine`.
3. Actions UI → `FusionFunetBridge` + Action Engine.
4. Actions sensibles → Trust → HITL → exécution.
5. Optionnel : schedule / notify via omni-core HTTP.

**Phase 1 :** documenté uniquement — workflows non implémentés.

---

## 9. Contexte, mémoire, confidentialité

| Couche | Où | Règle |
|--------|-----|-------|
| Contexte temporaire session | `ContextEngine` Dart (flags call) | Effacé / invalidé hors appel |
| Données de fonctionnement | état UI + EventManager | Minimal |
| Recap | `FusionAnalyzer` + Summary page | Contenu autorisé uniquement |
| Mémoire persistante | `MemoryManager` / MemoryEngine | Consentement ; pas d’auto-profilage |
| Données privées d’autrui | — | **Interdit** (Tome 7 : pas de DM privés via Fusion) |

---

## 10. Principes pour les prompts 2–10

1. Toujours démarrer par une recherche d’existant (FUNET + omni-core + docs ST).
2. UI dans `features/fusion/` ; intelligence dans `lib/omni/` ; persistance optionnelle HTTP.
3. Implémenter le `FusionFunetBridge` live avant d’ajouter de nouveaux agents.
4. Un pilier / une capacité à la fois ; Web + Android.
5. Ne pas toucher Home / Flow / Chat / Moi hors nécessité d’intégration Fusion.
6. ST-008 / ST-009 / ST-011 / ST-012 : mission dédiée uniquement.
7. Pas de commit / pas de serveur lancé par les prompts d’architecture sauf demande explicite.
8. Documenter alignement Bible avant gros modules (principe FUNET).

---

## 11. Hors scope Phase 1

- Implémentation WebRTC, Stage, Breakout, Watch Together, 15 agents, refactor global.
- Modifications Home / Flow / Chat / Moi.
- Modifications massives omni-core.

---

## Références

- `docs/omni/bible/TOME_8_SPECIFICATIONS_TECHNIQUES_OMNI_V1.md` — ST-005  
- `docs/omni/bible/TOME_7_ARCHITECTURE_SYSTEME_OMNI_V1.md`  
- `lib/omni/agents/fusion/README.md`  
- `.cursor/rules/funet-omni-core-boundary.mdc`
