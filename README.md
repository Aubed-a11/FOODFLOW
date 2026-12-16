\# FOODFLOW



\## Présentation



FOODFLOW est une plateforme de commande et de livraison de repas auprès de restaurants partenaires, destinée au marché marocain.



La plateforme permet aux clients de consulter les restaurants et leurs menus, de passer des commandes, de payer en ligne ou à la livraison et de suivre le processus de livraison.



\## Architecture technique



Le projet repose sur une architecture microservices.



Technologies prévues :

\- Java 23 et Spring Boot

\- React et TypeScript

\- PostgreSQL

\- Apache Kafka

\- Docker et Docker Compose

\- Spring Cloud Gateway, Eureka et Config Server

\- Intégration du paiement YouCan Pay



\## Microservices



1\. User Service : gestion des utilisateurs et des comptes.

2\. Restaurant Service : gestion des restaurants et des menus.

3\. Order Service : gestion des commandes.

4\. Payment Service : gestion des paiements et remboursements.

5\. Delivery Service : gestion des livreurs et des livraisons.

6\. Notification Service : gestion des notifications.



Chaque microservice dispose de sa propre base de données PostgreSQL.



\## Documentation



Le dépôt regroupe les diagrammes UML, les fichiers sources PlantUML et Draw.io, les contrats API REST et Kafka, ainsi que les scripts SQL et les migrations Flyway.



\## État d'avancement



\- Conception fonctionnelle et règles de gestion réalisées.

\- Diagrammes UML conçus.

\- Contrats API REST et événements Kafka définis.

\- Schémas des six bases de données préparés.

\- Environnement Docker et PostgreSQL configuré.

\- Développement du User Service commencé.



Le développement des autres microservices et l'intégration complète de la plateforme restent à réaliser.



\## Installation



1\. Cloner le dépôt.

2\. Copier `.env.example` vers `.env`.

3\. Renseigner les variables d'environnement.

4\. Démarrer les services d'infrastructure avec Docker Compose.



Ne jamais publier le fichier `.env` ni de véritables identifiants ou clés secrètes.



\## Collaboration



Dépôt de travail du projet FOODFLOW.

