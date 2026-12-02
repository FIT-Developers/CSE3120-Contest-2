; title_animation.asm
; Handles the 3D ASCII title screen, How-To-Play screen, and main menu

INCLUDE Irvine32.inc
INCLUDE game.inc

; win32 API for console audio (same prototype i used in contest 1)
Beep PROTO dwFreq: DWORD,
     dwDuration:   DWORD

.data
	; 3D ascii banner
	titleBanner BYTE 0Dh, 0Ah, 0Dh, 0Ah, 0Dh, 0Ah, 0Dh, 0Ah, 0Dh, 0Ah ; 5 blank lines for spacing so the hero can run across the screen
	            BYTE " ========================================================================================", 0Dh, 0Ah
	            BYTE "   ____  _   _ ____  _____ ____    ____ _____  _______ _       ____  _   _ _   _         ", 0Dh, 0Ah
	            BYTE "  / ___|| | | |  _ \| ____|  _ \  |  _ \_ _\ \/ / ____| |     |  _ \| | | | \ | |        ", 0Dh, 0Ah
	            BYTE "  \___ \| | | | |_) |  _| | |_) | | |_) | | \  /|  _| | |     | |_) | | | |  \| |        ", 0Dh, 0Ah
	            BYTE "   ___) | |_| |  __/| |___|  _ <  |  __/| | /  \| |___| |___  |  _ <| |_| | |\  |        ", 0Dh, 0Ah
	            BYTE "  |____/ \___/|_|   |_____|_| \_\ |_|  |___/_/\_\_____|_____| |_| \_\\___/|_| \_|        ", 0Dh, 0Ah
	            BYTE " ========================================================================================", 0Dh, 0Ah, 0

	; selectable menu options for the main title screen
	menuOptions BYTE 0Dh, 0Ah
	            BYTE "                         [ 1 ]  START GAME", 0Dh, 0Ah
	            BYTE "                         [ 2 ]  HOW TO PLAY", 0Dh, 0Ah
	            BYTE "                         [ 3 ]  EXIT", 0Dh, 0Ah, 0Dh, 0Ah
	            BYTE "                     Select an option (1-3): ", 0

	; invalid menu choice message
	invalidMenu BYTE 0Dh, 0Ah, "                     Invalid choice! Press 1, 2, or 3.", 0

	; ascii banner for the how-to-play screen
	howToPlay   BYTE " ======================= HOW TO PLAY: SUPER PIXEL RUN =======================", 0Dh, 0Ah, 0Dh, 0Ah
	            BYTE "   CONTROLS:", 0Dh, 0Ah
	            BYTE "     [ SPACE ]  Jump over hazards or stomp enemies from above", 0Dh, 0Ah
	            BYTE "     [  ESC  ]  Quit to menu / exit", 0Dh, 0Ah, 0Dh, 0Ah
	            BYTE "   SCORING & COMBAT:", 0Dh, 0Ah
	            BYTE "     (", 09Bh, ")  Gold Coin      : +50 PTS", 0Dh, 0Ah
	            BYTE "     /o\  Walker Enemy   : Stomp from above for +100 PTS & bounce!", 0Dh, 0Ah
	            BYTE "     /^\  Spike Pipe     : Avoid! Cannot be stomped (-1 Life)", 0Dh, 0Ah, 0Dh, 0Ah
	            BYTE "   GOAL: Survive all 3 stages on the World Map to win!", 0Dh, 0Ah, 0Dh, 0Ah
	            BYTE "   Press any key to return to the Main Menu...", 0

	; warning message for console window size
	sizeWarnMsg BYTE " [!] Console window is too narrow for the 3D banner!", 0Dh, 0Ah
	            BYTE "     Please maximize your terminal window (at least 95 columns wide),", 0Dh, 0Ah
	            BYTE "     then press any key to re-check...", 0

	; title screen game demo & state animation variables
	demoCap     BYTE " [S] ", 0
	demoFace    BYTE " ('> ", 0
	demoRunBody BYTE " /|\ ", 0
	demoJmpBody BYTE " \o/ ", 0
	demoLegsA   BYTE " / \ ", 0
	demoLegsB   BYTE " | | ", 0
	demoBlank   BYTE "     ", 0
	demoCoin    BYTE "(", 09Bh, ")", 0
	demoEnemy   BYTE "/o\", 0
	demoCol     BYTE 2
	demoFeetRow BYTE 4
	coinTaken   BYTE 0
	enemyDead   BYTE 0

.code

; runs a short demo of the game on the title screen, with a running player, coin, and enemy
PlayTitleDemo PROC
	mov demoCol, 2
	mov coinTaken, 0
	mov enemyDead, 0

; loop to run the demo until the player reaches the right side of the screen
DemoLoop:
	cmp demoCol, 81
	ja DemoDone

	; erases previous hero column (rows 0 thru 3)
	mov ecx, 5
	mov bl, 0

; erases the previous hero column (rows 0 thru 3)
EraseDemoCol:
	push ecx
	mov dl, demoCol
	dec dl
	mov dh, bl
	call Gotoxy
	mov edx, OFFSET demoBlank
	call WriteString
	pop ecx
	inc bl
	loop EraseDemoCol

	; draw floating coin at col 34, row 1 (until collected)
	cmp coinTaken, 1
	je DrawDemoEnemy
	mov eax, yellow + (black * 16)
	call SetTextColor
	mov dl, 34
	mov dh, 2
	call Gotoxy
	mov edx, OFFSET demoCoin
	call WriteString

; draw walker enemy at col 60, row 3 (until stomped)
DrawDemoEnemy:
	cmp enemyDead, 1
	je CalculateHeroHeight
	mov eax, brown + (black * 16)
	call SetTextColor
	mov dl, 60
	mov dh, 4
	call Gotoxy
	mov edx, OFFSET demoEnemy
	call WriteString

; calculate the hero's height based on whether the coin was collected or the enemy was stomped
CalculateHeroHeight:
	; jump arc 1 (cols 30 thru 38) to grab coin, and jump arc 2 (cols 55 thru 63) to stomp enemy
	mov demoFeetRow, 4
	cmp demoCol, 30
	jb CheckJump2

	cmp demoCol, 38
	ja CheckJump2

	mov demoFeetRow, 3
	cmp demoCol, 34
	jne DrawDemoHero

	cmp coinTaken, 0
	jne DrawDemoHero

	mov coinTaken, 1
	INVOKE Beep, 988, 60
	jmp DrawDemoHero

; jump arc 2 (cols 55 thru 63) to stomp enemy
CheckJump2:
	cmp demoCol, 55
	jb DrawDemoHero
	cmp demoCol, 63
	ja DrawDemoHero
	mov demoFeetRow, 3
	cmp demoCol, 60
	jne DrawDemoHero
	cmp enemyDead, 0
	jne DrawDemoHero
	mov enemyDead, 1
	INVOKE Beep, 330, 70

; draw the demo hero at (demoCol, demoFeetRow - 3 thru demoFeetRow)
DrawDemoHero:
	; cap
	mov eax, lightRed + (black * 16)
	call SetTextColor
	mov dl, demoCol
	mov dh, demoFeetRow
	sub dh, 3
	call Gotoxy
	mov edx, OFFSET demoCap
	call WriteString

	; face
	mov eax, yellow + (black * 16)
	call SetTextColor
	mov dl, demoCol
	mov dh, demoFeetRow
	sub dh, 2
	call Gotoxy
	mov edx, OFFSET demoFace
	call WriteString

	; torso
	mov eax, lightRed + (black * 16)
	call SetTextColor
	mov dl, demoCol
	mov dh, demoFeetRow
	dec dh
	call Gotoxy
	mov edx, OFFSET demoRunBody
	cmp demoFeetRow, 3
	jne PrintDemoTorso
	mov edx, OFFSET demoJmpBody

; print the demo hero torso
PrintDemoTorso:
	call WriteString

	; legs
	mov eax, lightBlue + (black * 16)
	call SetTextColor
	mov dl, demoCol
	mov dh, demoFeetRow
	call Gotoxy
	test demoCol, 2
	jnz DemoLegs2
	mov edx, OFFSET demoLegsA
	jmp PrintDemoLegs

; print the demo hero legs B
DemoLegs2:
	mov edx, OFFSET demoLegsB

; print the demo hero legs
PrintDemoLegs:
	call WriteString

	; increments the demoCol and delay for 30 ms before looping back to the demo loop
	mov eax, 30
	call Delay
	inc demoCol
	jmp DemoLoop

; demo done, erase the final column of the demo hero, coin, and enemy
DemoDone:
	mov ecx, 5
	mov bl, 0

EraseFinalCol:
	push ecx
	mov dl, 81
	mov dh, bl
	call Gotoxy
	mov edx, OFFSET demoBlank
	call WriteString
	pop ecx
	inc bl
	loop EraseFinalCol
	
	ret
PlayTitleDemo ENDP

; ---------------------------------------------------------------------------------

; show the main title menu
showTitleMenu PROC

; check the console window size
CheckWindowSize:
	call Clrscr

	; returns AX = rows (height), DX = columns (width)
	call GetMaxXY
	cmp dx, 95

	; if console window is wide enough, jump to play the startup chime
	jae PlayStartupChime

	; warn user in lightRed if console window is narrower than 95 columns
	mov eax, lightRed + (black * 16)
	call SetTextColor
	mov edx, OFFSET sizeWarnMsg
	call WriteString

	mov eax, lightGray + (black * 16)
	call SetTextColor
	call ReadChar

	; re-check the console window size after user presses a key
	jmp CheckWindowSize

; play the startup chime (using win32 beep api)
PlayStartupChime:
	; C5, 523 Hz for 100 ms
	INVOKE Beep, 523, 100

	; E5, 659 Hz for 100 ms
	INVOKE Beep, 659, 100

	; G5, 784 Hz for 100 ms
	INVOKE Beep, 784, 150

; loop to draw the menu
DrawMenuLoop:
	call Clrscr

	; -- drawing the title banner, menu options, and waiting for user input
	mov eax, lightCyan + (black * 16)
	call SetTextColor
	mov edx, OFFSET titleBanner
	call WriteString

	; play the title screen demo of the game
	call PlayTitleDemo

	; move cursor below the banner before printing the menu options
	mov dl, 0
	mov dh, 12
	call Gotoxy

	; draw the menu options in yellow
	mov eax, yellow + (black * 16)
	call SetTextColor
	mov edx, OFFSET menuOptions
	call WriteString

	; reset the text color and wait for user input
	mov eax, lightGray + (black * 16)
	call SetTextColor
	call ReadChar

	; -- check the user input and jump to the appropriate label
	; if the user presses 1, start the game
	cmp al, '1'
	je StartSelected

	; if the user presses 2, show the how-to-play screen
	cmp al, '2'
	je ShowInstructions

	; if the user presses 3 or ESC, exit the game
	cmp al, '3'
	je ExitSelected

	cmp al, 27
	je ExitSelected

	; if the user presses an invalid key, show an error message and loop back to the menu
	mov eax, lightRed + (black * 16)
	call SetTextColor
	mov edx, OFFSET invalidMenu
	call WriteString

	; wait for 700 ms before looping back to the menu
	mov eax, lightGray + (black * 16)
	call SetTextColor
	mov eax, 700
	call Delay
	jmp DrawMenuLoop

; show the how-to-play screen
ShowInstructions:
	call Clrscr

	; show the how to play text in lightGreen
	mov eax, lightGreen + (black * 16)
	call SetTextColor
	mov edx, OFFSET howToPlay
	call WriteString

	; reset the color and wait for the user input to return back to the main menu
	mov eax, lightGray + (black * 16)
	call SetTextColor
	call ReadChar
	jmp DrawMenuLoop

; start selected
StartSelected:
	; chime that plays when you start the game
	INVOKE Beep, 784, 120
	mov gameState, STATE_PLAY

	ret

; exit selected
ExitSelected:
	mov gameState, STATE_EXIT

	ret

ShowTitleMenu ENDP
END