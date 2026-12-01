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



; scroll obstacle and coin left, check collisions, and keep track of level progress
UpdateWorld PROC
	; scroll the obstacle and coin left
	dec obstacleCol
	cmp obstacleCol, 1

	; if the obstacle is off the screen, reset it to the right side of the screen
	jg CheckCoinMove

	; reset the obstacle to the right side of the screen
	mov obstacleCol, SCREEN_WIDTH

	; add to the score and level progress
	add score, 10
	inc levelProgress

; check if the coin is off the screen and reset it to the right side of the screen
CheckCoinMove:
	; scroll the coin left, then reset it
	dec coinCol
	cmp coinCol, 1

	; check the collision with the player and update the score if the player collects the coin
	jg CheckCollisions

	; reset the coin to the right side of the screen
	mov coinCol, SCREEN_WIDTH - 15

; check for collisions with the player
CheckCollisions:

DoneWorld:
	ret
UpdateWorld ENDP
END