; renderer.asm
; handles rendering the game frames to the console

INCLUDE Irvine32.inc
INCLUDE game.inc


.data
	; -- Ground and player
	groundString BYTE "======================================================================", 0
	playerHead   BYTE "  o  ", 0
	playerTorso  BYTE " /|\ ", 0
	playerLegs   BYTE " / \ ", 0

	; -- Obstacle, coin, lives, and score
	obstacleStr BYTE "|#|", 0
	coinString  BYTE "(o)", 0
	livesLabel  BYTE "LIVES: ", 0
	scoreLabel  BYTE "  SCORE: ", 0



.code

; render the game frame
RenderFrame PROC
	; clear the screen
	call Clrscr

	; draw the ground
	mov dl, 0
	mov dh, FLOOR_ROW + 1
	call Gotoxy

	; draw the ground string
	mov edx, OFFSET groundString
	call WriteString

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

	ret
RenderFrame ENDP
END