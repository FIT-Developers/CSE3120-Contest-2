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



DonePlayer:
	ret
UpdatePlayer ENDP
END