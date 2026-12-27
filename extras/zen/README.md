# Zen

Noctalia renders `.config/noctalia/templates/zen.css` to `~/.config/zen/noctalia.css`.
Each profile has to import it once:

1. Open `about:support` and click **Open Directory** next to **Profile Directory**.
2. In that folder, add this as the first line of `chrome/userChrome.css`. Create the
   folder and the file if they do not exist:

   ```css
   @import "../../noctalia.css";
   ```

   If the profile is in `~/.zen`, where older installs keep it, use
   `"../../../.config/zen/noctalia.css"`.
3. In `about:config`, set `toolkit.legacyUserProfileCustomizations.stylesheets` to
   `true`.
4. Restart Zen. It reads the file only at startup.

The theme replaces the colors of Zen's workspace theme picker. Web pages keep their own.
