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
	clearLine    BYTE "                                                                                     ", 0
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

	; best score, new best score message, and stage 2 + endless banners
	bestScoreLabel  BYTE "Best Score:  ", 0
	newBestMsg      BYTE "  ** NEW HIGH SCORE! **", 0
	stage2Banner    BYTE "========== STAGE 2: WATCH THE SKIES & WALKERS! ==========", 0
	stageEndBanner  BYTE "========== STAGE ", 0
	stageEndSuffix  BYTE ": ENDLESS RUN! ==========", 0

	continueMsg BYTE 0Dh, 0Ah, 0Dh, 0Ah, "[C] Continue to Next Stage    [S] Stop & Claim Victory", 0

.code

; render the game frame
RenderFrame PROC

	; -- erase both possible coin rows so height swaps leave no ghost trails
	mov dl, 0
	mov dh, FLOOR_ROW - 5
	call Gotoxy
	mov edx, OFFSET clearLine
	call WriteString

	mov dl, 0
	mov dh, FLOOR_ROW - 2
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

	; erase the player's full vertical jump and bounce range (rows 2 thru FLOOR_ROW)
	mov ecx, FLOOR_ROW - 1
	mov bl, 2

; loop to erase the player's column
ErasePlayerLoop:
	push ecx
	mov dl, PLAYER_COL
	mov dh, bl
	call Gotoxy
	mov edx, OFFSET blankPlayer
	call WriteString
	pop ecx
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

	; draw floating gold coin in yellow at (coinCol, coinRow)
	mov eax, yellow + (black * 16)
	call SetTextColor
	mov dl, BYTE PTR coinCol
	mov dh, BYTE PTR coinRow
	call Gotoxy
	mov edx, OFFSET coinString
	call WriteString

	; only draw flying birds and walkers starting at Stage 2
	cmp currentLevel, 2
	jb DrawHero

	; draw the flying enemy only once it enters the 70 column track
	cmp flyingCol, SCREEN_WIDTH
	jg CheckDrawWalker
    mov eax, lightMagenta + (black * 16)
    call SetTextColor
    mov dl, BYTE PTR flyingCol
    mov dh, FLY_ROW
    call Gotoxy
    mov edx, OFFSET flyingStr
    call WriteString

CheckDrawWalker:
    ; draw stompable walker enemy only once it enters the 70 column track
	cmp walkerCol, SCREEN_WIDTH
	jg DrawHero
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
	mov dl, 12
	mov dh, 10
	call Gotoxy
	cmp currentLevel, 2
	jne EndlessBanner

	mov eax, lightMagenta + (black * 16)
	call SetTextColor
	mov edx, OFFSET stage2Banner
	call WriteString
	jmp PlayBannerBeep

EndlessBanner:
	mov eax, lightRed + (black * 16)
	call SetTextColor
	mov edx, OFFSET stageEndBanner
	call WriteString
	mov eax, currentLevel
	call WriteDec
	mov edx, OFFSET stageEndSuffix
	call WriteString

PlayBannerBeep:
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

	; ask the user if they want to continue
	mov eax, lightGreen + (black * 16)
	call SetTextColor
	mov edx, OFFSET continueMsg
	call WriteString

	; reset the text color to lightGray and wait for user input
	mov eax, lightGray + (black * 16)
	call SetTextColor

    ret
ShowVictory ENDP
END