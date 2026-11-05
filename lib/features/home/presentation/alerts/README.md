# Alertes téléphone et OMNI

Propriétaire : FUNET (affichage, volet système, porte d’autorisation).
La voix utilise le service de synthèse déjà présent. Ce module ne crée pas
un second cerveau et n’appelle pas OMNI Core.

## Ce que fait une alerte

1. Le volet du téléphone reçoit uniquement la ligne publique
   (« Billy t’a envoyé un message »). Le texte privé n’y est jamais écrit.
2. OMNI dit cette ligne et attend. Il ne lit le contenu qu’après une
   autorisation explicite (« il a dit quoi », « Autoriser la lecture »).
3. Une réponse dictée (« écris-lui … ») passe par `MessageActionService`.
   OMNI répète le texte réellement préparé. Il ne dit pas qu’un autre
   téléphone l’a reçu.
4. Trois secondes après la confirmation ou le refus, la session se ferme.
   Elle ne sert que cette alerte.

## Limite

Si le processus FUNET est tué, aucun serveur ne peut apporter l’alerte de
Billy : il n’y a pas de push. Le micro ne reste pas ouvert dans le volet
Android. Toucher la notification rouvre la session seulement si l’alerte
est encore en mémoire. Sur le Web, la notification du navigateur n’existe
que tant que la page est ouverte et que la permission est accordée.
