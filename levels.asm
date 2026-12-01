INCLUDE Irvine32.inc
INCLUDE game.inc

.code

; Reset player and world positions for a new level
InitLevel PROC
    mov playerRow, FLOOR_ROW
    mov jumpVelocity, 0
    mov isJumping, 0
    mov obstacleCol, SCREEN_WIDTH
    mov coinCol, SCREEN_WIDTH - 15
    mov levelProgress, 0
    ret
InitLevel ENDP

END