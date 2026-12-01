INCLUDE Irvine32.inc
INCLUDE game.inc

.data
	groundStr BYTE "======================================================================", 0
	heroTop   BYTE " o ", 0
	heroBot   BYTE "/|\", 0

.code
; game loop
RenderFrame PROC

	; draw the ground and hero on the screen
	mov dl, 0
	mov dh, GROUND_Y + 1

	; set the cursor position in the console window
	call Gotoxy

	; draw the ground
	mov edx, OFFSET groundStr
	call WriteString

	; draw the hero
	mov dl, HERO_X
	mov dh, BYTE PTR heroY
	dec dh

	call Gotoxy

	; draw the top half of the hero
	mov edx, OFFSET heroTop
	call WriteString

	; draw the bottom half of the hero
	mov dl, HERO_X
	mov dh, BYTE PTR heroY

	call Gotoxy

	; string for the bottom half of the hero character
	mov edx, OFFSET heroBot
	call WriteString

	ret
RenderFrame ENDP

END