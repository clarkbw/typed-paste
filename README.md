# Typed Paste

A global hotkey that types your clipboard contents into the focused app
character-by-character with human-like jitter — so pasted prompts look typed
during live demos instead of appearing all at once.

## What it does

- Reads the current clipboard text.
- Types it one character at a time with randomized delays (no typos).
- Adds a slightly longer pause after `.`, `!`, `?`.
- Types line breaks as **Shift+Return**, so multi-line prompts don't submit
  early in chat boxes (Claude, ChatGPT, Cursor, Slack).

## Files

- `typed-paste.applescript` — the source of truth. Edit timing here.

## Install

1. **Automator** → New → **Quick Action**.
2. Set **Workflow receives** `no input` **in** `any application`.
3. Add a **Run AppleScript** action and paste the full contents of
   `typed-paste.applescript`, replacing the default boilerplate. Compile to check.
4. Save as **Typed Paste**.
5. **System Settings → Keyboard → Keyboard Shortcuts → Services** → find
   **Typed Paste** → assign a shortcut (e.g. ⌃⌥⌘V).
6. On first use, approve the **Accessibility** permission prompt (or add the app
   manually under System Settings → Privacy & Security → Accessibility).

## Use

1. Copy your prompt text normally (⌘C).
2. Click into the target field.
3. Press your shortcut. After a brief lead-in it starts typing.

## Testing locally (without the hotkey)

You can run the script directly to sanity-check it:

```bash
osascript typed-paste.applescript
```

Heads up on the **focus race**: `osascript` leaves your *terminal* frontmost, and
the `LEAD_IN` delay (0.4s) is too short to switch to another app first — so the text
types into the terminal prompt (harmless; Shift+Returns just make a multi-line command
line). To test typing into a different app locally, give yourself time to switch:

```bash
osascript -e 'delay 3' -e 'tell application "System Events" to keystroke (the clipboard as text)'
```

then click into the target window within 3 seconds. The hotkey/Quick Action path has
no focus race — your target app stays focused throughout.

## Tuning

Edit the constants at the top of `typed-paste.applescript`, then re-paste into the
Quick Action (Install steps 3–4):

| Constant     | Meaning                                  | Default |
|--------------|------------------------------------------|---------|
| `MIN_DELAY`  | min per-character delay (ms)             | 15      |
| `MAX_DELAY`  | max per-character delay (ms)             | 45      |
| `PAUSE_MIN`  | min extra pause after `. ! ?` (ms)       | 150     |
| `PAUSE_MAX`  | max extra pause after `. ! ?` (ms)       | 400     |
| `LEAD_IN`    | delay before typing starts (seconds)     | 0.4     |

Lower `MAX_DELAY` to speed up; raise both delays to slow down.

## Limitations

- Reliable for ASCII and standard punctuation. Emoji and exotic Unicode may not
  type correctly — fine for prompt text.
- No mid-type cancel. To bail, change focus.
- Requires Accessibility permission for whatever runs the action.
