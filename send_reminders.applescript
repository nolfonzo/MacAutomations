-- ============================================================
-- send_reminders.applescript
-- Fetches incomplete reminders and emails them to you.
-- ============================================================

-- CONFIGURATION — edit these two lines
property recipientEmail : "your@email.com"   -- your email address
property reminderListName : "all"            -- a specific list name, or "all" for every list

-- ============================================================

set reminderText to ""

tell application "Reminders"
	if reminderListName is "all" then
		set allLists to every list
		repeat with aList in allLists
			set listName to name of aList
			set pending to (reminders of aList whose completed is false)
			if (count of pending) > 0 then
				set reminderText to reminderText & "── " & listName & " ──" & return
				repeat with r in pending
					set rName to name of r
					-- Optionally append due date if one exists
					try
						set dueDate to due date of r
						set reminderText to reminderText & "  • " & rName & "  (due: " & (dueDate as string) & ")" & return
					on error
						set reminderText to reminderText & "  • " & rName & return
					end try
				end repeat
				set reminderText to reminderText & return
			end if
		end repeat
	else
		try
			set theList to list reminderListName
		on error
			display dialog "Could not find a Reminders list named "" & reminderListName & ""." buttons {"OK"} default button "OK" with icon stop
			return
		end try
		set listName to name of theList
		set pending to (reminders of theList whose completed is false)
		set reminderText to "── " & listName & " ──" & return
		if (count of pending) is 0 then
			set reminderText to reminderText & "  (no pending reminders)" & return
		else
			repeat with r in pending
				set rName to name of r
				try
					set dueDate to due date of r
					set reminderText to reminderText & "  • " & rName & "  (due: " & (dueDate as string) & ")" & return
				on error
					set reminderText to reminderText & "  • " & rName & return
				end try
			end repeat
		end if
	end if
end tell

if reminderText is "" then
	set reminderText to "(No pending reminders found.)"
end if

set todayStr to do shell script "date '+%B %d, %Y'"
set emailSubject to "Reminders — " & todayStr
set emailBody to "Here are your pending reminders as of " & todayStr & ":" & return & return & reminderText

tell application "Mail"
	set msg to make new outgoing message with properties {subject:emailSubject, content:emailBody, visible:false}
	tell msg
		make new to recipient with properties {address:recipientEmail}
	end tell
	send msg
end tell

display notification "Reminders emailed to " & recipientEmail with title "Done"
