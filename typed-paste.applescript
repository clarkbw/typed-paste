-- Typed Paste: types the current clipboard contents like a human typing,
-- one character at a time with randomized (jittered) delays.
-- Line breaks are typed as Shift+Return so multi-line prompts do not submit
-- in chat boxes (Claude, ChatGPT, Cursor, Slack).
--
-- Tune the constants below before a demo to taste.

-- Timing constants (milliseconds unless noted)
property MIN_DELAY : 15       -- minimum per-character delay
property MAX_DELAY : 45       -- maximum per-character delay
property PAUSE_MIN : 150      -- min extra pause after . ! ?
property PAUSE_MAX : 400      -- max extra pause after . ! ?
property LEAD_IN : 0.4        -- seconds to wait before typing starts (focus settles)

on run
	-- Read clipboard as text; bail quietly if there's no text on it.
	try
		set theText to (the clipboard as text)
	on error
		return
	end try
	if theText is "" then return

	delay LEAD_IN

	-- paragraphs splits on line breaks (handles \r and \n) and drops delimiters.
	set theLines to paragraphs of theText
	set lineCount to (count of theLines)

	repeat with i from 1 to lineCount
		set thisLine to item i of theLines
		repeat with c in (characters of thisLine)
			set ch to (contents of c)
			tell application "System Events" to keystroke ch
			-- base jittered per-character delay
			delay ((random number from MIN_DELAY to MAX_DELAY) / 1000)
			-- longer "thinking" pause after sentence-ending punctuation
			if ch is "." or ch is "!" or ch is "?" then
				delay ((random number from PAUSE_MIN to PAUSE_MAX) / 1000)
			end if
		end repeat
		-- between lines, emit Shift+Return (soft newline); not after the last line
		if i < lineCount then
			tell application "System Events" to key code 36 using shift down
		end if
	end repeat
end run
