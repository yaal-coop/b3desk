### Migrations
[`15f860af6e2b`](https://github.com/numerique-gouv/b3desk/blob/main/web/migrations/versions/15f860af6e2b_add_academic_domains_excludelist_and_.py)
- Nouvelle table `excludelist`, dépend de `user_id` et `group_id`, avec une contrainte unique sur ce couple de clés. Cette table liste les utilisateurs exclus de groupes ({pr}`436`, {user}`SbirLobo`).
- Nouvelle table `includelist`, dépend de `user_id` et `group_id`, avec une contrainte unique sur ce couple de clés. Cette table liste les utilisateurs ajoutés manuellement à des groupes. Elle est initialisée avec les membres actuels des groupes ({pr}`436`, {user}`SbirLobo`).
- Nouvelles colonnes dans `group` ({pr}`436`, {user}`SbirLobo`) :
    - `academic_codes` : liste de codes des académies (codaca issus du LDAP des utilisateurs de l'éducation nationale)
    - `mail_domains`: liste de noms de domaines
- Nouvelle colonne dans `user` : `meta_data` au format JSON pour stocker certaines informations récupérées depuis le token d'identification des utilisateurs ({pr}`436`, {user}`SbirLobo`).

### Ajouté
- L'administrateur peut affiner la gestion des groupes ({pr}`436`, {user}`SbirLobo`) :
    - Inclure des académies dont les utilisateurs seront automatiquement affiliés au groupe lors de leur prochaine connexion au service
    - Inclure des affiliations automatiques par nom de domaine
    - Exclure des utilisateurs de groupes : ils sont immédiatement retirés du groupe et n'y sont plus ajoutés par l'affiliation automatique
    - Les utilisateurs ajoutés manuellement à un groupe sont inscrits dans sa liste d'inclusion et n'en sont plus retirés par l'affiliation automatique. Retirés manuellement, ils sortent de la liste d'inclusion et sont ajoutés à la liste d'exclusion s'ils correspondent à une académie ou un domaine du groupe
    - Inclure des utilisateurs dans des groupes : ils sont immédiatement ajoutés au groupe et n'en sont pas retirés par l'affiliation automatique. Retirés de la liste d'inclusion, ils sont retirés du groupe s'ils ne correspondent à aucune académie ou domaine du groupe. Un utilisateur ne peut pas être à la fois dans la liste d'inclusion et dans la liste d'exclusion d'un groupe
    - Dans la liste des membres d'un groupe, un badge « Retrait en attente » signale les membres qui seront retirés à leur prochaine connexion. Les futurs membres ne sont pas affichés : le code académie (codaca stocké dans `user.meta_data`) des utilisateurs n'est connu qu'après leur première connexion suivant cette version
