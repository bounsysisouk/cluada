SELECT * from badgeage

SELECT * from employe

/* 1. La liste des employé·e·s avec le nom de leur service, triée par service puis par nom. */
SELECT employe.nom, employe.prenom, service.nom AS service
FROM employe 
JOIN service  ON service.id = employe.service_id
ORDER BY service.nom, employe.nom;

/* 2. Le nombre d'employé·e·s par service */
SELECT service.nom AS service, COUNT(employe.id) AS effectif
FROM service 
LEFT JOIN employe ON employe.service_id = service.id
GROUP BY service.id, service.nom
ORDER BY effectif DESC;

/* 3. Le chiffre d'affaires total de la machine à café sur la période, en euros. */
SELECT ROUND(SUM(prix_centimes) / 100.0, 2) AS ca_total_eur
FROM transaction_cafe;

/* 4. Boisson la plus populaire */
SELECT boisson, COUNT(*) AS nb
FROM transaction_cafe
GROUP BY boisson
ORDER BY nb DESC;

/* la boisson la plus poppulaire est l'expresso */

/* 5. Le montant dépensé en café par personne (nom, prénom, total en euros), du plus dépensier au moins dépensier. */
SELECT employe.nom, employe.prenom,
       ROUND(SUM(transaction_cafe.prix_centimes) / 100.0, 2) AS total_eur
FROM employe 
JOIN transaction_cafe  ON transaction_cafe.employe_id = employe.id
GROUP BY employe.id, employe.nom, employe.prenom
ORDER BY total_eur DESC;

/* 6. Les personnes qui tirent en moyenne plus de 4 cafés par jour de présence. */
WITH jours_presence AS (
  SELECT employe_id, COUNT(DISTINCT horodatage::date) AS nb_jours
  FROM badgeage
  WHERE sens = 'entree'
  GROUP BY employe_id
),
conso AS (
  SELECT employe_id, COUNT(*) AS nb_cafes
  FROM transaction_cafe
  GROUP BY employe_id
)
SELECT employe.nom, employe.prenom,
       conso.nb_cafes,
       jours_presence.nb_jours,
       ROUND(conso.nb_cafes::numeric / jours_presence.nb_jours, 2) AS moy_cafes_par_jour
FROM conso 
JOIN jours_presence ON jours_presence.employe_id = conso.employe_id
JOIN employe  ON employe.id = conso.employe_id
WHERE conso.nb_cafes::numeric / jours_presence.nb_jours > 4
ORDER BY moy_cafes_par_jour DESC

/* Une personne (Marc Petit) prend ~ 9 cafés/jour. À première vue anormal*/

/* 7. pour la personne suspecte, répartition horaire et par boisson */
SELECT transaction_cafe.horodatage::time AS heure,
       transaction_cafe.boisson,
       COUNT(*) AS nb
FROM transaction_cafe 
JOIN employe  ON employe.id = transaction_cafe.employe_id
WHERE employe.nom = 'Petit' AND employe.prenom = 'Marc'
GROUP BY transaction_cafe.horodatage::time, transaction_cafe.boisson
ORDER BY heure, transaction_cafe.boisson;

--Observation : si elle tire 3 expressos + 2 cappuccinos + 2 thés dans une même heure, ce n'est pas sa consommation perso 
-- -> hypothèse : elle prend des café pour son étage. Ce n'est pas une preuve d'anomalie.

/* 8. tous les badgeages après 21h, triés par date */
SELECT badgeage.horodatage, employe.nom, employe.prenom, badgeage.sens, badgeage.porte
FROM badgeage 
JOIN employe ON employe.id = badgeage.employe_id
WHERE badgeage.horodatage::time > '21:00'
ORDER BY badgeage.horodatage;
--Observation : des sorties tardives = normal. 
--Des entrées tardives = suspect.

/* 9. entrées après 21h */
SELECT badgeage.horodatage, employe.nom, employe.prenom, badgeage.porte
FROM badgeage 
JOIN employe ON employe.id = badgeage.employe_id
WHERE badgeage.horodatage::time > '21:00'
  AND badgeage.sens = 'entree'
ORDER BY badgeage.horodatage;
-- personne identifié: Benali Nadia

/* 10. badgeages effectués pendant un congé */
SELECT badgeage.horodatage, employe.nom, employe.prenom, conge.type, conge.date_debut, conge.date_fin
FROM badgeage 
JOIN employe ON employe.id = badgeage.employe_id
JOIN conge ON conge.employe_id = employe.id
WHERE badgeage.horodatage::date BETWEEN conge.date_debut AND conge.date_fin
ORDER BY badgeage.horodatage;
--Si l'employée A badge pendant ses congés, c'est qu'elle prête son badge… ou que quelqu'un l'utilise.

/* 11. transactions café les soirs (après 21h) de la personne suspecte */
SELECT transaction_cafe.horodatage, employe.nom, employe.prenom, transaction_cafe.boisson, transaction_cafe.prix_centimes
FROM transaction_cafe 
JOIN employe  ON employe.id = transaction_cafe.employe_id
WHERE employe.nom = 'Benali' AND employe.prenom = 'Nadia'
  AND transaction_cafe.horodatage::time > '21:00'
ORDER BY transaction_cafe.horodatage;

--Le badge « machine à café » est le même que la porte → il prouve qu'une carte a été utilisée, mais pas par qui.

/* 12. croiser accès parking (entrées) avec les soirs des badgeages suspects */
-- On regarde qui est ENTRE au parking entre 20h et 23h les mêmes jours
SELECT park.horodatage AS parking_entree,
       employe.nom, employe.prenom
FROM acces_parking park
JOIN employe ON employe.id = park.employe_id
WHERE park.sens = 'entree'
  AND park.horodatage::time BETWEEN '20:00' AND '23:00'
  AND park.horodatage::date IN (
    SELECT badgeage.horodatage::date
    FROM badgeage 
    JOIN employe empl2 ON empl2.id = badgeage.employe_id
    WHERE empl2.nom = 'Benali' AND empl2.prenom = 'Nadia'
      AND badgeage.sens = 'entree'
      AND badgeage.horodatage::time > '21:00'
  )
ORDER BY park.horodatage;

--Résultat : une autre personne (Julien Weber) entre au parking ces soirs-là avec son propre badge. 
--C'est lui qui est physiquement présent. La carte de Benali Nadia a été prêtée.

/* 13 a. Nadia Benali a-t-elle badgé à la porte ces soirs-là ? */
SELECT badgeage.horodatage, badgeage.porte, badgeage.sens
FROM badgeage 
JOIN employe ON employe.id = badgeage.employe_id
WHERE employe.nom = 'Benali' AND employe.prenom = 'Nadia'
    AND badgeage.horodatage::time > '21:00'
  AND badgeage.horodatage::date IN (
    SELECT DISTINCT park.horodatage::date
    FROM acces_parking park
    JOIN employe empl2 ON empl2.id = park.employe_id
    WHERE empl2.nom = 'Weber' AND empl2.prenom = 'Julien'
      AND park.sens = 'entree'
      AND park.horodatage::time BETWEEN '20:00' AND '23:00'
  )
ORDER BY badgeage.horodatage;

/* 13 b. Mme Benali a t elle badger en journée ces jours-là ? */
SELECT badgeage.horodatage, badgeage.porte, badgeage.sens
FROM badgeage 
JOIN employe ON employe.id = badgeage.employe_id
WHERE employe.nom = 'Benali' AND employe.prenom = 'Nadia'
  AND badgeage.horodatage::date IN (
    SELECT DISTINCT park.horodatage::date
    FROM acces_parking park
    JOIN employe empl2 ON empl2.id = park.employe_id
    WHERE empl2.nom = 'Weber' AND empl2.prenom = 'Julien'
      AND park.sens = 'entree'
      AND park.horodatage::time BETWEEN '20:00' AND '23:00'
  )
ORDER BY badgeage.horodatage;

/* 13 c. Vue croisée des traces de Nadia (badge) et Julien (parking) ces soirs-là */
SELECT 
    'Badge Nadia' AS type_trace, 
    badgeage.horodatage, 
    badgeage.porte AS lieu_detail, 
    badgeage.sens::text AS sens
FROM badgeage 
JOIN employe ON employe.id = badgeage.employe_id
WHERE employe.nom = 'Benali' AND employe.prenom = 'Nadia'
  AND badgeage.horodatage::date IN (
        SELECT DISTINCT park.horodatage::date
        FROM acces_parking park
        JOIN employe empl2 ON empl2.id = park.employe_id
        WHERE empl2.nom = 'Weber' AND empl2.prenom = 'Julien'
          AND park.sens = 'entree'
          AND park.horodatage::time BETWEEN '20:00' AND '23:00'
      )

UNION ALL

SELECT 
    'Parking Julien' AS type_trace, 
    park.horodatage, 
    'parking' AS lieu_detail, 
    park.sens::text AS sens
FROM acces_parking park
JOIN employe empl2 ON empl2.id = park.employe_id
WHERE empl2.nom = 'Weber' AND empl2.prenom = 'Julien'
  AND park.horodatage::date IN (
        SELECT DISTINCT badgeage.horodatage::date
        FROM badgeage 
        JOIN employe ON employe.id = badgeage.employe_id
        WHERE employe.nom = 'Benali' AND employe.prenom = 'Nadia'
          AND badgeage.horodatage::time > '21:00'
      )
  AND park.horodatage::time BETWEEN '20:00' AND '23:00'

ORDER BY horodatage;

/* Interprétation : Mme Benali Nadia est en congé, mais son badge est utilisé la nuit à la porte arrière 
quelque minute après  que Julien Martin entre au parking. 
Conclusion factuelle : quelqu'un a utilisé la carte de Mme Benali N. Les traces ne disent pas pourquoi. */

/* 14. Les visites avec le nom du/de la visiteur·se ET de l'employé·e qui reçoit */
 SELECT visite.date_visite, visite.motif,
       visiteur.nom AS visiteur_nom, visiteur.prenom AS visiteur_prenom, visiteur.societe,
       employe.nom AS hote_nom, employe.prenom AS hote_prenom
FROM visite
JOIN visiteur  ON visiteur.id = visite.visiteur_id
JOIN employe  ON employe.id = visite.employe_id
ORDER BY visite.date_visite;


/* 15.le nombre de visites reçues par employé·e. */

SELECT employe.nom, employe.prenom, COUNT(visite.id) AS nb_visites
FROM employe
LEFT JOIN visite ON visite.employe_id = employe.id
GROUP BY employe.id, employe.nom, employe.prenom
ORDER BY nb_visites DESC, employe.nom;