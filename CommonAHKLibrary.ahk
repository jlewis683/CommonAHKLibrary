#requires AutoHotkey v2.0

#include ./UIA-v2-main/UIA.ahk
#include ./UIA-v2-main/UIA_Browser.ahk

CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"
; SetWinDelay -1 ; ovverrides 100ms delay between events sending

#SingleInstance Force

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Macros ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

!F23::reload
F23::
{
; save if Notepad++ window is active, reload application
	if(SubStr(SafeActiveWindow(), -16) = ".ahk - Notepad++")
	{
		send "^s"
	}
	reload
}
^+F23::
{
; Save all open Notepad++ tabs and reload application
	if(SubStr(SafeActiveWindow(), -16) = ".ahk - Notepad++")
	{
		firstTitle := SafeActiveWindow()
		loop
		{
			send "^s"
			savedWindow := SafeActiveWindow()
			send "^{tab}"
			WaitForWindowNot(savedWindow)
			if(SafeActiveWindow() = firstTitle || "*" . SafeActiveWindow() = firstTitle)
				break
		}
	}
	reload
}
!2::
{
; ElementFromCondition() call, with correctly placed cursor
	send "ElementFromCondition({{}{}}){left}{left}"
}
!+2::
{
; ElementFromCondition().Click() call, with correctly placed cursor
	send "ElementFromCondition({{}{}}).Click(){left}{left}{left}{left}{left}{left}{left}{left}{left}{left}"
}

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Globals ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Data Conversions ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

RemoveDuplicates(arr) 
{ 
; takes array to remove duplicates from
; returns the array without duplicates

    hash := Map()
	newArr := []

    for v in arr
	{
        if (!hash.Has(v))
		{
            hash[v] := True
			newArr.push(v)
		}
	}
    return newArr
}
ConvertToLowerCase(tagList)
{
; converts all elements in an array to lower case
	for index, tag in tagList
	{
		tagList[index] := StrLower(tag)
	}
	return tagList
}
ArrayToCSV(arr := [])
{
; converts an array to a string of its values separated by ", "
	retString := ""
	loop arr.Length
	{
		retString := retString . arr[A_Index]
		if(A_Index < arr.Length)
			retString := retString . ", "
	}
	return retString
}
MonthFromNumber(monthNumber, monthFormat := "full")
{
; converts the number of a month to the name of the month
; "full" for full month name or "three" for three letter abbreviation
	switch(monthNumber)
	{
		case 1:
			if(monthFormat = "three")
				return "Jan"
			if(monthFormat = "full")
				return "January"
		case 2:
			if(monthFormat = "three")
				return "Feb"
			if(monthFormat = "full")
				return "February"
		case 3:
			if(monthFormat = "three")
				return "Mar"
			if(monthFormat = "full")
				return "March"
		case 4:
			if(monthFormat = "three")
				return "Apr"
			if(monthFormat = "full")
				return "April"
		case 5:
			if(monthFormat = "three")
				return "May"
			if(monthFormat = "full")
				return "May"
		case 6:
			if(monthFormat = "three")
				return "Jun"
			if(monthFormat = "full")
				return "June"
		case 7:
			if(monthFormat = "three")
				return "Jul"
			if(monthFormat = "full")
				return "July"
		case 8:
			if(monthFormat = "three")
				return "Aug"
			if(monthFormat = "full")
				return "August"
		case 9:
			if(monthFormat = "three")
				return "Sep"
			if(monthFormat = "full")
				return "September"
		case 10:
			if(monthFormat = "three")
				return "Oct"
			if(monthFormat = "full")
				return "October"
		case 11:
			if(monthFormat = "three")
				return "Nov"
			if(monthFormat = "full")
				return "November"
		case 12:
			if(monthFormat = "three")
				return "Dec"
			if(monthFormat = "full")
				return "December"
	}
	return 0
}
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Timing Control ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
WaitForPageLoad(windowTitle := SafeActiveWindow(), timeoutSeconds := 0)
{
; sleep until the current browser window has fully loaded
	loop
	{
		if(A_Index > timeoutSeconds * 2 + 1)
			return 0
		if(windowTitle.EvaluateJavaScript("document.readyState") = "complete")
			return 1
		Sleep 500
	}
}
WaitForLoad(xpos, ypos, testColor, hang := 0)
{
; waits for the pixel to be the passed color
	while (PixelGetColor(xpos, ypos) != testColor)
	{
		if(hang && A_Index > hang * 5)
			return 0
		Sleep 50
	}
	return 1
}
WaitForLoadNot(xpos, ypos, testColor,  hang := 0)
{
; waits for the pixel to stop being the passed color.
	while (PixelGetColor(xpos, ypos) = testColor)
	{
		if(hang && A_Index > hang * 5)
			return 0
		Sleep 50
	}
	return 1
}
WaitForLoad2(xpos, ypos, testColor1, testColor2, hang := 0)
{
; waits for the pixel to be one of the two passed colors
	loaded := 1
	while (PixelGetColor(xpos, ypos) != testColor1 && PixelGetColor(xpos, ypos) != testColor2)
	{
		if(hang && A_Index > hang * 5)
			break
		Sleep 50
	}
	return loaded
}
WaitForWindow(wantedTitle, hang := 0)
{
; Wait for a given window title, press "b" to skip wait.
; hang: number of seconds to wait before moving on
	while(!InStr(SafeActiveWindow(), wantedTitle))
	{
		if(GetKeyState("b", "P"))
		{
			return 0
		}
		if(hang && A_Index > hang * 20)
			return 0
		Sleep 50
	}
	return 1
}
WaitForWindowNot(notWantedTitle, hang := 0)
{
; Wait for a given window title to stop being active
; hang: number of seconds to wait before moving on
	while(SafeActiveWindow() = notWantedTitle || SafeActiveWindow() = "")
	{
		if(hang && A_Index > hang * 5)
			break
		Sleep 50
	}
}
WaitForWindow2(wantedTitle1, wantedTitle2, hang := 0)
{
; Wait for one of two given window titles, press "b" to skip wait.
; hang: number of seconds to wait before moving on
	while(!InStr(SafeActiveWindow(), wantedTitle1) && !InStr(SafeActiveWindow(), wantedTitle2))
	{
		if(GetKeyState("b", "P"))
		{
			return 0
		}
		if(hang && A_Index > hang * 20)
			return 0
		Sleep 50
	}
	return 1
}
WaitForKey(key, hang := 0)
{
	loop
	{
		if(GetKeyState(key, "P"))
			break
		else if(hang && A_Index > hang * 5)
			break
		else
			Sleep 50
	}
	while GetKeyState(key, "P")
		sleep 10
}


SafeActiveWindow()
{
	try
		return WinGetTitle("A")
	catch
		return ""
}

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; UIA ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

ElementFromCondition(elementCondition, windowTitle := SafeActiveWindow(), timeoutSeconds := -1, ancestorElementCondition := "", FirstLast := "first")
{
; waits for an element with a given path and window to load then returns it. If the element fails to load before timeout, returns 0
; elementCondition: condition of the element being searched
; windowTitle: title of the window to search, default is current window
; timeoutSeconds: number of seconds to search before returning 0
; ancestorElementCondition: condition for ancestor element to search under (defaults blank to search the whole window)
; FirstLast: for cases with an ancestor condition, "first" or "last" to determine if searching for first or last instance under the ancestor element (does not work yet)
	tries := 0
	delay := 50
	if(timeoutSeconds = 0) ; if timeoutSeconds is zero, just try once and return result or failure immediately
	{
		try
		{
				if(ancestorElementCondition)
					if(firstLast = "first")
						return UIA.ElementFromHandle(windowTitle).FindElement(ancestorElementCondition).FindFirst(elementCondition)
					else
						return UIA.ElementFromHandle(windowTitle).FindElement(ancestorElementCondition).FindLast(elementCondition)
				else
					return UIA.ElementFromHandle(windowTitle).FindElement(elementCondition)
		}
		catch
			return 0
	}
	while(timeoutSeconds = -1 || (timeoutSeconds != -1 && tries * delay < timeoutSeconds * 1000)) ; timeoutSeconds = -1 for infinite, otherwise try till timeout is reached.
	{
		try
		{
				if(ancestorElementCondition)
					if(firstLast = "first")
						return UIA.ElementFromHandle(windowTitle).FindElement(ancestorElementCondition).FindFirst(elementCondition)
					else
						return UIA.ElementFromHandle(windowTitle).FindElement(ancestorElementCondition).FindLast(elementCondition)
				else
					return UIA.ElementFromHandle(windowTitle).FindElement(elementCondition)
		}
		catch
		{
			sleep delay
			tries := tries + 1
		}
	}
	return 0
}
NotElementFromCondition(elementCondition, windowTitle := "", timeoutSeconds := 0)
{
; waits for an element with a given path and window to clear then returns 1. If a timeout is passed and the element fails to clear in time, returns 0. If no window is provided, defaults to active window.
	tries := 0
	delay := 50
	while(timeoutSeconds = 0 || (timeoutSeconds != 0 && tries * delay < timeoutSeconds * 1000))
	{
		;msgbox timeoutSeconds . " " . tries . " " . delay
		try
		{
			if(!windowTitle)
			{
				UIA.ElementFromHandle(SafeActiveWindow()).FindElement(elementCondition)
				sleep delay
			}
			else
			{
				UIA.ElementFromHandle(windowTitle).FindElement(elementCondition)
				sleep delay
			}
			tries := tries + 1
		}
		catch
			return 1
	}
	return 0
}

ElementFromPath(elementPath, windowTitle := "", elementPath2 := "", windowTitle2 := "")
{
; waits for an element with a given path and window to load then returns it. If no window is provided, defaults to active window. Can take a second set of element and window. Returns whichever one loaded first.
	while(1)
	{
		try
		{
			if(!windowTitle)
				return UIA.ElementFromHandle(SafeActiveWindow()).ElementFromPath(elementPath)
			else
				return UIA.ElementFromHandle(windowTitle).ElementFromPath(elementPath)
			if(!windowTitle2)
				return UIA.ElementFromHandle(SafeActiveWindow()).ElementFromPath(elementPath2)
			else
				return UIA.ElementFromHandle(windowTitle2).ElementFromPath(elementPath2)
		}
		catch
			sleep 50
	}
}
ClickElement(passedElement, button := "left", delay := 0)
{
; When the Click() method fails for whatever reason, this clicks the element. If weird lag causes element to register on screen before having clickable coordinates, use delay.
	try passedElement.ScrollIntoView()
	while(passedElement.IsOffscreen = 1)
		sleep 50
	sleep delay
	try 
		passedElement.Click() ; first attempt a normal Click() method which is ideal for elements that allow it
	catch
		try 
			passedElement.ControlClick() ; some element types requiare the ControlClick() method instead.
		catch
			try 
				Click(passedElement.Location.x + passedElement.Location.w / 2, passedElement.Location.y + passedElement.Location.h / 2, button) ; If both methods fail, click the center of the element using absolute coordinates (messy but sometimes the only way)
}
ScrollToElement(passedElement, delay := 0)
{
; scroll passed element into view and return after it's visible. Delay if screen lags too much.
	try passedElement.ScrollIntoView()
	while(passedElement.IsOffscreen = 1)
		sleep 50
	sleep delay
}
DisplayElementProperties(myElement)
{
	try 
		MsgBox("Type: " . myElement.Type
			. "`nLocalizedType: " . myElement.LocalizedType
			. "`nName: " . myElement.Name
			. "`nValue: " . myElement.Value
			. "`nAutomationId: " . myElement.AutomationId 
			. "`nLocation: x: " . myElement.Location.x . " y: " . myElement.Location.y . " w: " . myElement.Location.w . " h: " . myElement.Location.h
			. "`nClassName: " . myElement.ClassName
			. "`nFullDescription: " . myElement.FullDescription
			. "`nHelpText: " . myElement.HelpText
			. "`nAccessKey: " . myElement.AccessKey
			. "`nAcceleratorKey: " . myElement.AcceleratorKey
			. "`nHasKeyboardFocus: " . myElement.HasKeyboardFocus
			. "`nIsKeyboardFocusable: " . myElement.IsKeyboardFocusable
			. "`nItemType: " . myElement.ItemType
			. "`nProcessId: " . myElement.ProcessId
			. "`nIsEnabled: " . myElement.IsEnabled
			. "`nIsPassword: " . myElement.IsPassword
			. "`nIsOffscreen: " . myElement.IsOffscreen
			. "`nFrameworkId: " . myElement.FrameworkId
			. "`nIsRequiredForForm: " . myElement.IsRequiredForForm
			. "`nItemStatus: " . myElement.ItemStatus
			. "`nRuntimeId: " . myElement.RuntimeId)
	catch
		try 
			MsgBox("Invalid element.`nValue passed: " . myElement)
		catch
			MsgBox("Invalid element.")
}

WalkElement(myElement, walkString, highlight := 0, walkCondition := 0)
{
; tree walk an element with a given string of postions, third param 1 to highlight as it goes for testing, fourth param is an optional condition for UIA.CreateTreeWalker()
; returns the resulting element or 0 for failure
/*
R	GetParentElement()
F	GetFirstChildElement()
L	GetLastChildElement()
N	GetNextSiblingElement()
P	GetPreviousSiblingElement()
*/
	if(highlight)
		myElement.Highlight()
	loop(StrLen(walkString))
	{
		if(SubStr(walkString, A_Index, 1) = "R")
		{
			if(!walkCondition)
			{
				try
					myElement := UIA.TreeWalkerTrue.GetParentElement(myElement)
				catch
					return 0
			}
			else
			{
				try
					myElement := UIA.CreateTreeWalker(walkCondition).GetParentElement(myElement)
				catch
					return 0
			}
		}
		else if(SubStr(walkString, A_Index, 1) = "F")
		{
			if(!walkCondition)
			{
				try
					myElement := UIA.TreeWalkerTrue.GetFirstChildElement(myElement)
				catch
					return 0
			}
			else
			{
				try
					myElement := UIA.CreateTreeWalker(walkCondition).GetFirstChildElement(myElement)
				catch
					return 0
			}
		}
		else if(SubStr(walkString, A_Index, 1) = "L")
		{
			if(!walkCondition)
			{
				try
					myElement := UIA.TreeWalkerTrue.GetLastChildElement(myElement)
				catch
					return 0
			}
			else
			{
				try
					myElement := UIA.CreateTreeWalker(walkCondition).GetLastChildElement(myElement)
				catch
					return 0
			}
		}
		else if(SubStr(walkString, A_Index, 1) = "N")
		{
			if(!walkCondition)
			{
				try
					myElement := UIA.TreeWalkerTrue.GetNextSiblingElement(myElement)
				catch
					return 0
			}
			else
			{
				try
					myElement := UIA.CreateTreeWalker(walkCondition).GetNextSiblingElement(myElement)
				catch
					return 0
			}
		}
		else if(SubStr(walkString, A_Index, 1) = "P")
		{
			if(!walkCondition)
			{
				try
					myElement := UIA.TreeWalkerTrue.GetPreviousSiblingElement(myElement)
				catch
					return 0
			}
			else
			{
				try
					myElement := UIA.CreateTreeWalker(walkCondition).GetPreviousSiblingElement(myElement)
				catch
					return 0
			}
		}
		else 
			return 0
		if(highlight)
			myElement.Highlight()
		else
		{
			while(!myElement) ; wait for the element to load (tree walking is asynchronous)
				sleep 50
		}
	}
	return myElement
}


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; MISC ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

ClickBottomButton(xpos, color, yinc := 15, screenHeight := 1080)
{
; detect a button by moving up from the bottom of the screen. 
;xpos is x position of button, 
;color is color to look for 
;yinc is increment of height to check, 
;screenHeight is height of screen.

	ypos := screenHeight
	while(PixelGetColor(xpos, ypos) != color)
	{
		ypos -= yinc
	}
	ypos -= yinc
	Click xpos, ypos
}
InitializeConfigFile(configFile)
{
	daysToPost := InputBox("Number of days to post on", "total days", , "30")
	if daysToPost.Result = "Cancel"
		Reload
	postsPerDay := InputBox("number of posts per day", "posts per day", , "4")
	if postsPerDay.Result = "Cancel"
		Reload
	daysIn := InputBox("day number for the current session (default 1)", "day number", , "1")
	if daysIn.Result = "Cancel"
		Reload
	postsIn := InputBox("post number for the current day (default 1)", "post number", , "1")
	if postsIn.Result = "Cancel"
		Reload
	try
		FileDelete configFile
	try
	{
		FileAppend(
			daysIn.Value . " " . 
			daysToPost.Value . " " . 
			postsIn.Value . " " . 
			postsPerDay.Value,
			configFile)
	}
	catch
		MsgBox("Could not write to file")
}
GetSelectedFiles(var_hwnd := WinActive("A"))
{
; Return an array of path\filename of any selected files.
/****** USAGE

	resultFile := Trim(GetSelectedFiles()[1], "`r`n `"")
	resultFilename := SubStr(resultFile, InStr(resultFile, "\", , , -1) + 1)
	resultPath := SubStr(resultFile, 1, InStr(resultFile, "\", false, -1, -1) - 1)

*/
	arr := []
	if(WinActive("ahk_class CabinetWClass"))
		for(var_Window in ComObject("Shell.Application").Windows)
			if(var_Window.hwnd == var_hwnd)
				for(items in var_Window.Document.SelectedItems)
					arr.Push(items.path)
	if(arr.Length = 0)
		return 0
	else
		return arr
	

}
ShowArray(myArray := [], separate := " ")
{
; msgbox contents of myArray, separated by separate
	outputString := ""
	if(myArray.Length)
	{
		loop(myArray.Length)
		{
			if(A_Index = 1)
				outputString := myArray[A_Index]
			else
				outputString := outputString . separate . myArray[A_Index]
		}
		MsgBox(outputString)
	}
	else
		MsgBox("(NO ARRAY DATA)")
}
StdOut(message)
{
; sends a string to stdout
	static attached := DllCall("AttachConsole", "int", -1)
	static stdout := FileOpen("*", "w")
	if stdout 
	{
		stdout.Write(message)
	}
}