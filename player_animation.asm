; player_animation.asm
; handles the player animation and movement logic

 INCLUDE Irvine32.inc
 INCLUDE game.inc

 .data
	; 4 row mario style character design
	heroCap      BYTE " [S] ", 0
	heroFace     BYTE " ('> ", 0
	heroRunBody  BYTE " /|\ ", 0
	heroJumpBody BYTE " \o/ ", 0 ; jump pose
	heroLegsA    BYTE " / \ ", 0 ; run frame 1
	heroLegsB    BYTE " | | ", 0 ; run frame 2
	heroJumpLegs BYTE " /-\ ", 0 ; tucked legs when jumping
	heroCrouchLegs BYTE " /_\ ", 0
	animationTick     BYTE 0 ; toggles every few frames for running legs

.code

; draw the player at (PLAYER_COL, playerRow - 3 .. playerRow)
DrawPlayer PROC
	inc animationTick

	; draw the cap at row = playerRow - 3, in lightRed
	mov eax, lightRed + (black * 16)
	call SetTextColor
	mov dl, PLAYER_COL
	mov dh, BYTE PTR playerRow
	sub dh, 3
	cmp isCrouching, 1
	jne DrawCap
	inc dh
DrawCap:
    call Gotoxy
    mov edx, OFFSET heroCap
    call WriteString

	; draw the face at row = playerRow - 2, in yellow
	mov eax, yellow + (black * 16)
	call SetTextColor
	mov dl, PLAYER_COL
	mov dh, BYTE PTR playerRow
	sub dh, 2
	cmp isCrouching, 1
	jne DrawFace
	inc dh
DrawFace:
    call Gotoxy
    mov edx, OFFSET heroFace
    call WriteString

	; draw the body at row = playerRow - 1, in lightRed
	cmp isCrouching, 1
	je DrawLegs
	mov eax, lightRed + (black * 16)	
	call SetTextColor
	mov dl, PLAYER_COL
	mov dh, BYTE PTR playerRow
	dec dh
	call Gotoxy
	cmp isJumping, 1
	je DrawJumpBody
	mov edx, OFFSET heroRunBody
	jmp PrintBody

; draw the player jumping
DrawJumpBody:
	mov edx, OFFSET heroJumpBody

; print the player
PrintBody:
	call WriteString

; draw the overalls/legs at row = playerRow in lightBlue
DrawLegs:
	mov eax, lightBlue + (black * 16)
	call SetTextColor
	mov dl, PLAYER_COL
	mov dh, BYTE PTR playerRow
	call Gotoxy
	cmp isCrouching, 1
	je DrawCrouchLegs
	cmp isJumping, 1
	je DrawJumpLegs	
	test animationTick, 4
	jnz DrawLegsFrameB
	mov edx, OFFSET heroLegsA
	jmp PrintLegs

; draw the player running legs frame B
DrawLegsFrameB:
	mov edx, OFFSET heroLegsB
	jmp PrintLegs

; draw the player jumping legs
DrawJumpLegs:
	mov edx, OFFSET heroJumpLegs
	jmp PrintLegs

DrawCrouchLegs:
    mov edx, OFFSET heroCrouchLegs
    jmp PrintLegs

; print the legs
PrintLegs:
	call WriteString

	; reset the text color to lightGray
	mov eax, lightGray + (black * 16)
	call SetTextColor
	ret
DrawPlayer ENDP
END