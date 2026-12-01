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

END