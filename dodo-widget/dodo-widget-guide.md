# Dodo Payments widget for Mac

See your Dodo Payments sales on your desktop, on a Liquid Glass card. This is an unofficial community project.

## What you need

- A Mac with macOS 26 (Tahoe) or later
- A Dodo Payments account
- A Dodo API key (choose read-only if offered)
- The file `dodo-widget.sh` from: `SCRIPT_URL`

## Install

1. Download `dodo-widget.sh`. It should be in your Downloads folder.
2. Open **Terminal** and run:

   ```
   bash ~/Downloads/dodo-widget.sh
   ```

3. If it asks to install developer tools, click **Install**, wait, then run the command again.
4. Paste your API key and press Return. Nothing shows while you paste. That's normal.
5. Pick your payout cycle. If you're not sure, press Return.

When you see **Done**, the card is on your desktop. It starts by itself when you log in.

## Use it

| Do this | What happens |
| - | - |
| Click the card | Opens or closes it |
| Drag the card | Moves it |
| Click the Dodo logo | Opens your dashboard |
| Click the arrow | Refreshes the numbers |

It also refreshes every 5 minutes.

## What the numbers mean

- **Gross volume:** all your payments, in USD.
- **Net volume:** what's left after refunds, disputes, taxes and Dodo fees.
- **Profit:** net volume as a percentage of gross volume. Your own costs aren't included.
- **Next payout:** a date worked out from your payout cycle. Check it against your dashboard.
- **Balance so far:** your wallet balance. The actual payout can be different.

## Set it up with an AI agent

This works with agents that can run commands on your Mac.

**First, save your API key yourself**, so the agent never needs it in the chat. Run this in Terminal and paste the key when asked:

```
security add-generic-password -U -a "$USER" -s dodo-api-key -w
```

**Then paste this prompt into your agent:**

```
Install the Dodo Payments desktop widget on my Mac.

1. Check that macOS is version 26 or later. If not, stop and tell me.
2. Download SCRIPT_URL to ~/Downloads/dodo-widget.sh
3. Read the whole script. Tell me in a few lines what it does. Stop if it
   sends my data anywhere other than dodopayments.com.
4. I have already saved my API key in Keychain under "dodo-api-key".
   Do not read, print or ask for the key.
5. Ask me whether my payouts are twice a month (1), weekly (2) or
   monthly (3).
6. Run this, replacing CHOICE with my number:
   printf '\nCHOICE\n' | bash ~/Downloads/dodo-widget.sh
7. If developer tools are missing, ask me to finish installing them,
   then run step 6 again.
8. Confirm the output ends with "Done". If it fails, show me the error.
   Do not use sudo.
```

## Problems

- **No card:** minimise your windows. It sits on the wallpaper, near the top left at first.
- **"No such file or directory":** the script isn't in Downloads. Move it there.
- **"Couldn't refresh" or "No data":** your key may be wrong. Run the install again and paste a new key.
- **Build failed:** update macOS and the Command Line Tools in Software Update.

## Remove it

```
bash ~/Downloads/dodo-widget.sh --uninstall
```

This removes the widget and your saved API key.

## Privacy

Your API key is stored in your Mac's Keychain. The widget gets its data from Dodo's servers. The open card shows **customer emails**, so close it before you share your screen or post a screenshot.
