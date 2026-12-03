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
    ; Move flying and walker enemies starting at level 2
    cmp currentLevel, 2
    jb MoveGround

MoveFlying:
    dec flyingCol
    cmp flyingCol, 1
    jg MoveWalker
    mov eax, 20
    call RandomRange
    add eax, SCREEN_WIDTH + 25
    mov flyingCol, eax

MoveWalker:
    dec walkerCol
    cmp walkerCol, 1
    jg CheckWalkerGap
    mov eax, 20
    call RandomRange
    add eax, SCREEN_WIDTH + 40
    mov walkerCol, eax

CheckWalkerGap:
    ; keep walker at least 18 columns away from the ground spike
    mov eax, walkerCol
    sub eax, obstacleCol
    cmp eax, -18
    jl MoveGround
    cmp eax, 18
    jg MoveGround
    add walkerCol, 24

MoveGround:
    ; scroll the obstacle left
    dec obstacleCol
    cmp obstacleCol, 1

    ; if the obstacle is off the screen, reset it with random spacing
    jg CheckCoinMove
	mov eax, 20
	call RandomRange
	add eax, SCREEN_WIDTH - 10
	mov obstacleCol, eax

    ; add to the score and level progress
    add score, 10
    inc levelProgress
	
; check if the coin is off the screen and reset it to the right side of the screen
CheckCoinMove:
	dec coinCol
	cmp coinCol, 1
	jg CheckCoinCollisions

	; randomized spawning of the coin
	mov eax, 18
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

	; coin collected: add score, play chime, and randomize next coin spawn
	add score, 50
	INVOKE Beep, 988, 20
	INVOKE Beep, 1319, 25

	mov eax, 18
	call RandomRange
	add eax, SCREEN_WIDTH - 20
	mov coinCol, eax
	mov eax, 2
	call RandomRange
	mov coinRow, FLOOR_ROW - 5
	test eax, 1
	jz DoneCoinCollect
	mov coinRow, FLOOR_ROW - 2
DoneCoinCollect:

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
    mov obstacleCol, SCREEN_WIDTH
	mov flyingCol, FLY_START
	mov walkerCol, WALKER_START
    jmp DoneWorld

; check for collisions with walker enemies
CheckWalkerCollision:
	mov eax, walkerCol
    cmp eax, PLAYER_COL - 2
    jl DoneWorld
    cmp eax, PLAYER_COL + 4
    jg DoneWorld

    ; if player is airborne (jumping/falling onto walker), stomp it
    cmp isJumping, 1
    je StompWalker
    cmp playerRow, FLOOR_ROW
    jl StompWalker

    ; otherwise player ran into walker on the ground
    sub lives, 1
    INVOKE Beep, 180, 40
    mov obstacleCol, SCREEN_WIDTH
	mov flyingCol, FLY_START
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