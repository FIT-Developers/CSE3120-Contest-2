; renderer.asm
; handles rendering the game frames to the console

INCLUDE Irvine32.inc
INCLUDE game.inc


.data
	; -- Alternating ground strings, HUD progress strings
	groundStringA BYTE "===^===^===^===^===^===^===^===^===^===^===^===^===^===^===^===^===^===^===", 0
	groundStringB BYTE "==^===^===^===^===^===^===^===^===^===^===^===^===^===^===^===^===^===^====", 0
	groundTick    BYTE 0
	progOpen      BYTE "  [", 0
	progClose     BYTE "]", 0

	; -- Clearing line to erase previous frame
	clearLine    BYTE "                                                                           ", 0
	blankPlayer  BYTE "     ", 0 ; used to erase the player when jumping

	; -- Obstacle, coin, lives, and score
	obstacleStr BYTE "/^\", 0
	flyingStr   BYTE "\v/", 0
	walkerStr   BYTE "/o\", 0
	coinString  BYTE "(", 09Bh, ")", 0 ; renders as (¢) in windows console
	livesLabel  BYTE "LIVES: ", 0
	scoreLabel  BYTE "  SCORE: ", 0
	levelLabel  BYTE "  LEVEL: ", 0

	gameOverMsg BYTE "========== GAME OVER ==========", 0
	victoryMsg  BYTE "========== YOU WIN! ==========", 0
	finalScoreLabel BYTE "Final Score: ", 0
	finalLevelLabel BYTE "Level Reached: ", 0

	; best score, new best score message, and stage 2 + 3 banners
	bestScoreLabel  BYTE "Best Score:  ", 0
	newBestMsg      BYTE "  ** NEW HIGH SCORE! **", 0
	stage2Banner    BYTE "========== STAGE 2: WATCH THE SKIES! (\v/) ==========", 0
	stage3Banner    BYTE "========== STAGE 3: MAXIMUM SPEED! ==========", 0

.code

; render the game frame
RenderFrame PROC

	; -- erase the previous frame by clearing the screen
	; erase coin row (FLOOR_ROW - 3) and obstacle row (FLOOR_ROW) without Clrscr flicker
	mov dl, 0
	mov dh, FLOOR_ROW - 5
	call Gotoxy
	mov edx, OFFSET clearLine
	call WriteString

    ; erase the flying obstacle row
    mov dl, 0
    mov dh, FLY_ROW
    call Gotoxy
    mov edx, OFFSET clearLine
    call WriteString

	; erase the obstacle row
	mov dl, 0
	mov dh, FLOOR_ROW
	call Gotoxy
	mov edx, OFFSET clearLine
	call WriteString

	; erase the player's full vertical jump range
	mov ecx, 14
	mov bl, FLOOR_ROW - 13

; loop to erase the player's column
ErasePlayerLoop:
	; set the cursor position to the current row and player column
	push ecx
	mov dl, PLAYER_COL
	mov dh, bl
	call Gotoxy

	; write the blank player string to erase the player at the current row
	mov edx, OFFSET blankPlayer
	call WriteString

	; pop ecx to restore the loop counter and increment the row
	pop ecx

	; increment the row to erase the next row of the player
	inc bl
	loop ErasePlayerLoop

	; -- draw animated scrolling ground in lightGreen
	inc groundTick
	mov eax, lightGreen + (black * 16)
	call SetTextColor
	mov dl, 0
	mov dh, FLOOR_ROW + 1
	call Gotoxy
	mov edx, OFFSET groundStringA
	test groundTick, 1
	jz DrawGroundLine
	mov edx, OFFSET groundStringB

DrawGroundLine:
	call WriteString

	; -- draw the HUD with lives and score at the top left of the screen

	; set x and y coordinates to the top left corner of the screen
	mov dl, 0
	mov dh, 0
	call Gotoxy

	; color the lives depending on how many are left
	mov eax, lightgreen + (black * 16)
	cmp lives, 2
	ja SetHUDColor
	mov eax, yellow + (black * 16)
	je SetHUDColor
	mov eax, lightRed + (black * 16)

; sets the color for lives, score, and level in the HUD
SetHUDColor:
	; lives
	call SetTextColor
	mov edx, OFFSET livesLabel
	call WriteString
	mov eax, lives
	call WriteDec

	; score
	mov eax, yellow + (black * 16)
	call SetTextColor
	mov edx, OFFSET scoreLabel
	call WriteString
	mov eax, score
	call WriteDec

	; level
	mov eax, lightCyan + (black * 16)
	call SetTextColor
	mov edx, OFFSET levelLabel
	call WriteString
	mov eax, currentLevel
	call WriteDec

	; stage progress bar [#####]
	mov eax, lightGreen + (black * 16)
	call SetTextColor
	mov edx, OFFSET progOpen
	call WriteString
	mov ecx, LEVEL_GOAL
	mov ebx, 0

; -- progress bar loop
DrawProgLoop:
	mov al, '#'
	cmp ebx, levelProgress
	jb PrintProgChar
	mov al, '-'

PrintProgChar:
	call WriteChar
	inc ebx
	loop DrawProgLoop
	mov edx, OFFSET progClose
	call WriteString

	; -- draw obstacles and coins

	; draw ground spike hazard in lightRed at (obstacleCol, FLOOR_ROW)
	mov eax, lightRed + (black * 16)
	call SetTextColor
	mov dl, BYTE PTR obstacleCol
	mov dh, FLOOR_ROW
	call Gotoxy
	mov edx, OFFSET obstacleStr
	call WriteString

	; draw floating gold coin in yellow at (coinCol, FLOOR_ROW - 5)
	mov eax, yellow + (black * 16)
	call SetTextColor
	mov dl, BYTE PTR coinCol
	mov dh, FLOOR_ROW - 5
	call Gotoxy
	mov edx, OFFSET coinString
	call WriteString
    cmp currentLevel, 2
    jb DrawHero

	; draw the flying enemy
	cmp currentLevel, 2
    jb DrawHero
    mov eax, lightMagenta + (black * 16)
    call SetTextColor
    mov dl, BYTE PTR flyingCol
    mov dh, FLY_ROW
    call Gotoxy
    mov edx, OFFSET flyingStr
    call WriteString

    ; draw stompable walker enemy in brown on FLOOR_ROW
    mov eax, brown + (black * 16)
    call SetTextColor
    mov dl, BYTE PTR walkerCol
    mov dh, FLOOR_ROW
    call Gotoxy
    mov edx, OFFSET walkerStr
    call WriteString

DrawHero:
	call DrawPlayer

	ret
RenderFrame ENDP

; shows the banners for the current stage the player is on
ShowStageBanner PROC
	call Clrscr
	mov eax, lightMagenta + (black * 16)
	call SetTextColor
	mov dl, 12
	mov dh, 10
	call Gotoxy
	mov edx, OFFSET stage2Banner
	cmp currentLevel, 2
	je PrintStageMsg
	mov eax, lightRed + (black * 16)
	call SetTextColor
	mov edx, OFFSET stage3Banner

; prints the stage message with two beeps
PrintStageMsg:
	call WriteString
	INVOKE Beep, 587, 80
	INVOKE Beep, 784, 120
	mov eax, 1000
	call Delay
	ret

ShowStageBanner ENDP

ShowGameOver PROC
    call Clrscr

	; show the game over message in lightRed
	mov eax, lightRed + (black * 16)
	call SetTextColor
    mov edx, OFFSET gameOverMsg
    call WriteString
    call Crlf
    call Crlf

	; show the final score and level reached in yellow
    mov eax, yellow + (black * 16)
    call SetTextColor
    mov edx, OFFSET finalScoreLabel
    call WriteString
	mov eax, score
	call WriteDec

	; update and display the best score
	call Crlf
	cmp eax, highScore
	jbe ShowBestLine
	mov highScore, eax
	mov eax, lightGreen + (black * 16)
	call SetTextColor
	mov edx, OFFSET newBestMsg
	call WriteString
	call Crlf

ShowBestLine:
	mov eax, lightCyan + (black * 16)
	call SetTextColor
	mov edx, OFFSET bestScoreLabel
	call WriteString
	mov eax, highScore
	call WriteDec
	call Crlf

	; show the final level reached in lightCyan
	mov eax, lightCyan + (black * 16)
    call SetTextColor
    mov edx, OFFSET finalLevelLabel
    call WriteString
    mov eax, currentLevel
    call WriteDec
	call Crlf

	; reset the text color to lightGray and wait for user input
	mov eax, lightGray + (black * 16)
	call SetTextColor

    ret
ShowGameOver ENDP

ShowVictory PROC
	call Clrscr

	; show the victory message in lightGreen
	mov eax, lightGreen + (black * 16)
	call SetTextColor
	mov edx, OFFSET victoryMsg
	call WriteString
	call Crlf
	call Crlf

    ; show the final score in yellow
	mov eax, yellow + (black * 16)
	call SetTextColor
	mov edx, OFFSET finalScoreLabel
	call WriteString
	mov eax, score
	call WriteDec

	; update and display the best score in lightGreen
	call Crlf
	mov eax, score
	cmp eax, highScore
	jbe ShowVictoryBest
	mov highScore, eax
	mov eax, lightGreen + (black * 16)
	call SetTextColor
	mov edx, OFFSET newBestMsg
	call WriteString
	call Crlf

ShowVictoryBest:
	mov eax, lightCyan + (black * 16)
	call SetTextColor
	mov edx, OFFSET bestScoreLabel
	call WriteString
	mov eax, highScore
	call WriteDec
	call Crlf

	; show the final level reached in lightCyan
	mov eax, lightCyan + (black * 16)
	call SetTextColor
	mov edx, OFFSET finalLevelLabel
	call WriteString
	mov eax, currentLevel
	call WriteDec

	; reset the text color to lightGray and wait for user input
	mov eax, lightGray + (black * 16)
	call SetTextColor

    ret
ShowVictory ENDP
END