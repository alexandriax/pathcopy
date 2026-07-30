on open droppedItems
	set copiedPaths to {}

	repeat with droppedItem in droppedItems
		set end of copiedPaths to POSIX path of droppedItem
	end repeat

	set previousDelimiters to AppleScript's text item delimiters
	try
		set AppleScript's text item delimiters to linefeed
		set clipboardText to copiedPaths as text
	on error errorMessage number errorNumber
		set AppleScript's text item delimiters to previousDelimiters
		error errorMessage number errorNumber
	end try
	set AppleScript's text item delimiters to previousDelimiters

	set the clipboard to clipboardText

	set appName to name of current application
	set itemCount to count of droppedItems
	if itemCount is 1 then
		display notification "Copied the path to the clipboard." with title appName
	else
		display notification "Copied " & itemCount & " paths to the clipboard." with title appName
	end if
end open

on run
	set appName to name of current application
	display dialog "Drag a file or folder onto " & appName & " in the Dock to copy its path." buttons {"OK"} default button "OK" with title appName
end run
