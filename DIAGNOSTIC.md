# V5 — diagnostic intégré

Mise à jour fondée sur le rapport ClientMenuDump du 7 décembre 2026.

- Onglet Diagnostic : 28 dépendances, types réels, absence au démarrage, erreurs locales, copie et effacement du journal.
- Les erreurs auparavant absorbées par safe/pcall sont désormais journalisées. Le journal conserve 80 entrées de 600 caractères maximum et regroupe les répétitions pendant cinq secondes.
- Les callbacks de boutons et de curseurs signalent leurs erreurs locales.
- Auto Farm, TeleportPlayer, Wardrobe.Apply et Wardrobe.Save sont indisponibles. Le dump confirme des RemoteFunction, mais pas les arguments attendus. Les appels FireServer incompatibles ont été supprimés. Aucune invocation serveur n'a été ajoutée pour les remplacer.
- La téléportation locale de secours des boutons de zone est retirée avec la commande indisponible.
- Les correctifs tactiles et de dimensionnement précédents sont conservés.

Le panneau distingue présence/type et acceptation serveur. Il ne voit ni les scripts serveur ni les flags silencieux de l'anti-cheat. Les dépendances sont celles résolues au démarrage ; Actualiser rafraîchit l'affichage, sans rechercher à nouveau les objets.

Vérifications statiques effectuées : absence des quatre appels incompatibles et absence d'InvokeServer ajouté. Pas de compilation Luau ni de test d'exécution Roblox/Delta effectué dans cet environnement.

Les autres fonctions de gameplay restent héritées du fichier fourni. En particulier, fermer le menu ne supprime pas les boucles de gameplay ni le hook préexistant ; ce correctif ne constitue pas une refonte complète.
