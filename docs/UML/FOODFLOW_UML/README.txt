FOODFLOW - DOSSIER UML
Environnement cible : Java 21 / Spring Boot / Kafka / PostgreSQL

Contenu :
- UML-02_Activite.puml : diagramme d'activite finalise avec les decisions validees.
- UML-03A_Sequence_Commande_Restaurant.puml : creation et validation de commande.
- UML-03B_Sequence_Paiement_YouCanPay_Remboursement.puml : paiement en ligne, webhook et remboursement.
- UML-03C_Sequence_Paiement_Livraison.puml : paiement a la livraison et encaissement.
- UML-03D_Sequence_Attribution_Livraison.puml : attribution, relances et alerte administrateur.

Rendu :
Ouvrir chaque fichier .puml dans PlantUML ou un plugin PlantUML pour VS Code / IntelliJ.
Exporter en SVG ou PNG pour le dossier de conception.

Notes de conception :
- Les noms d'evenements sont des contrats proposes, a figer dans le catalogue d'evenements.
- Les appels et webhooks YouCan Pay doivent etre adaptes a la documentation officielle du compte marchand.
- Chaque service reste proprietaire de ses donnees.
- Prevoir Outbox Pattern, idempotence, correlationId, retries et DLQ pour la communication Kafka.
