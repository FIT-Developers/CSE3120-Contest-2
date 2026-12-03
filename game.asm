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
    jg MoveWalker
    mov flyingCol, SCREEN_WIDTH

MoveWalker:
	dec walkerCol
	cmp walkerCol, 1
	jg MoveWalker
	mov walkerCol, SCREEN_WIDTH

MoveGround:
    ; scroll the obstacle and coin left
    dec obstacleCol
    cmp obstacleCol, 1

    ; if the obstacle is off the screen, reset it
    jg CheckCoinMove
    mov obstacleCol, SCREEN_WIDTH

	; changes the spacing of spikes
	mov eax, 20
	call RandomRange
	add eax, SCREEN_WIDTH - 10
	mov obstacleCol, eax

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
	xor coinRow, 7

	; randomized spawning of the coin
	mov eax, 25
	call RandomRange
	add eax, SCREEN_WIDTH - 20
	mov coinCol, eax
	mov eax, 2
	call RandomRange
	mov coinRow, FLOOR_ROW - 5
	test eax, 1
	jz DoneCoinSpawn
	mov coinRow, FLOOR_ROW - 2

; check for coin collisions with the player
CheckCoinCollisions:
	mov eax, coinCol
	cmp eax, PLAYER_COL
	jl CheckObstacleCollisions
	cmp eax, PLAYER_COL + 2
	jg CheckObstacleCollisions

	mov eax, coinRow
	cmp eax, playerRow
	jg CheckObstacleCollisions
	add eax, 3
	cmp eax, playerRow
	jl CheckObstacleCollisions

	; coin collected: add score, play chime, and toggle next coin height
	add score, 50
	INVOKE Beep, 988, 20
	INVOKE Beep, 1319, 25
	mov coinCol, SCREEN_WIDTH - 15
	xor coinRow, 7

	; randomized spawning of the coin
	mov eax, 25
	call RandomRange
	add eax, SCREEN_WIDTH - 20
	mov coinCol, eax
	mov eax, 2
	call RandomRange
	mov coinRow, FLOOR_ROW - 5
	test eax, 1
	jz DoneCoinSpawn
	mov coinRow, FLOOR_ROW - 2
DoneCoinSpawn:

; check for collisions with obstacles
CheckObstacleCollisions:
	mov eax, obstacleCol
	cmp eax, PLAYER_COL
	jl CheckFlyingCollision
	cmp eax, PLAYER_COL + 2
	jg CheckFlyingCollision

	; if the player jumped above the obstacle, skip
	cmp playerRow, FLOOR_ROW - 2
	jl CheckFlyingCollision

	; hit spike: lose a life, play low buzz, and reset hazards
	sub lives, 1
	INVOKE Beep, 180, 120
	mov obstacleCol, SCREEN_WIDTH
	mov flyingCol, FLY_START
	mov walkerCol, WALKER_START
	jmp DoneWorld

; check for collisions with flying enemies
CheckFlyingCollision:
	cmp currentLevel, 2
    jb DoneWorld
    mov eax, flyingCol
    cmp eax, PLAYER_COL
    jl CheckWalkerCollision
    cmp eax, PLAYER_COL + 2
    jg CheckWalkerCollision
    cmp isCrouching, 1
    je CheckWalkerCollision
    cmp playerRow, FLY_ROW
    jl CheckWalkerCollision
    sub lives, 1
    INVOKE Beep, 180, 40
    mov flyingCol, FLY_START
    jmp DoneWorld

; check for collisions with walker enemies
CheckWalkerCollision:
	mov eax, walkerCol
	cmp eax, PLAYER_COL
	jl DoneWorld
	cmp eax, PLAYER_COL + 2
	jg DoneWorld

	; if player is airborne (jumping/falling onto walker), stomp it
	cmp playerRow, FLOOR_ROW
	jl StompWalker

	; otherwise player ran into walker on the ground
	sub lives, 1
	INVOKE Beep, 180, 40
	mov walkerCol, WALKER_START
	jmp DoneWorld

StompWalker:
	add score, 30
	mov isJumping, 1
	mov jumpVelocity, -3
	INVOKE Beep, 330, 25
	mov walkerCol, WALKER_START

DoneWorld:
	ret
UpdateWorld ENDP
END