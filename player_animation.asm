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
	animationTick     BYTE 0 ; toggles every few frames for running legs