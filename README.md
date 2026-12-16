# Free Chess Online

A simple two-player chess game with room codes. No accounts or downloads.

## 1. Set up Supabase
1. Open your Supabase project.
2. Go to **SQL Editor**.
3. Create a new query, paste all of `schema.sql`, and run it. If you previously ran the first version, this updated SQL adds the time/color settings and replaces the RPC functions.

## 2. Add the website to GitHub
1. Open `greenkit-hackguy/free-chess-online`.
2. Choose **Add file → Upload files**.
3. Upload `index.html` and commit it to the default branch.

## 3. Turn on GitHub Pages
In the repository, open **Settings → Pages**. Under Build and deployment, choose **Deploy from a branch**, select the default branch and `/ (root)`, then save.

## Game settings
The room creator chooses 1–60 minutes per player, a 0–30 second increment, and White, Black, or Random. The other player receives the opposite color. Both clocks start when the second player joins.

## Security note
The browser uses the Supabase project URL and publishable key. Never put a Supabase secret or service-role key in this file. The SQL enables row-level security and exposes room operations through database functions.
