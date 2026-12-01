; renderer.asm
; handles rendering the game frames to the console

INCLUDE Irvine32.inc
INCLUDE game.inc


.data
	; -- Ground
	groundString BYTE "======================================================================", 0

	; -- Clearing line to erase previous frame
	clearLine BYTE "                                                                      ", 0

	; -- Player
	playerHead   BYTE "  o  ", 0
	playerTorso  BYTE " /|\ ", 0
	playerLegs   BYTE " / \ ", 0
	blankPlayer  BYTE "     ", 0 ; used to erase the player when jumping

	; -- Obstacle, coin, lives, and score
	obstacleStr BYTE "|#|", 0
	coinString  BYTE "(o)", 0
	livesLabel  BYTE "LIVES: ", 0
	scoreLabel  BYTE "  SCORE: ", 0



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

	; erase the player's vertical jump column (rows FLOOR_ROW - 8 to FLOOR_ROW)
	mov ecx, 9
	mov dh, FLOOR_ROW - 8

; loop to erase the player's column
ErasePlayerLoop:
		mov dl, PLAYER_COL
		call Gotoxy
		mov edx, OFFSET blankPlayer
		call WriteString

		; increment the row and loop until all rows are cleared
		inc dh

		loop ErasePlayerLoop

	; -- draw the ground
	mov dl, 0
	mov dh, FLOOR_ROW + 1
	call Gotoxy

	; draw the ground string
	mov edx, OFFSET groundString
	call WriteString


	; -- draw the player
	; draw player head 2 rows above the feet
	mov dl, PLAYER_COL
	mov dh, BYTE PTR playerRow
	sub dh, 2
	call Gotoxy
	mov edx, OFFSET playerHead
	call WriteString

	; draw player torso 1 row above feet
	mov dl, PLAYER_COL
	mov dh, BYTE PTR playerRow
	dec dh
	call Gotoxy
	mov edx, OFFSET playerTorso
	call WriteString

	; draw player legs on playerRow, above the ground
	mov dl, PLAYER_COL
	mov dh, BYTE PTR playerRow
	call Gotoxy
	mov edx, OFFSET playerLegs
	call WriteString


	; -- draw the HUD with lives and score at the top left of the screen

	; set x and y coordinates to the top left corner of the screen
	mov dl, 0
	mov dh, 0
	call Gotoxy

	; draw the number of lives
	mov edx, OFFSET livesLabel
	call WriteString
	mov eax, lives
	call WriteDec

	; draw the score
	mov edx, OFFSET scoreLabel
	call WriteString
	mov eax, score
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

	ret
RenderFrame ENDP
END