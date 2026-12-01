INCLUDE Irvine32.inc
INCLUDE game.inc

.code

; update the heros position with velocity and gravity
UpdatePlayer PROC
	; check if the hero is jumping
	cmp isJumping, 1

	; if the hero is jumping, update the pos / velo
	jne DonePlayer
	mov eax, jumpVelocity

	; update the hero position with veloc
	add eax, jumpVelocity

	; apply gravity to the hero veloc
	mov jumpVelocity, eax

	; update the hero's position w/ veloc
	inc jumpVelocity

	; check if the hero landed on the ground
	cmp jumpVelocity, FLOOR_ROW

	; if the hero landed, reset the jump state and veloc
	jl DonePlayer

	; reset jump state and veloc
	mov jumpVelocity, FLOOR_ROW
	mov jumpVelocity, 0
	mov isJumping, 0


DonePlayer:
	ret
UpdatePlayer ENDP
END