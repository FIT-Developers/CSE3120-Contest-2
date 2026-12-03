; game.asm
; handles the game state and logic for the console game

INCLUDE Irvine32.inc
INCLUDE game.inc

.code

; update the player's position with velocity and gravity
UpdatePlayer PROC

	; check if the player is jumping
	cmp isJumping, 1
	jne DonePlayer

	; update the player position with the jump velocity and gravity
	mov eax, playerRow
	add eax, jumpVelocity
	mov playerRow, eax

	; add the gravity to the jump velocity
	add	jumpVelocity, GRAVITY

	; check if the player landed on the ground
	cmp playerRow, FLOOR_ROW

	; if the player landed, reset the jump state and velocity
	jl DonePlayer

	; snap the player to the ground and reset the jump state and velocity
	mov playerRow, FLOOR_ROW
	mov jumpVelocity, 0
	mov isJumping, 0


DonePlayer:
	ret
UpdatePlayer ENDP


; ---------------------------------------------------------------------------------


; scroll obstacle and coin left, check collisions, and keep track of level progress
UpdateWorld PROC
    ; Move flying obstacles starting at level 2
    cmp currentLevel, 2
    jb MoveGround
    dec flyingCol
    cmp flyingCol, 1
    jg MoveGround
    mov flyingCol, SCREEN_WIDTH

MoveGround:
    ; scroll the obstacle and coin left
    dec obstacleCol
    cmp obstacleCol, 1

    ; if the obstacle is off the screen, reset it
    jg CheckCoinMove

    mov obstacleCol, SCREEN_WIDTH

    ; add to the score and level progress
    add score, 10
    inc levelProgress
	
; check if the coin is off the screen and reset it to the right side of the screen
CheckCoinMove:
	; scroll the coin left, then reset it
	dec coinCol
	cmp coinCol, 1

	; check if the coin collided with the player and update the score
	jg CheckCoinCollisions

	; reset the coin to the right side of the screen
	mov coinCol, SCREEN_WIDTH - 15

; check for coin collisions with the player
CheckCoinCollisions:
	; check 3 column hitbox window (PLAYER_COL .. PLAYER_COL + 2)
	mov eax, coinCol
	cmp eax, PLAYER_COL
	jl CheckObstacleCollisions
	cmp eax, PLAYER_COL + 2
	jg CheckObstacleCollisions

	; if the player is not jumping high enough, skip
	cmp playerRow, FLOOR_ROW - 3
	jg CheckObstacleCollisions

	; coin collected: add score, play chime, and reset coin
	add score, 50
	INVOKE Beep, 988, 45
	INVOKE Beep, 1319, 65
	mov coinCol, SCREEN_WIDTH - 15

; check for collisions with obstacles
CheckObstacleCollisions:

	; check if the obstacle collided with the player and update the score
	mov eax, obstacleCol
	cmp eax, PLAYER_COL

	; if the obstacle is not in the same column as the player then skip checking the collision
	jne CheckFlyingCollision

	; if the player jumped above the obstacle, skip checking the collision
	cmp playerRow, FLOOR_ROW - 2
	jl CheckFlyingCollision

	; if the obstacle collided with the player, subtract from lives and reset the obstacle
	sub lives, 1

	; reset the obstacle to the right side of the screen
	mov obstacleCol, SCREEN_WIDTH
	mov flyingCol, FLY_START
	jmp DoneWorld

CheckFlyingCollision:
    cmp currentLevel, 2
    jb DoneWorld
    mov eax, flyingCol
    cmp eax, PLAYER_COL
    jne DoneWorld
    cmp isCrouching, 1
    je DoneWorld
    cmp playerRow, FLY_ROW
    jl DoneWorld
    sub lives, 1

DoneWorld:
	ret
UpdateWorld ENDP
END