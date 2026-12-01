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

; Check whether the player has completed the level
CheckLevelComplete PROC
    cmp levelProgress, LEVEL_GOAL
    jb LevelNotComplete
    mov gameState, STATE_WIN

LevelNotComplete:
    ret
CheckLevelComplete ENDP

; Advance to the next level or finish the game
AdvanceLevel PROC
    cmp currentLevel, TOTAL_LEVELS
    jae FinalVictory
    inc currentLevel
    call InitLevel
    mov gameState, STATE_PLAY
FinalVictory:
    ret
AdvanceLevel ENDP

END