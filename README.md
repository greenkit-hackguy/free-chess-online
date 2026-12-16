# Free Chess Online

A simple two-player chess game with room codes. No accounts or downloads.

## 1. Set up Supabase
1. Open your Supabase project.
2. Go to **SQL Editor**.
3. Create a new query, paste all of `schema.sql`, and run it.

## 2. Add the website to GitHub
1. Open your `greenkit-hackguy/free-chess-online` repository.
2. Choose **Add file → Upload files**.
3. Upload `index.html` from this folder and commit it to the default branch.

## 3. Turn on GitHub Pages
In the repository, open **Settings → Pages**. Under Build and deployment, choose **Deploy from a branch**, select the default branch and `/ (root)`, then save.

After Pages publishes, open the site, create a room, and send the code to a friend. The second player joins as Black.

## Notes
- The browser uses the Supabase project URL and publishable key in `index.html`. A publishable key is intended for browser use; never put a Supabase secret or service-role key in this file.
- The SQL enables row-level security and exposes room operations through narrowly scoped database functions.
- This is an initial version. The browser validates chess moves; for a public production site, server-side chess-rule validation and stronger abuse controls should be added.
