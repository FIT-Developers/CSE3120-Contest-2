; Super Pixel Run - 2D Console Platformer
; Authors: Michael Woodyard & Kelsey Hahn
; CSE3120 Contest 2


INCLUDE Irvine32.inc
INCLUDE game.inc

.data
	gameState DWORD STATE_TITLE
	currentLevel DWORD 1
	score DWORD 0
	lives DWORD 3
	heroY SDWORD GROUND_Y
	heroVelY SDWORD 0
	isJumping BYTE 0

.code

main PROC
	call Clrscr

; loop to handle game states
GameLoop:
	; ReadKey and Delay is from the book
	; check the current game state and call the correct procedure
	call ReadKey

	; check for the escape key to exit the game
	jz NoKey

; when no key is pressed, continue the game
NoKey:


; quit the game if the escape key is pressed
QuitGame:


	exit
main ENDP
END main