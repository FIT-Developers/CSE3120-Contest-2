; renderer.asm
; handles rendering the game frames to the console

INCLUDE Irvine32.inc
INCLUDE game.inc


.data
	; -- Ground
	groundString BYTE "===========================================================================", 0

	; -- Clearing line to erase previous frame
	clearLine    BYTE "                                                                           ", 0
	blankPlayer  BYTE "     ", 0 ; used to erase the player when jumping

	; -- Obstacle, coin, lives, and score
	obstacleStr BYTE "|#|", 0
	coinString  BYTE "(o)", 0
	livesLabel  BYTE "LIVES: ", 0
	scoreLabel  BYTE "  SCORE: ", 0
	levelLabel  BYTE "  LEVEL: ", 0

	deathMsg BYTE "========== YOU DIED ==========", 0
	victoryMsg BYTE "========== YOU WIN! ==========", 0
	finalScoreLabel BYTE "Final Score: ", 0
	finalLevelLabel BYTE "Level Reached: ", 0

.code

; render the game frame
RenderFrame PROC

	; -- erase the previous frame by clearing the screen
	; erase coin row (FLOOR_ROW - 3) and obstacle row (FLOOR_ROW) without Clrscr flicker
	mov dl, 0
	mov dh, FLOOR_ROW - 3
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

	; -- draw the ground in lightGreen
	mov eax, lightGreen + (black * 16)
	call SetTextColor
	mov dl, 0
	mov dh, FLOOR_ROW + 1
	call Gotoxy
	mov edx, OFFSET groundString
	call WriteString


	; -- draw the HUD with lives and score at the top left of the screen

	; set x and y coordinates to the top left corner of the screen
	mov dl, 0
	mov dh, 0
	call Gotoxy

	; color the lives depending on how many are left
	mov eax, lightgreen + (black * 16)
	cmp lives, 2
	ja SetLivesColor
	mov eax, yellow + (black * 16)
	je SetLivesColor
	mov eax, lightRed + (black * 16)

; set the lives and score color and draw the HUD
SetLivesColor:
	call SetTextColor
	mov edx, OFFSET livesLabel
	call WriteString
	mov eax, lives
	call WriteDec

	mov eax, yellow + (black * 16)
	call SetTextColor
	mov edx, OFFSET scoreLabel
	call WriteString
	mov eax, score
	call WriteDec

	mov eax, lightCyan + (black * 16)
	call SetTextColor
	mov edx, OFFSET levelLabel
	call WriteString
	mov eax, currentLevel
	call WriteDec

	; -- draw obstacles and coins

	; draw ground obstacle at the position (obstacleCol, FLOOR_ROW)
	mov dl, BYTE PTR obstacleCol
	mov dh, FLOOR_ROW
	call Gotoxy
	mov edx, OFFSET obstacleStr
	call WriteString

	; draw floating coin at (coinCol, FLOOR_ROW - 3)
	mov dl, BYTE PTR coinCol
	mov dh, FLOOR_ROW - 3
	call Gotoxy
	mov edx, OFFSET coinString
	call WriteString

	; -- draw the player at (PLAYER_COL, playerRow - 3 .. playerRow)
	call DrawPlayer

	ret
RenderFrame ENDP
ShowGameOver PROC
    call Clrscr
    mov edx, OFFSET deathMsg
    call WriteString
    call Crlf
    call Crlf
    mov edx, OFFSET finalScoreLabel
    call WriteString
    mov eax, score
    call WriteDec
    call Crlf
    mov edx, OFFSET finalLevelLabel
    call WriteString
    mov eax, currentLevel
    call WriteDec
    ret
ShowGameOver ENDP
ShowVictory PROC
    call Clrscr
    mov edx, OFFSET victoryMsg
    call WriteString
    call Crlf
    call Crlf
    mov edx, OFFSET finalScoreLabel
    call WriteString
    mov eax, score
    call WriteDec
    ret
ShowVictory ENDP
END