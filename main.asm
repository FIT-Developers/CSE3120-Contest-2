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
	exit
main ENDP
END main