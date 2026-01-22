# Guide de Configuration Supabase

Suivez ces étapes pour connecter votre application à Supabase.

## 1. Créer un Projet
1. Allez sur [supabase.com](https://supabase.com) et connectez-vous.
2. Cliquez sur **"New Project"**.
3. Choisissez votre organisation, donnez un nom (ex: `Mola Pronos`), définissez un mot de passe pour la base de données, et choisissez une région (ex: `Europe (Paris)` ou `West EU`).
4. Cliquez sur **"Create new project"** et attendez que la configuration se termine.

## 2. Récupérer les Clés API
1. Une fois le projet prêt, allez dans **Settings** (icône d'engrenage en bas à gauche) > **API**.
2. Dans la section **Project URL**, copiez l'URL.
3. Dans la section **Project API keys**, copiez la clé `anon` **public**.
4. Ouvrez votre fichier `.env.local` dans VS Code et collez ces valeurs :
   ```env
   VITE_SUPABASE_URL=votre_url_ici
   VITE_SUPABASE_ANON_KEY=votre_cle_anon_ici
   ```

## 3. Configurer la Base de Données (Schéma)
1. Allez dans la section **SQL Editor** (icône de terminal `>_` dans la barre latérale gauche).
2. Cliquez sur **"New query"**.
3. Copiez tout le contenu du fichier `supabase/schema.sql` de votre projet.
4. Collez le code SQL dans l'éditeur Supabase.
5. Cliquez sur **"Run"** en bas à droite.
   *Si succès, vous verrez "Success no rows returned".*

## 4. Ajouter des Données de Test (Important !)
Pour voir quelque chose dans l'application, vous devez créer un match.
1. Allez dans **Table Editor** (icône de tableau).
2. Sélectionnez la table `matches`.
3. Cliquez sur **"Insert row"**.
4. Remplissez les champs comme suit (exemple) :
   - `team_a`: Cameroun
   - `team_b`: Brésil
   - `start_at`: Choisissez une date future (ex: demain)
   - `status`: pending
   - `phase`: poules
   - `flag_a_url`: https://flagcdn.com/w80/cm.png
   - `flag_b_url`: https://flagcdn.com/w80/br.png
5. Cliquez sur **"Save"**.

## 5. Configurer l'Authentification
1. Allez dans **Authentication** > **Providers** > **Email**.
2. Désactivez **"Confirm email"** (recommandé pour le dev).
