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

- `typed-paste-shortcut.applescript` — paste this into Shortcuts.app (the recommended
  install below). Has the `on run {input, parameters}` wrapper Shortcuts requires.
- `typed-paste.applescript` — bare-`on run` version for local `osascript` testing.
- Both share the same logic and timing constants — keep them in sync when tuning.

## Install (Shortcuts.app)

> On current macOS, **Automator Quick Actions can't send keystrokes** — the runner
> (`WorkflowServiceRunner`) is a SIP-protected system service you can't grant
> Accessibility to. Use Shortcuts.app instead; its keystroke permission is grantable.

1. Open **Shortcuts.app** → **File → New Shortcut**. Name it **Typed Paste**.
2. Add a **Run AppleScript** action and replace its placeholder with the full contents
   of `typed-paste-shortcut.applescript`.
3. Open **Shortcut Details** (top-right) → **Add Keyboard Shortcut** → press your combo
   (e.g. ⌃⌥⌘V).
4. **Grant Accessibility:** the first trigger errors with *"Shortcuts is not allowed to
   send keystrokes."* Open **System Settings → Privacy & Security → Accessibility**,
   find **Shortcuts** (the failed attempt adds it, disabled) and **toggle it on**. If
   it's missing, add `/System/Applications/Shortcuts.app` with the **+** button. Quit
   and reopen Shortcuts if the first retry still doesn't type.

## Use

1. Copy your prompt text normally (⌘C).
2. Click into the target field.
3. Press your shortcut. After a brief lead-in it starts typing — and because the
   shortcut runs in the background, your target field keeps focus.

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

then click into the target window within 3 seconds. The Shortcuts hotkey path has
no focus race — the shortcut runs in the background, so your target app stays focused.

## Tuning

Edit the constants at the top of the script you installed in Shortcuts (and mirror them
in both repo files). For a live tweak, just edit the two lines in the Shortcuts action
and re-trigger:

| Constant     | Meaning                                  | Default |
|--------------|------------------------------------------|---------|
| `MIN_DELAY`  | min per-character delay (ms)             | 60      |
| `MAX_DELAY`  | max per-character delay (ms)             | 130     |
| `PAUSE_MIN`  | min extra pause after `. ! ?` (ms)       | 150     |
| `PAUSE_MAX`  | max extra pause after `. ! ?` (ms)       | 400     |
| `LEAD_IN`    | delay before typing starts (seconds)     | 0.4     |

Lower `MAX_DELAY` to speed up; raise both delays to slow down.

## Limitations

- Reliable for ASCII and standard punctuation. Emoji and exotic Unicode may not
  type correctly — fine for prompt text.
- No mid-type cancel. To bail, change focus.
- Requires Accessibility permission for **Shortcuts** (granted once, see Install step 4).
- Automator Quick Actions are **not** supported on current macOS — they can't send
  keystrokes. Use the Shortcuts method.
