# V5 — diagnostic et portée du correctif

V5.txt est une copie complète du fichier fourni. Les modifications portent sur l'interface, pas sur le contournement de l'anti-cheat. Aucun test Roblox/Delta n'a été exécuté dans cet environnement.

## Interface corrigée

- Les curseurs suivent le doigt qui a commencé leur interaction, ou le mouvement de souris pendant un clic maintenu.
- Les interactions s'arrêtent lors de la perte de focus.
- Les boutons utilisent Activated, adapté au tactile et à la souris.
- Le déplacement du menu est borné à l'écran.
- La taille et le zoom demandés sont adaptés à l'espace disponible.
- L'ombre suit la hauteur effective du menu réduit.
- Les connexions globales de l'interface sont déconnectées quand son ScreenGui est détruit.
- Les calculs de curseurs ignorent une piste de largeur nulle.
- La référence caméra est actualisée lorsqu'elle est remplacée.

## Problèmes restants constatés dans le fichier fourni

1. `rem()` cherche des chemins figés une seule fois au démarrage. Un résultat nil reste nil même si l'objet apparaît ensuite. Les noms et les signatures des remotes ne sont pas établis par ce fichier.
2. `safe()` renvoie le résultat de pcall, mais presque aucun appelant ne le consulte : une erreur peut donc ressembler à un bouton sans effet.
3. FireServer ne confirme pas que le serveur a accepté l'action. Santé, argent, dégâts, équipement et téléportation dépendent de la logique serveur.
4. Plusieurs options appellent FireServer à chaque Heartbeat. Cela peut produire un trafic important. Le code de l'anti-cheat et ses journaux manquent : la cause d'un signalement n'est pas démontrée.
5. MagicBullet appelle DealDamage depuis le hook de FireServer : un risque de réentrée et de multiplication des tâches existe.
6. Drawing et les fonctions de métatable sont des API d'exécuteur, sans garantie de disponibilité sur Delta iOS. Leur échec peut précéder la création de l'interface.
7. Fly ne lit que les touches clavier : aucune commande tactile de vol n'est implémentée.
8. La désactivation du vol déconnecte sa boucle avant son nettoyage interne : les BodyMovers peuvent subsister.
9. Le respawn met flyConn/noclipConn à nil sans déconnecter les anciennes connexions.
10. Noclip et Invisible n'enregistrent pas les valeurs originales pour les restaurer correctement.
11. Fermer le menu arrête désormais ses écouteurs UI, mais pas les boucles de gameplay ni le hook préexistant. La fermeture ne constitue donc pas une désinstallation du script.

Ces points de gameplay restent inchangés dans cette copie. Une correction UI ne garantit ni le fonctionnement des commandes serveur ni l'absence de signalement.
