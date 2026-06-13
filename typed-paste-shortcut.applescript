-- Typed Paste (Shortcuts.app variant) — paste this into a "Run AppleScript"
-- action in Shortcuts.app. This is the recommended path on current macOS, where
-- Automator Quick Actions can no longer send keystrokes.
--
-- Same logic as typed-paste.applescript; keep the timing constants below in sync
-- with that file. The only difference is the `on run {input, parameters}` wrapper
-- that Shortcuts requires.

on run {input, parameters}
	-- Timing constants (ms, except LEAD_IN in seconds) — tune to taste
	set MIN_DELAY to 60
	set MAX_DELAY to 130
	set PAUSE_MIN to 150
	set PAUSE_MAX to 400
	set LEAD_IN to 0.4

	try
		set theText to (the clipboard as text)
	on error
		return input
	end try
	if theText is "" then return input

	delay LEAD_IN

	set theLines to paragraphs of theText
	set lineCount to (count of theLines)
	repeat with i from 1 to lineCount
		set thisLine to item i of theLines
		repeat with c in (characters of thisLine)
			set ch to (contents of c)
			tell application "System Events" to keystroke ch
			delay ((random number from MIN_DELAY to MAX_DELAY) / 1000)
			if ch is "." or ch is "!" or ch is "?" then
				delay ((random number from PAUSE_MIN to PAUSE_MAX) / 1000)
			end if
		end repeat
		if i < lineCount then
			tell application "System Events" to key code 36 using shift down
		end if
	end repeat
	return input
end run
