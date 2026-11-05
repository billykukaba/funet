# Chaînes FUNET — état stabilisé (Prompt 4/4)

## A. Compte personnel vs Chaîne

| | Compte personnel | Chaîne FUNET |
|---|---|---|
| Entité | `UserProfile` (`FunetCurrentUserStore`) | `FunetChannel` |
| Identifiant | `user.id` (ex. `u_1`) | `channel.id` (ex. `ch_…`) — **distinct** |
| Identité visuelle | avatar / nom personnels | `name`, `handle`, `profileImageUrl`, `coverImageUrl` propres |
| Profil | `UserProfilePage` | `ChannelProfilePage` |
| Gestion | paramètres / Moi | `ManageChannelPage` + `EditChannelPage` |
| Relations | `FunetSocialRelationKind.personalFollow` (« Suivre ») | `channelSubscribe` (« S’abonner ») |
| Publications | `PublicationAuthorKind.personal` | `PublicationAuthorKind.channel` + `channelId` |

Un compte peut **posséder plusieurs Chaînes**. Créer une Chaîne **ne crée pas** un nouveau compte personnel. Modifier une Chaîne **ne modifie pas** le profil personnel, et inversement.

## B. Propriétaire

- `FunetChannel.ownerUserId` = id du compte personnel propriétaire.
- Édition / gestion / publication sous identité Chaîne : réservées au propriétaire (`isOwnedBy` + contrôles locaux).
- Pas de collaborateurs / rôles avancés.

## C. Profil public vs gestion

- **Voir le profil** → `ChannelProfilePage` (identité Chaîne + publications filtrées).
- **Gérer** → `ManageChannelPage` (propriétaire uniquement) → édition / aperçu public.
- Ces deux actions ouvrent des pages **distinctes**.

## D. Attribution des publications

- Compositeur unique : `FunetPostComposer` (pas de second moteur).
- Défaut : compte personnel.
- Sélecteur d’identité **uniquement** s’il existe au moins une Chaîne **active** possédée.
- Réinitialisation de l’identité après chaque envoi.
- Création via `LocalFunetPublicationStore` (mémoire session).
- Autorisation : `FunetPublicationAuth` (Chaîne existante, active, ownership).
- Affichage : `authorKind` / `channelId` (pas une simple comparaison de noms).
- Anciennes publications : `authorKind` défaut `personal` — compatibles.

### Distribution (honnêteté)

Les nouvelles publications **ne sont pas** injectées dans `MockData.publications`.
**Home / Flow / Découvrir** : algorithmes **inchangés**. Aucune sync multi-appareils.
Aucun abonnement → distribution de fil n’est branché.

## E. Suivi vs abonnement

- Suivre un compte ≠ s’abonner à une Chaîne (`FunetSocialRelationKind`).
- Abonnements Chaîne : `FunetChannelSubscriptionStore` (mémoire session).
- Pas de compteur d’abonnés affiché (aucune source fiable).

## F. Cycle de vie

| Étape | État |
|---|---|
| Création | Implémenté (`LocalFunetChannelRepository.create`) |
| Liste Mes Chaînes | Implémenté (Store / Moi / icône Store) |
| Profil public | Implémenté ; **inactive** → message introuvable/inactive |
| Gestion / édition | Implémenté (propriétaire) |
| Publication identité | Implémenté (store local) |
| Suppression | **Non implémenté** (pas de bouton trompeur) |
| Inactivation | Champ `isActive` + refus publication / profil public ; **pas d’UI** dédiée pour basculer |

## G. Autorisations vérifiées (locales uniquement)

- Ownership pour `update`, Manage, publier sous Chaîne.
- Chaîne inconnue / inactive → refus publication.
- Non-propriétaire → refus Manage / édition / publication Chaîne.
- **Ce n’est pas une sécurité serveur.**

## H. Stockage

`LocalFunetChannelRepository`, `FunetChannelSubscriptionStore`,
`LocalFunetPublicationStore` = **mémoire session UI**.
Pas de persistance durable, pas de sync appareils.

## I. Accès UI

- Moi → Mes Chaînes
- Moi → Paramètres (Store) → Gestion des Chaînes
- Store (en-tête) → icône Mes Chaînes
- Compositeur Home → sélecteur d’identité (si Chaînes actives)

## J. Hors périmètre restant

- Distribution Home / abonnés des pubs Chaîne
- Suppression / reactivation UI
- Collaborateurs, stats, Studio Pro, monétisation
- Backend / sync

## K. Matrice d’état (Prompt 4/4)

| Domaine | État | Notes |
|---|---|---|
| Modèle Compte ≠ Chaîne | Terminé | ids distincts, ownerUserId |
| Multi-Chaînes / propriétaire | Terminé | testé |
| Profil public vs Manage | Terminé | testé Store |
| Attribution publications | Terminé (local) | store session |
| Compositeur identité | Terminé | défaut personnel |
| Suivre ≠ S’abonner | Terminé | labels + stores séparés |
| Distribution fil | Non implémenté | volontaire |
| Suppression Chaîne | Non implémenté | documenté |
| Backend / sync | Non implémenté | — |
