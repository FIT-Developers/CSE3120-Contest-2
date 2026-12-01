INCLUDE Irvine32.inc
INCLUDE game.inc


.data
	groundStr BYTE "======================================================================", 0
	heroTop   BYTE " o ", 0
	heroBot   BYTE "/|\", 0


.code

; render the game frame
RenderFrame PROC
	; clear the screen
	call Clrscr

	; draw the ground
	mov dl, 0
	mov dh, FLOOR_ROW + 1
	call Gotoxy
	mov edx, OFFSET groundStr
	call WriteString

	; draw top half of the player
	mov dl, PLAYER_COL
	mov dh, BYTE PTR playerRow
	dec dh
	call Gotoxy
	mov edx, OFFSET heroTop
	call WriteString

	; draw bottom half of the player
	mov dl, PLAYER_COL
	mov dh, BYTE PTR playerRow
	call Gotoxy
	mov edx, OFFSET heroBot
	call WriteString

	ret
RenderFrame ENDP
END