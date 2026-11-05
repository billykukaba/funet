# Téléchargement signé FUNET (photo + vidéo)

## Objectif

Tout média téléchargé depuis FUNET doit être **signé**. Aucun chemin ne
livre une photo (ou une vidéo) sans brûlage de la signature officielle
+ nom du créateur original lorsqu’il est connu.

## Architecture Mission 1 (photos)

```
UI (bouton Télécharger existant)
  → FunetInteractions.downloadContent
  → FunetSignedDownloadRouter
       ├─ indices URL / flags → photo | vidéo | ambigu
       ├─ (ambigu) FunetMediaSourceFetcher  (magic bytes → MIME → URL)
       ├─ PHOTO → FunetPhotoDownloadService
       │     1. FunetDownloadPolicy.assertSignedPhotoAllowed
       │     2. FunetCreatorAttribution
       │     3. FunetMediaSourceFetcher (copie)
       │     4. FunetSignedImageComposer
       │           · décode (codec Flutter)
       │           · FunetSignatureFrameRenderer (progress = 1)
       │           · encode PNG natif (ImageByteFormat.png)
       │     5. FunetSignedOutputSink (Web blob / Downloads desktop / cache)
       └─ VIDÉO → FunetVideoDownloadService (inchangé — encodeur FFmpeg si PATH)
```

Le fichier **original** de la publication n’est jamais modifié ni renvoyé
en secours silencieux.

## Formats photo (Mission 1)

| Rôle | Support réel |
|------|----------------|
| Entrée PNG | Oui (décodage Flutter) |
| Entrée JPEG | Oui si le codec Flutter décode → **sortie PNG signée** |
| Entrée WebP | Oui si le codec Flutter décode → **sortie PNG signée** |
| Sortie PNG signée | **Oui** — encodeur natif, validé en tests |
| Sortie JPEG / WebP | **Non** — nécessiterait `package:image` (autorisation requise) |

## Vidéo (hors Mission 1)

Voir historique Prompt 3 / 3B : FFmpeg CLI si PATH ; pas de galerie Android ;
pas d’encodeur Web/Android natif dans cette mission.

## Sauvegarde (honnêteté)

| Kind | Signification |
|------|----------------|
| `browserDownload` | Ancre blob navigateur (octets **signés**) |
| `userDownloadsFolder` | `%USERPROFILE%/Downloads` (desktop) |
| `temporaryCache` | Temp app — **≠ galerie Android** |
| `none` | Pas de persistance |

## Créateur / restrictions

- `creatorName` publication ; absent → pas d’invention de nom
- Live / FuText / `downloadsEnabled: false` refusés
- Classification : magic bytes prioritaire sur l’extension

## Limites connues (photo)

- Métadonnées EXIF / ICC perdues au réencodage PNG
- Orientation EXIF : dépend du codec Flutter (pas de lib EXIF dédiée)
- Grandes images : côté max 4096 (proportions conservées)
- Galerie Android MediaStore : **non implémentée** (volontaire)
